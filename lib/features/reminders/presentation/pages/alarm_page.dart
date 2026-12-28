import 'dart:async';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/services/alarm_service.dart';
import 'package:reminders/core/services/background_protection_service.dart';
import 'package:reminders/core/services/alarm_scheduler_service.dart';
import 'package:reminders/core/services/monitoring_coordinator.dart';
import 'package:reminders/core/services/notification_service.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_entity.dart';
import 'package:reminders/features/reminders/domain/repositories/reminder_repository.dart';

class AlarmPage extends StatefulWidget {
  final int reminderId;
  final String reminderTitle;

  const AlarmPage({
    super.key,
    required this.reminderId,
    required this.reminderTitle,
  });

  @override
  State<AlarmPage> createState() => _AlarmPageState();
}

class _AlarmPageState extends State<AlarmPage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  ReminderEntity? _reminder;
  bool _isLoading = true;
  Timer? _clockTimer;
  String _timeString = '';
  StreamSubscription<ReminderEntity?>? _reminderWatcher;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _timeString = _formatCurrentTime();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _timeString = _formatCurrentTime();
        });
      }
    });

    _loadReminder();
  }

  String _formatCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    return '$hour:$min';
  }

  Future<void> _loadReminder() async {
    try {
      final repo = getIt<ReminderRepository>();
      var reminder = await repo.getReminderById(widget.reminderId);

      if (reminder != null && reminder.status == 'snoozed') {
        debugPrint('[SNOOZE] Alarm page opened from snooze');
        reminder = reminder.copyWith(
          status: 'triggered',
          isTriggered: true,
          triggeredAt: DateTime.now(),
          lastTriggeredAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await repo.updateReminder(reminder);
        try {
          await getIt<MonitoringCoordinator>().evaluateMonitoringState(
            source: 'AlarmPage',
            reason: 'onDismiss_load',
          );
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          _reminder = reminder;
          _isLoading = false;
        });

        // Start watching for external state changes (e.g. notification actions)
        _startWatchingReminder();

        // The notification owns the sound while the process is dead. Now that
        // the alarm screen is visible, cancel it and take over with looping
        // audio so the sound plays once, continuously.
        try {
          if (widget.reminderId > 0) {
            await getIt<NotificationService>().cancelAlarm(widget.reminderId);
          }
        } catch (_) {}
        try {
          await getIt<AlarmService>().playAlarm(reminder?.alarmTone);
        } catch (_) {}
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        // Fallback to default alarm tone on error
        try {
          await getIt<AlarmService>().playAlarm();
        } catch (_) {}
      }
    }
  }

  /// Subscribes to real-time DB changes for this reminder.
  /// Auto-closes the AlarmPage if the reminder is dismissed/snoozed
  /// externally (e.g. from notification action buttons).
  void _startWatchingReminder() {
    if (widget.reminderId <= 0) return; // Skip for test alarms

    final repo = getIt<ReminderRepository>();
    _reminderWatcher = repo.watchReminderById(widget.reminderId).listen((updated) {
      if (!mounted) return;

      if (updated == null) {
        // Reminder was deleted
        _autoClose();
        return;
      }

      // Close if externally dismissed or snoozed
      final isDone = updated.status == 'completed' ||
          updated.status == 'snoozed' ||
          (!updated.isTriggered && updated.status != 'active');

      if (isDone) {
        _autoClose();
      }
    });
  }

  /// Ends alarm-only lock-screen presentation (native signal + flags).
  Future<void> _clearAlarmLockScreen() async {
    try {
      await getIt<BackgroundProtectionService>().clearAlarmLockScreen();
    } catch (_) {}
  }

  /// Stops audio and pops the screen (triggered by external state changes).
  Future<void> _autoClose() async {
    if (_isClosing) return;
    _isClosing = true;
    try {
      await getIt<AlarmService>().stopAlarm();
    } catch (_) {}
    await _clearAlarmLockScreen();
    if (mounted) {
      context.pop(true);
    }
  }

  @override
  void dispose() {
    _reminderWatcher?.cancel();
    _clockTimer?.cancel();
    _animationController.dispose();
    // Back-gesture/system pop bypasses _onDismiss/_onSnooze/_autoClose; never
    // leave the looping player running with no screen to stop it from.
    unawaited(
      getIt<AlarmService>().stopAlarm().catchError((Object _) {}),
    );
    unawaited(_clearAlarmLockScreen());
    super.dispose();
  }

  Future<void> _onDismiss() async {
    if (_isClosing) return;
    _isClosing = true;

    // Cancel watcher first to prevent reactive _autoClose race
    _reminderWatcher?.cancel();

    await getIt<AlarmService>().stopAlarm();
    await _clearAlarmLockScreen();

    if (_reminder == null) {
      if (mounted) {
        context.pop();
      }
      return;
    }

    final updated = _reminder!.copyWith(
      status: 'completed',
      isEnabled: false,
      isTriggered: false,
      completedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await getIt<ReminderRepository>().updateReminder(updated);
    try {
      await getIt<AlarmSchedulerService>().cancelSnooze(widget.reminderId);
    } catch (_) {}
    await getIt<MonitoringCoordinator>().evaluateMonitoringState(
      source: 'AlarmPage',
      reason: 'onDismiss_click',
    );

    if (mounted) {
      context.pop(true);
    }
  }

  Future<void> _onSnooze(Duration duration) async {
    debugPrint('[SNOOZE] User selected snooze');
    debugPrint('[SNOOZE] Reminder ID: ${widget.reminderId}');
    debugPrint('[SNOOZE] Duration selected: $duration');

    if (_isClosing) return;

    // Check exact alarm permission on Android first
    bool useExact = true;
    if (Platform.isAndroid) {
      final androidPlugin = getIt<FlutterLocalNotificationsPlugin>()
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final canSchedule = await androidPlugin?.canScheduleExactNotifications() ?? false;
      if (!canSchedule) {
        if (mounted) {
          final result = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('Enable Precise Snooze Alarms'),
              content: const Text(
                'To ensure snoozed alarms ring exactly on time, Android requires permission to schedule precise alarms.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false), // Continue Anyway
                  child: const Text('Continue Anyway'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true), // Enable Precise Alarms
                  child: const Text('Enable Precise Alarms'),
                ),
              ],
            ),
          );

          if (result == true) {
            // Enable Precise Alarms
            final observer = _ResumeDetector();
            WidgetsBinding.instance.addObserver(observer);

            await androidPlugin?.requestExactAlarmsPermission();

            // Wait for app to pause (move to background settings screen) or timeout after 1 second
            final didPause = await observer.onPause
                .timeout(const Duration(seconds: 1), onTimeout: () => false)
                .then((_) => true);

            if (didPause) {
              // Wait for user to return to the app
              await observer.onResume;
            }

            WidgetsBinding.instance.removeObserver(observer);

            // Re-check after returning
            final finalCanSchedule = await androidPlugin?.canScheduleExactNotifications() ?? false;
            if (finalCanSchedule) {
              useExact = true;
            } else {
              useExact = false;
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Snooze timing may be delayed while the device is idle.'),
                    duration: Duration(seconds: 4),
                  ),
                );
              }
            }
          } else {
            // Continue Anyway
            useExact = false;
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Snooze timing may be delayed while the device is idle.'),
                  duration: Duration(seconds: 4),
                ),
              );
            }
          }
        }
      }
    }

    _isClosing = true;

    // Cancel watcher first to prevent reactive _autoClose race
    _reminderWatcher?.cancel();

    await getIt<AlarmService>().stopAlarm();
    await _clearAlarmLockScreen();

    if (_reminder == null) {
      if (mounted) {
        context.pop();
      }
      return;
    }

    try {
      final now = DateTime.now();
      final updated = _reminder!.copyWith(
        status: 'snoozed',
        isTriggered: false,
        snoozedUntil: now.add(duration),
        updatedAt: now,
      );
      await getIt<ReminderRepository>().updateReminder(updated);
      await getIt<AlarmSchedulerService>().scheduleSnooze(widget.reminderId, duration, forceExact: useExact);
    } catch (_) {}

    if (mounted) {
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: context.isDark
                ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                : [const Color(0xFFF8FAFC), const Color(0xFFE2E8F0)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                // Digital Clock Display
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: context.isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _timeString,
                      style: typography.displayMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.0,
                        color: colors.textPrimary,
                        fontSize: 48,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Pulsing Travel Icon
                Center(
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.95, end: 1.05).animate(
                      CurvedAnimation(
                        parent: _animationController,
                        curve: Curves.easeInOut,
                      ),
                    ),
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.primary.withValues(alpha: 0.4),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colors.primary.withValues(alpha: 0.15),
                            blurRadius: 24,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.near_me_rounded,
                        size: 44,
                        color: colors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Header Label
                Text(
                  'Destination Reached'.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: typography.labelLarge.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 3.0,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                // Location Details Card
                Card(
                  elevation: 0,
                  color: context.isDark
                      ? Colors.white.withValues(alpha: 0.03)
                      : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: colors.border.withValues(alpha: 0.5)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Text(
                          _reminder?.title ?? widget.reminderTitle,
                          textAlign: TextAlign.center,
                          style: typography.headlineMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                        ),
                        if (_reminder?.locationName != null || _reminder?.locationAddress != null) ...[
                          const SizedBox(height: 16),
                          const Divider(height: 1),
                          const SizedBox(height: 16),
                          if (_reminder?.locationName != null) ...[
                            Text(
                              _reminder!.locationName!,
                              textAlign: TextAlign.center,
                              style: typography.bodyLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],
                          if (_reminder?.locationAddress != null)
                            Text(
                              _reminder!.locationAddress!,
                              textAlign: TextAlign.center,
                              style: typography.bodyMedium.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                        ],
                        if (_reminder?.description != null && _reminder!.description!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            _reminder!.description!,
                            textAlign: TextAlign.center,
                            style: typography.bodySmall.copyWith(
                              color: colors.textTertiary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                // Actions Area
                if (_isLoading)
                  Center(
                    child: CircularProgressIndicator(color: colors.primary),
                  )
                else ...[
                  // Dismiss Button
                  ElevatedButton(
                    onPressed: _onDismiss,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'ARRIVED & DISMISS',
                      style: typography.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Snooze Dropdown/Menu Button
                  OutlinedButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: colors.card,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                        ),
                        builder: (context) {
                          return SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Snooze Alarm',
                                    style: typography.titleLarge.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 24),
                                  if (kDebugMode) ...[
                                    ListTile(
                                      leading: Icon(Icons.snooze_rounded, color: colors.primary),
                                      title: Text('Snooze for 10 Seconds (Debug)', style: TextStyle(color: colors.textPrimary)),
                                      onTap: () {
                                        Navigator.pop(context);
                                        _onSnooze(const Duration(seconds: 10));
                                      },
                                    ),
                                    const Divider(),
                                  ],
                                  ListTile(
                                    leading: Icon(Icons.snooze_rounded, color: colors.primary),
                                    title: Text('Snooze for 2 Minutes', style: TextStyle(color: colors.textPrimary)),
                                    onTap: () {
                                      Navigator.pop(context);
                                      _onSnooze(const Duration(minutes: 2));
                                    },
                                  ),
                                  const Divider(),
                                  ListTile(
                                    leading: Icon(Icons.snooze_rounded, color: colors.primary),
                                    title: Text('Snooze for 5 Minutes', style: TextStyle(color: colors.textPrimary)),
                                    onTap: () {
                                      Navigator.pop(context);
                                      _onSnooze(const Duration(minutes: 5));
                                    },
                                  ),
                                  const Divider(),
                                  ListTile(
                                    leading: Icon(Icons.snooze_rounded, color: colors.primary),
                                    title: Text('Snooze for 10 Minutes', style: TextStyle(color: colors.textPrimary)),
                                    onTap: () {
                                      Navigator.pop(context);
                                      _onSnooze(const Duration(minutes: 10));
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primary,
                      side: BorderSide(color: colors.primary.withValues(alpha: 0.5), width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'SNOOZE FOR LATER',
                      style: typography.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResumeDetector extends WidgetsBindingObserver {
  final Completer<void> _resumeCompleter = Completer<void>();
  final Completer<void> _pauseCompleter = Completer<void>();

  Future<void> get onPause => _pauseCompleter.future;
  Future<void> get onResume => _resumeCompleter.future;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (!_pauseCompleter.isCompleted) {
        _pauseCompleter.complete();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (!_resumeCompleter.isCompleted) {
        _resumeCompleter.complete();
      }
    }
  }
}
