import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_enums.dart';

const _alarmChannel = MethodChannel('com.pk.reminders/alarm');

/// Plays [pattern] once on the device's vibrator, so the choice can be felt
/// in Settings. Does nothing on devices without a vibrator.
Future<void> previewVibrationPattern(VibrationPattern pattern) async {
  try {
    await _alarmChannel.invokeMethod<bool>('previewVibration', {
      'pattern': pattern.name,
    });
  } on PlatformException catch (e) {
    debugPrint('[VIBRATION] Preview failed: $e');
  }
}
