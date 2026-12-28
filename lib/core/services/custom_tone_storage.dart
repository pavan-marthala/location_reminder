import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Where a chosen tone will actually be played from.
enum AlarmToneSourceKind { asset, deviceFile, fallbackAsset }

/// Bundled tones are stored as flutter asset paths (`assets/...`); custom
/// tones are absolute paths inside app-private storage.
bool isCustomTonePath(String path) => path.startsWith('/');

/// Decides the playback source for [requestedPath]. Pure/synchronous so the
/// fallback policy is unit-testable without a real player or filesystem.
AlarmToneSourceKind resolveAlarmToneSource(
  String requestedPath, {
  required bool customFileExists,
}) {
  if (!isCustomTonePath(requestedPath)) {
    return AlarmToneSourceKind.asset;
  }
  return customFileExists
      ? AlarmToneSourceKind.deviceFile
      : AlarmToneSourceKind.fallbackAsset;
}

/// Copies [source] into [tonesDir] under a sanitized, collision-safe name
/// and returns the destination absolute path.
Future<String> copyToneFile(File source, Directory tonesDir) async {
  await tonesDir.create(recursive: true);
  final base = p.basename(source.path).replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  final stamp = DateTime.now().microsecondsSinceEpoch;
  final destination = File(p.join(tonesDir.path, '${stamp}_$base'));
  await source.copy(destination.path);
  return destination.path;
}

/// Opens the system audio picker and copies the chosen file into
/// app-private storage. Returns the stored absolute path, or null when the
/// user cancels or picking/copying fails.
Future<String?> pickAndStoreCustomTone() async {
  try {
    final picked = await FilePicker.pickFile(type: FileType.audio);
    final pickedPath = picked?.path;
    if (pickedPath == null) return null;

    final supportDir = await getApplicationSupportDirectory();
    final tonesDir = Directory(p.join(supportDir.path, 'tones'));
    return await copyToneFile(File(pickedPath), tonesDir);
  } catch (_) {
    return null;
  }
}
