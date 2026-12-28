import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reminders/core/services/custom_tone_storage.dart';

void main() {
  group('isCustomTonePath', () {
    test('bundled asset paths are not custom', () {
      expect(isCustomTonePath('assets/audio/Daybreak.mp3'), isFalse);
    });

    test('absolute app-storage paths are custom', () {
      expect(isCustomTonePath('/data/user/0/app/tones/123_my.mp3'), isTrue);
    });
  });

  group('resolveAlarmToneSource', () {
    test('bundled asset resolves to asset regardless of file existence', () {
      expect(
        resolveAlarmToneSource(
          'assets/audio/Daybreak.mp3',
          customFileExists: false,
        ),
        AlarmToneSourceKind.asset,
      );
    });

    test('existing custom file resolves to device file', () {
      expect(
        resolveAlarmToneSource('/tones/a.mp3', customFileExists: true),
        AlarmToneSourceKind.deviceFile,
      );
    });

    test('missing custom file falls back to bundled asset', () {
      expect(
        resolveAlarmToneSource('/tones/a.mp3', customFileExists: false),
        AlarmToneSourceKind.fallbackAsset,
      );
    });
  });

  test('copyToneFile copies into tones dir with sanitized unique name',
      () async {
    final tmp = await Directory.systemTemp.createTemp('tone_test_');
    addTearDown(() => tmp.delete(recursive: true));

    final source = File('${tmp.path}/my tone (1).mp3')
      ..writeAsStringSync('fake-audio-bytes');
    final tonesDir = Directory('${tmp.path}/tones');

    final copiedPath = await copyToneFile(source, tonesDir);
    final copied = File(copiedPath);

    expect(await copied.exists(), isTrue);
    expect(copied.readAsStringSync(), 'fake-audio-bytes');
    expect(copiedPath, startsWith(tonesDir.path));
    expect(copiedPath, contains('my_tone__1_.mp3'));

    // A second copy of the same source must not collide.
    final secondPath = await copyToneFile(source, tonesDir);
    expect(secondPath, isNot(copiedPath));
  });
}
