import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:injectable/injectable.dart';
import 'package:reminders/core/services/custom_tone_storage.dart';
import 'package:reminders/core/services/settings_service.dart';
import 'package:reminders/generated/assets.dart';
import 'package:vibration/vibration.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_enums.dart';

abstract class AlarmService {
  Future<void> init();
  Future<void> playAlarm([String? customPath]);
  Future<void> stopAlarm();
  bool get isPlaying;
}

@LazySingleton(as: AlarmService)
class AlarmServiceImpl implements AlarmService {
  final AudioPlayer _audioPlayer;
  final SettingsService _settingsService;
  bool _isPlaying = false;

  AlarmServiceImpl(this._audioPlayer, this._settingsService);

  @override
  bool get isPlaying => _isPlaying;

  @override
  Future<void> init() async {
    // Configure audio player settings for alarm/background capabilities
    await _audioPlayer.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.alarm,
          audioFocus: AndroidAudioFocus.gainTransient,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: const {},
        ),
      ),
    );

    // Listen to player state changes to keep our state in sync
    _audioPlayer.onPlayerStateChanged.listen((state) {
      _isPlaying = state == PlayerState.playing;
    });
  }

  @override
  Future<void> playAlarm([String? customPath]) async {
    if (_isPlaying) return;

    // Honor the per-reminder tone when the caller passes one; otherwise use
    // the global setting. (Previously the parameter was ignored.)
    final requestedPath = customPath ?? _settingsService.getSelectedAlarmTonePath();
    final customExists = isCustomTonePath(requestedPath) &&
        await File(requestedPath).exists();
    final sourceKind = resolveAlarmToneSource(
      requestedPath,
      customFileExists: customExists,
    );

    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    try {
      switch (sourceKind) {
        case AlarmToneSourceKind.deviceFile:
          await _audioPlayer.play(DeviceFileSource(requestedPath));
        case AlarmToneSourceKind.asset:
          final cleanPath = requestedPath.startsWith('assets/')
              ? requestedPath.substring(7)
              : requestedPath;
          await _audioPlayer.play(AssetSource(cleanPath));
        case AlarmToneSourceKind.fallbackAsset:
          debugPrint(
            '[SNOOZE] Custom tone missing ($requestedPath); using default tone',
          );
          await _audioPlayer.play(
            AssetSource(Assets.audioDaybreak.substring(7)),
          );
      }
    } catch (e) {
      debugPrint('[SNOOZE] Tone playback failed ($e); trying default tone');
      await _audioPlayer.play(AssetSource(Assets.audioDaybreak.substring(7)));
    }
    _isPlaying = true;
    debugPrint('[SNOOZE] Audio playback started');

    // Trigger dynamic vibration patterns
    if (_settingsService.isVibrationEnabled()) {
      try {
        final hasVib = await Vibration.hasVibrator() ?? false;
        if (hasVib) {
          final pattern = _settingsService.getVibrationPattern();
          debugPrint('[VIBRATION] Starting vibration pattern: ${pattern.name}');
          switch (pattern) {
            case VibrationPattern.defaultPattern:
              await Vibration.vibrate(pattern: [500, 1000], repeat: 0);
              break;
            case VibrationPattern.strong:
              await Vibration.vibrate(pattern: [0, 500, 300], repeat: 0);
              break;
            case VibrationPattern.emergency:
              await Vibration.vibrate(pattern: [0, 1000, 250], repeat: 0);
              break;
          }
        }
      } catch (e) {
        debugPrint('[VIBRATION] Error starting vibration: $e');
      }
    }
  }

  @override
  Future<void> stopAlarm() async {
    try {
      FlutterBackgroundService().invoke('stopAlarm');
    } catch (_) {}

    try {
      await Vibration.cancel();
    } catch (_) {}

    if (!_isPlaying) return;

    await _audioPlayer.stop();
    _isPlaying = false;
  }
}
