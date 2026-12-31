import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/services/monitoring_coordinator.dart';
import 'package:reminders/features/reminders/domain/repositories/reminder_repository.dart';

/// Schedules snoozed alarms at a wall-clock time.
///
/// The time is handed to AlarmManager (`setAlarmClock`) natively, so it fires
/// on time whether the screen is locked, the app is frozen, or Dart is not
/// running. It does not depend on location, so a snooze rings even if the
/// user has moved away.
abstract class AlarmSchedulerService {
  Future<void> scheduleSnooze(int reminderId, Duration duration);
  Future<void> cancelSnooze(int reminderId);
}

class AlarmSchedulerServiceImpl implements AlarmSchedulerService {
  static const MethodChannel _channel = MethodChannel('com.pk.reminders/alarm');

  final ReminderRepository _reminderRepository;

  AlarmSchedulerServiceImpl(this._reminderRepository);

  @override
  Future<void> scheduleSnooze(int reminderId, Duration duration) async {
    final reminder = await _reminderRepository.getReminderById(reminderId);
    if (reminder == null) return;

    final fireAt = DateTime.now().add(duration);
    try {
      await _channel.invokeMethod<bool>('scheduleAlarm', {
        'id': reminderId,
        'title': reminder.title,
        'tone': reminder.alarmTone,
        'triggerAtMs': fireAt.millisecondsSinceEpoch,
      });
      debugPrint('[SNOOZE] Alarm for reminder $reminderId set for $fireAt');
    } on PlatformException catch (e) {
      debugPrint('[SNOOZE] Scheduling failed: $e');
    }

    // A pending snooze keeps monitoring alive until the alarm is handled.
    await getIt<MonitoringCoordinator>().evaluateMonitoringState(
      source: 'AlarmSchedulerService',
      reason: 'snooze_scheduled',
    );
  }

  @override
  Future<void> cancelSnooze(int reminderId) async {
    try {
      await _channel.invokeMethod<bool>('cancelAlarm', {'id': reminderId});
    } on PlatformException catch (e) {
      debugPrint('[SNOOZE] Cancel failed: $e');
    }
  }
}
