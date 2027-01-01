import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/services/alarm_service.dart';
import 'package:reminders/core/services/custom_tone_storage.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/core/widgets/app_sheet.dart';
import 'package:reminders/core/widgets/app_svg_icon.dart';
import 'package:reminders/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:reminders/generated/assets.dart';

/// Opens the alarm tone picker. Resolves to the chosen tone path, or null if
/// the sheet was dismissed. The caller saves the choice.
Future<String?> showAlarmToneSheet(
  BuildContext context, {
  required String? currentPath,
}) {
  return showAppSheet<String>(
    context,
    builder: (_) => _AlarmToneSheet(currentPath: currentPath),
  );
}

class _AlarmToneSheet extends StatefulWidget {
  final String? currentPath;

  const _AlarmToneSheet({required this.currentPath});

  @override
  State<_AlarmToneSheet> createState() => _AlarmToneSheetState();
}

class _AlarmToneSheetState extends State<_AlarmToneSheet> {
  static const _bundled = <({String path, String name})>[
    (path: Assets.audioDaybreak, name: 'Daybreak'),
    (path: Assets.audioSlowmorning, name: 'Slow Morning'),
    (path: Assets.audioTheWakeUpEarthDay, name: 'Earth Day'),
  ];

  late String _selected;
  String? _customPath;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentPath ?? Assets.audioDaybreak;
    if (isCustomTonePath(_selected)) _customPath = _selected;
  }

  @override
  void dispose() {
    // Stop any preview still ringing when the sheet closes.
    unawaited(getIt<AlarmService>().stopAlarm());
    super.dispose();
  }

  /// Selects a tone and plays it once so the user can hear it.
  void _preview(String path) {
    setState(() => _selected = path);
    unawaited(getIt<AlarmService>().playAlarm(path));
  }

  Future<void> _pickFromDevice() async {
    final path = await pickAndStoreCustomTone();
    if (path == null || !mounted) return;
    setState(() => _customPath = path);
    _preview(path);
  }

  void _useTone() {
    unawaited(getIt<AlarmService>().stopAlarm());
    Navigator.of(context).pop(_selected);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final bundledPaths = _bundled.map((t) => t.path).toSet();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Alarm tone',
          style: typography.displaySmall.copyWith(
            fontSize: 24,
            height: 28 / 24,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap play to preview. Rings when you reach a stop.',
          style: typography.bodySmall.copyWith(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w500,
            color: colors.textTertiary,
          ),
        ),
        const SizedBox(height: 16),
        for (final tone in _bundled)
          _ToneRow(
            name: tone.name,
            selected: _selected == tone.path,
            onTap: () => _preview(tone.path),
          ),
        if (_customPath != null && !bundledPaths.contains(_customPath))
          _ToneRow(
            name: alarmToneName(_customPath),
            selected: _selected == _customPath,
            onTap: () => _preview(_customPath!),
          ),
        const SizedBox(height: 10),
        PressScale(
          scale: 0.97,
          onTap: _pickFromDevice,
          child: CustomPaint(
            painter: _DashedRRectPainter(color: colors.borderLight),
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  SettingsIconCircle(
                    icon: AppIconPaths.folder,
                    background: colors.primary100,
                    color: colors.primary,
                    size: 38,
                    iconSize: 19,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Choose from your device',
                          style: typography.bodyLarge.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          'MP3, WAV or OGG file',
                          style: typography.bodySmall.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: colors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        PressScale(
          scale: 0.95,
          onTap: _useTone,
          child: Container(
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Text(
              'Use this tone',
              style: typography.bodyLarge.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ToneRow extends StatelessWidget {
  final String name;
  final bool selected;
  final VoidCallback onTap;

  const _ToneRow({
    required this.name,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: PressScale(
        scale: 0.98,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: designEnter,
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? colors.primary100 : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              SettingsIconCircle(
                icon: selected ? AppIconPaths.equalizer : AppIconPaths.play,
                background: selected ? colors.primary : colors.white,
                color: selected ? colors.white : colors.primary,
                size: 38,
                iconSize: 18,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: typography.bodyLarge.copyWith(
                    fontSize: 15.5,
                    height: 20 / 15.5,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (selected)
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: AppSvgIcon(
                    body: AppIconPaths.check,
                    color: colors.white,
                    size: 14,
                  ),
                )
              else
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.borderLight, width: 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A rounded-rectangle outline drawn with dashes, for the device-file button.
class _DashedRRectPainter extends CustomPainter {
  final Color color;

  const _DashedRRectPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(18),
    ).deflate(0.75);
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    const dash = 6.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) => old.color != color;
}
