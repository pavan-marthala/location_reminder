import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/services/alarm_service.dart';
import 'package:reminders/core/services/alarm_scheduler_service.dart';
import 'package:reminders/core/services/background_protection_service.dart';
import 'package:reminders/core/services/monitoring_coordinator.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/core/widgets/app_radial_background.dart';
import 'package:reminders/core/widgets/app_svg_icon.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_entity.dart';
import 'package:reminders/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:reminders/features/reminders/presentation/widgets/alarm_snooze_sheet.dart';

/// The alarm screen shown when a reminder's location is reached.
///
/// Laid out and animated from the alarm design: a radial gradient, a ringing
/// pin with ripples, the clock, and the reminder card. Dismiss and snooze
/// behaviour is unchanged from before the redesign.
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

class _AlarmPageState extends State<AlarmPage> {
  ReminderEntity? _reminder;
  DateTime _now = DateTime.now();
  Timer? _clockTimer;
  StreamSubscription<ReminderEntity?>? _reminderWatcher;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    _loadReminder();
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
        });

        // Start watching for external state changes (e.g. notification actions)
        _startWatchingReminder();

        // The native ring normally already sounds for this alarm. This call is
        // idempotent: it starts the tone only if it is not ringing yet.
        try {
          if (reminder != null) {
            await getIt<AlarmService>().playAlarm(reminder.alarmTone, widget.reminderId, reminder.title);
          }
        } catch (e) {
          debugPrint('[ALARM] Tone start failed for ${widget.reminderId}: $e');
        }
      }
    } catch (_) {
      // Fallback to default alarm tone on error
      try {
        await getIt<AlarmService>().playAlarm(null, widget.reminderId);
      } catch (_) {}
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

  /// Opens the snooze sheet and snoozes for the length the user picks.
  Future<void> _openSnooze() async {
    final duration = await showAlarmSnoozeSheet(context);
    if (duration == null || !mounted) return;
    await _onSnooze(duration);
  }

  Future<void> _onSnooze(Duration duration) async {
    debugPrint('[SNOOZE] User selected snooze for ${widget.reminderId} ($duration)');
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

    try {
      final now = DateTime.now();
      final updated = _reminder!.copyWith(
        status: 'snoozed',
        isTriggered: false,
        snoozedUntil: now.add(duration),
        updatedAt: now,
      );
      await getIt<ReminderRepository>().updateReminder(updated);
      await getIt<AlarmSchedulerService>().scheduleSnooze(widget.reminderId, duration);
    } catch (_) {}

    if (mounted) {
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final reminder = _reminder;
    final title = reminder?.title ?? widget.reminderTitle;
    final locationName = reminder?.locationName;
    final locationAddress = reminder?.locationAddress;
    final hasLocation = locationName != null || locationAddress != null;

    // The design's screen is always dark, so its text is white and its ink on
    // the honey accent is black, whatever the app theme.
    final white = colors.white;
    final ink = colors.black;
    final hour12 = _now.hour % 12 == 0 ? 12 : _now.hour % 12;
    final minute = _now.minute.toString().padLeft(2, '0');
    final period = _now.hour < 12 ? 'AM' : 'PM';
    final clockStyle = typography.displayLarge.copyWith(
      fontSize: 72,
      height: 76 / 72,
      letterSpacing: -2.88,
      fontWeight: FontWeight.w700,
      color: white,
    );

    return Scaffold(
      body: AppRadialBackground(
        center: const Alignment(0, -0.4),
        child: Stack(
          children: [
            // Faint rings behind the clock, the design's SVG group.
            Positioned.fill(
              child: RevealIn(
                delay: const Duration(milliseconds: 50),
                child: IgnorePointer(
                  child: CustomPaint(painter: _RingsPainter(color: white, centreY: 302)),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 92,
              child: RevealIn(
                delay: const Duration(milliseconds: 120),
                child: Text(
                  DateFormat('EEEE, d MMMM').format(_now),
                  textAlign: TextAlign.center,
                  style: typography.headlineSmall.copyWith(
                    fontSize: 17,
                    height: 22 / 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.34,
                    color: white.withValues(alpha: 0.72),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 116,
              child: RevealIn(
                delay: const Duration(milliseconds: 190),
                child: Text.rich(
                  TextSpan(
                    style: clockStyle,
                    children: [
                      TextSpan(text: '$hour12'),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: _BlinkingColon(style: clockStyle),
                      ),
                      TextSpan(text: minute),
                      const WidgetSpan(child: SizedBox(width: 6)),
                      TextSpan(
                        text: period,
                        style: clockStyle.copyWith(
                          fontSize: 26,
                          letterSpacing: 0,
                          color: colors.secondary,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            // Ripples expand from the pin, staggered by 0.8s.
            for (final delay in [0, 800, 1600])
              Positioned(
                left: 0,
                right: 0,
                top: 222,
                height: 160,
                child: Center(
                  child: RippleRing(
                    size: 160,
                    color: colors.secondary.withValues(alpha: 0.9),
                    borderWidth: 2,
                    period: const Duration(milliseconds: 2400),
                    delay: Duration(milliseconds: delay),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              top: 262,
              height: 80,
              child: Center(
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: PopIn(
                    child: HeartbeatScale(
                      delay: const Duration(milliseconds: 800),
                      child: _ArrivedPin(color: colors.secondary, ink: ink),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 384,
              child: AnimatedIn(
                delay: const Duration(milliseconds: 300),
                duration: const Duration(milliseconds: 1200),
                builder: (context, t) => Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Text(
                    'YOU HAVE ARRIVED',
                    textAlign: TextAlign.center,
                    style: typography.bodySmall.copyWith(
                      fontSize: 12.5,
                      height: 16 / 12.5,
                      fontWeight: FontWeight.w800,
                      // Tracking eases from 0.5em to 0.2em as it fades in.
                      letterSpacing: 6.25 + (2.5 - 6.25) * t,
                      color: colors.secondary,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              top: 420,
              child: RevealIn(
                delay: const Duration(milliseconds: 610),
                duration: const Duration(milliseconds: 600),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                  decoration: BoxDecoration(
                    color: white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: white.withValues(alpha: 0.18)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: typography.displaySmall.copyWith(
                          fontSize: 34,
                          height: 38 / 34,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.68,
                          color: white,
                        ),
                      ),
                      if (hasLocation) ...[
                        Container(
                          margin: const EdgeInsets.only(top: 18),
                          height: 1,
                          color: white.withValues(alpha: 0.18),
                        ),
                        if (locationName != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AppSvgIcon(
                                  body: AppIconPaths.mapPin,
                                  color: colors.secondary,
                                  size: 18,
                                  stroke: 2.2,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    locationName,
                                    textAlign: TextAlign.center,
                                    style: typography.bodyLarge.copyWith(
                                      fontSize: 17,
                                      height: 22 / 17,
                                      fontWeight: FontWeight.w800,
                                      color: white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (locationAddress != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              locationAddress,
                              textAlign: TextAlign.center,
                              style: typography.bodyMedium.copyWith(
                                fontSize: 14.5,
                                height: 21 / 14.5,
                                fontWeight: FontWeight.w500,
                                color: white.withValues(alpha: 0.74),
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 40,
              child: RevealIn(
                delay: const Duration(milliseconds: 680),
                duration: const Duration(milliseconds: 600),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PressScale(
                      scale: 0.95,
                      onTap: () => unawaited(_onDismiss()),
                      child: PulseShadow(
                        color: colors.secondary,
                        radius: 32,
                        minSpread: 0,
                        maxSpread: 14,
                        minAlpha: 0.55,
                        maxAlpha: 0,
                        period: const Duration(milliseconds: 1900),
                        child: Container(
                          height: 64,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.secondary,
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppSvgIcon(
                                body: AppIconPaths.check,
                                color: ink,
                                size: 20,
                                stroke: 2.6,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'ARRIVED & DISMISS',
                                style: typography.bodyLarge.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.96,
                                  color: ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    PressScale(
                      scale: 0.95,
                      onTap: () => unawaited(_openSnooze()),
                      child: Container(
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: white.withValues(alpha: 0.4),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppSvgIcon(
                              body: AppIconPaths.snooze,
                              color: white,
                              size: 20,
                              stroke: 2.2,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'SNOOZE FOR LATER',
                              style: typography.bodyLarge.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.9,
                                color: white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The honey pin with its static halo, and the navigation arrow on it.
class _ArrivedPin extends StatelessWidget {
  final Color color;
  final Color ink;

  const _ArrivedPin({required this.color, required this.ink});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.22), spreadRadius: 10),
        ],
      ),
      alignment: Alignment.center,
      child: AppSvgIcon(
        body: AppIconPaths.navigation,
        color: ink,
        size: 34,
        stroke: 2.2,
      ),
    );
  }
}

/// The clock's colon, which blinks on the design's `steps(2, jump-none)`:
/// fully visible for the first half of each second, then almost invisible.
class _BlinkingColon extends StatelessWidget {
  final TextStyle style;

  const _BlinkingColon({required this.style});

  @override
  Widget build(BuildContext context) {
    return LoopIn(
      period: const Duration(seconds: 1),
      builder: (context, t) => Text(
        ':',
        style: style.copyWith(color: t < 0.5 ? style.color : style.color?.withValues(alpha: 0.15)),
      ),
    );
  }
}

/// Faint concentric rings centred on the clock, as the design's SVG group.
class _RingsPainter extends CustomPainter {
  static const _radii = [70.0, 108.0, 150.0, 196.0, 246.0];
  static const _alphas = [0.22, 0.16, 0.11, 0.07, 0.04];

  final Color color;
  final double centreY;

  const _RingsPainter({required this.color, required this.centreY});

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, centreY);
    for (var i = 0; i < _radii.length; i++) {
      canvas.drawCircle(
        centre,
        _radii[i],
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = color.withValues(alpha: _alphas[i]),
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.color != color || old.centreY != centreY;
}
