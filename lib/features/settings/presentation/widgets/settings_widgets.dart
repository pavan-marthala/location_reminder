import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/core/widgets/app_motion.dart';
import 'package:reminders/core/widgets/app_radial_background.dart';
import 'package:reminders/core/widgets/app_svg_icon.dart';
import 'package:reminders/generated/assets.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_enums.dart';

/// Display name for an alarm tone path. Bundled tones are matched by name;
/// a custom tone shows its file name.
String alarmToneName(String? path) {
  if (path == null) return 'Daybreak';
  if (path == Assets.audioDaybreak || path.contains('Daybreak')) {
    return 'Daybreak';
  }
  if (path == Assets.audioSlowmorning ||
      path.contains('SlowMorning') ||
      path.contains('Slow_Morning')) {
    return 'Slow Morning';
  }
  if (path == Assets.audioTheWakeUpEarthDay ||
      path.contains('Earth_Day') ||
      path.contains('EarthDay')) {
    return 'Earth Day';
  }
  return path.split('/').last;
}

/// The settings pages' background: a wash of [AppColors.screenWash] fading out
/// from the top centre over [AppColors.background].
class SettingsBackground extends StatelessWidget {
  final Widget child;

  const SettingsBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppRadialBackground(
      center: Alignment.topCenter,
      radiusX: 1.3,
      radiusY: 0.42,
      colors: [colors.screenWash, colors.background.withValues(alpha: 0)],
      stops: const [0, 1],
      base: colors.background,
      child: child,
    );
  }
}

/// The page title row: a round back button and a 30px heading.
class SettingsPageHeader extends StatelessWidget {
  final String title;

  const SettingsPageHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    return Row(
      children: [
        PressScale(
          scale: 0.95,
          onTap: () => Navigator.of(context).maybePop(),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: colors.border),
            ),
            alignment: Alignment.center,
            child: AppSvgIcon(
              body: AppIconPaths.chevronLeft,
              color: colors.textPrimary,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            title,
            style: typography.displaySmall.copyWith(
              fontSize: 30,
              height: 34 / 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.75,
              color: colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// The 120px fade at the bottom of a settings page, into the background.
class SettingsBottomFade extends StatelessWidget {
  const SettingsBottomFade({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: 120,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colors.background.withValues(alpha: 0),
                colors.background,
              ],
              stops: const [0, 0.8],
            ),
          ),
        ),
      ),
    );
  }
}

/// An uppercase section label, as in the designs (12px, w800, tracked).
class SettingsSectionLabel extends StatelessWidget {
  final String text;

  const SettingsSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 0, 10),
      child: Text(
        text.toUpperCase(),
        style: typography.bodySmall.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 12 * 0.09,
          color: colors.textTertiary,
        ),
      ),
    );
  }
}

/// A white 24px-radius card with the design's hairline border.
class SettingsCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SettingsCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 4),
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border),
      ),
      child: child,
    );
  }
}

/// A round coloured badge holding an icon.
class SettingsIconCircle extends StatelessWidget {
  final String icon;
  final Color background;
  final Color color;
  final double size;
  final double iconSize;

  const SettingsIconCircle({
    super.key,
    required this.icon,
    required this.background,
    required this.color,
    this.size = 42,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: AppSvgIcon(body: icon, color: color, size: iconSize),
    );
  }
}

/// One tappable row inside a [SettingsCard]: icon, title, subtitle and a
/// trailing widget. Rows divide with a hairline except the last.
class SettingsRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;
  final Color? subtitleColor;
  final FontWeight subtitleWeight;

  const SettingsRow({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showDivider = true,
    this.subtitleColor,
    this.subtitleWeight = FontWeight.w500,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final content = Container(
      constraints: const BoxConstraints(minHeight: 66),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: colors.border))
            : null,
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: typography.bodyLarge.copyWith(
                    fontSize: 15,
                    height: 20 / 15,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: typography.bodySmall.copyWith(
                      fontSize: 12.5,
                      height: 17 / 12.5,
                      fontWeight: subtitleWeight,
                      color: subtitleColor ?? colors.textTertiary,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
    if (onTap == null) return content;
    return PressScale(scale: 0.99, onTap: onTap, child: content);
  }
}

/// A 52 x 30 switch with a 24px knob that slides on the design's spring curve.
class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AppSwitch({super.key, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: designSpring,
        width: 52,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? colors.primary : colors.borderLight,
          borderRadius: BorderRadius.circular(15),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 280),
          curve: designSpring,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colors.black.withValues(alpha: 0.18),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A pill with an icon-free label: green for granted, amber for denied.
class PermissionChip extends StatelessWidget {
  final bool granted;

  const PermissionChip({super.key, required this.granted});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final background = granted ? colors.successLight : colors.warningLight;
    final foreground = granted ? colors.success : colors.warningDark;
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSvgIcon(
            body: granted ? AppIconPaths.check : AppIconPaths.warning,
            color: foreground,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            granted ? 'Granted' : 'Denied',
            style: typography.bodySmall.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}

/// The three vibration patterns from the design, drawn as bars.
class VibrationPatternGlyph extends StatelessWidget {
  final VibrationPattern pattern;
  final Color color;

  const VibrationPatternGlyph({
    super.key,
    required this.pattern,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(84, 34),
      painter: _PatternPainter(pattern: pattern, color: color),
    );
  }
}

class _PatternPainter extends CustomPainter {
  final VibrationPattern pattern;
  final Color color;

  const _PatternPainter({required this.pattern, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    // Bars are laid out in the design's 84 x 34 viewBox.
    void bar(double x, double y, double w, double h, double r) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        paint,
      );
    }

    switch (pattern) {
      case VibrationPattern.defaultPattern:
        for (final x in <double>[4, 20, 36, 52, 68]) {
          bar(x, 10, 8, 14, 4);
        }
      case VibrationPattern.strong:
        const heights = <double>[22, 32, 22, 32, 22];
        const xs = <double>[2, 18, 34, 50, 66];
        for (var i = 0; i < xs.length; i++) {
          bar(xs[i], (34 - heights[i]) / 2, 10, heights[i], 4);
        }
      case VibrationPattern.emergency:
        for (final x in <double>[2, 12, 22]) {
          bar(x, 10, 6, 14, 3);
        }
        for (final x in <double>[36, 54, 72]) {
          bar(x, 10, 12, 14, 6);
        }
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) =>
      old.pattern != pattern || old.color != color;
}
