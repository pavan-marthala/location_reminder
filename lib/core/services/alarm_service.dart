import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:reminders/core/services/settings_service.dart';

/// Rings alarms through the native layer (`RingService`).
///
/// Dart only asks for the ring to start or stop. The tone, vibration and
/// full-screen alarm live natively, so they work with the screen locked and
/// without a frame being drawn.
abstract class AlarmService {
  Future<void> init();

  /// Starts ringing for [reminderId]. Calling it again for the same reminder
  /// while it rings does nothing. A null [tonePath] uses the saved setting.
  /// Starts the tone. With a [reminderId] it is a real alarm: notification,
  /// pending state and lock screen. Without one it is a test or tone preview:
  /// sound and vibration only.
  Future<void> playAlarm([String? tonePath, int? reminderId, String? title]);

  /// Silences the ring and marks the alarm as handled.
  Future<void> stopAlarm();

  /// Reminder whose alarm screen has not been handled yet, or 0 if none.
  Future<int> pendingAlarmId();

  bool get isPlaying;
}

@LazySingleton(as: AlarmService)
class AlarmServiceImpl implements AlarmService {
  static const MethodChannel _channel = MethodChannel('com.pk.reminders/alarm');

  final SettingsService _settingsService;
  bool _isPlaying = false;

  AlarmServiceImpl(this._settingsService);

  @override
  Future<void> init() async {}

  @override
  bool get isPlaying => _isPlaying;

  @override
  Future<void> playAlarm([String? tonePath, int? reminderId, String? title]) async {
    final tone = tonePath ?? _settingsService.getSelectedAlarmTonePath();
    try {
      if (reminderId == null) {
        // No reminder: a test or tone preview. Sound and vibration only.
        await _channel.invokeMethod<bool>('startPreview', {'tone': tone});
      } else {
        await _channel.invokeMethod<bool>('startRinging', {
          'id': reminderId,
          'title': title ?? 'Reminder',
          'tone': tone,
        });
      }
      _isPlaying = true;
      debugPrint('[ALARM] Ringing for ${reminderId ?? 'preview'}');
    } on PlatformException catch (e) {
      _isPlaying = false;
      debugPrint('[ALARM] Could not start ringing: $e');
    }
  }

  @override
  Future<void> stopAlarm() async {
    _isPlaying = false;
    try {
      await _channel.invokeMethod<bool>('stopRinging');
    } on PlatformException catch (e) {
      debugPrint('[ALARM] Could not stop ringing: $e');
    }
  }

  @override
  Future<int> pendingAlarmId() async {
    try {
      return await _channel.invokeMethod<int>('pendingAlarmId') ?? 0;
    } on PlatformException {
      return 0;
    }
  }
}
