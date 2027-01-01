import 'package:material_ui/material_ui.dart';

/// Location Reminder type scale.
/// Headings (display, headline, titleLarge): Bricolage Grotesque. Everything else: Manrope.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  final TextStyle displayLarge;
  final TextStyle displayMedium;
  final TextStyle displaySmall;
  final TextStyle headlineLarge;
  final TextStyle headlineMedium;
  final TextStyle headlineSmall;
  final TextStyle titleLarge;
  final TextStyle titleMedium;
  final TextStyle titleSmall;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle labelLarge;
  final TextStyle labelMedium;
  final TextStyle labelSmall;
  final TextStyle button;
  final TextStyle caption;

  const AppTypography({
    required this.displayLarge,
    required this.displayMedium,
    required this.displaySmall,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
    required this.button,
    required this.caption,
  });

  static const dark = AppTypography(
    displayLarge: TextStyle(
      fontSize: 72,
      fontWeight: FontWeight.w700,
      height: 1.05,
      letterSpacing: -2.88,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFFF3F4FA),
    ),
    displayMedium: TextStyle(
      fontSize: 46,
      fontWeight: FontWeight.w700,
      height: 1.0,
      letterSpacing: -1.4,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFFF3F4FA),
    ),
    displaySmall: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      height: 1.12,
      letterSpacing: -0.7,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFFF3F4FA),
    ),
    headlineLarge: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w700,
      height: 1.15,
      letterSpacing: -0.6,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFFF3F4FA),
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.15,
      letterSpacing: -0.56,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFFF3F4FA),
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.48,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFFF3F4FA),
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.44,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFFF3F4FA),
    ),
    titleMedium: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w800,
      height: 1.3,
      fontFamily: 'Manrope',
      color: Color(0xFFF3F4FA),
    ),
    titleSmall: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.35,
      fontFamily: 'Manrope',
      color: Color(0xFFF3F4FA),
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.45,
      fontFamily: 'Manrope',
      color: Color(0xFFC9CDE6),
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.45,
      fontFamily: 'Manrope',
      color: Color(0xFFC9CDE6),
    ),
    bodySmall: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      height: 1.4,
      fontFamily: 'Manrope',
      color: Color(0xFF9498B8),
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.4,
      letterSpacing: 0.1,
      fontFamily: 'Manrope',
      color: Color(0xFFC9CDE6),
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      height: 1.35,
      letterSpacing: 0.2,
      fontFamily: 'Manrope',
      color: Color(0xFF9498B8),
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w800,
      height: 1.35,
      letterSpacing: 1.0,
      fontFamily: 'Manrope',
      color: Color(0xFF6E7294),
    ),
    button: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w800,
      height: 1.3,
      letterSpacing: 0.9,
      fontFamily: 'Manrope',
      color: Color(0xFFFFFFFF),
    ),
    caption: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.35,
      letterSpacing: 0.2,
      fontFamily: 'Manrope',
      color: Color(0xFF9498B8),
    ),
  );

  static const light = AppTypography(
    displayLarge: TextStyle(
      fontSize: 72,
      fontWeight: FontWeight.w700,
      height: 1.05,
      letterSpacing: -2.88,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFF14172E),
    ),
    displayMedium: TextStyle(
      fontSize: 46,
      fontWeight: FontWeight.w700,
      height: 1.0,
      letterSpacing: -1.4,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFF14172E),
    ),
    displaySmall: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      height: 1.12,
      letterSpacing: -0.7,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFF14172E),
    ),
    headlineLarge: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w700,
      height: 1.15,
      letterSpacing: -0.6,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFF14172E),
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.15,
      letterSpacing: -0.56,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFF14172E),
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.48,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFF14172E),
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.44,
      fontFamily: 'Bricolage Grotesque',
      color: Color(0xFF14172E),
    ),
    titleMedium: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w800,
      height: 1.3,
      fontFamily: 'Manrope',
      color: Color(0xFF14172E),
    ),
    titleSmall: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.35,
      fontFamily: 'Manrope',
      color: Color(0xFF14172E),
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.45,
      fontFamily: 'Manrope',
      color: Color(0xFF4A4D70),
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.45,
      fontFamily: 'Manrope',
      color: Color(0xFF4A4D70),
    ),
    bodySmall: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      height: 1.4,
      fontFamily: 'Manrope',
      color: Color(0xFF5E6180),
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.4,
      letterSpacing: 0.1,
      fontFamily: 'Manrope',
      color: Color(0xFF4A4D70),
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      height: 1.35,
      letterSpacing: 0.2,
      fontFamily: 'Manrope',
      color: Color(0xFF5E6180),
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w800,
      height: 1.35,
      letterSpacing: 1.0,
      fontFamily: 'Manrope',
      color: Color(0xFF8A8DA8),
    ),
    button: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w800,
      height: 1.3,
      letterSpacing: 0.9,
      fontFamily: 'Manrope',
      color: Color(0xFFFFFFFF),
    ),
    caption: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.35,
      letterSpacing: 0.2,
      fontFamily: 'Manrope',
      color: Color(0xFF5E6180),
    ),
  );

  @override
  AppTypography copyWith({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? headlineSmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
    TextStyle? button,
    TextStyle? caption,
  }) {
    return AppTypography(
      displayLarge: displayLarge ?? this.displayLarge,
      displayMedium: displayMedium ?? this.displayMedium,
      displaySmall: displaySmall ?? this.displaySmall,
      headlineLarge: headlineLarge ?? this.headlineLarge,
      headlineMedium: headlineMedium ?? this.headlineMedium,
      headlineSmall: headlineSmall ?? this.headlineSmall,
      titleLarge: titleLarge ?? this.titleLarge,
      titleMedium: titleMedium ?? this.titleMedium,
      titleSmall: titleSmall ?? this.titleSmall,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      bodyMedium: bodyMedium ?? this.bodyMedium,
      bodySmall: bodySmall ?? this.bodySmall,
      labelLarge: labelLarge ?? this.labelLarge,
      labelMedium: labelMedium ?? this.labelMedium,
      labelSmall: labelSmall ?? this.labelSmall,
      button: button ?? this.button,
      caption: caption ?? this.caption,
    );
  }

  @override
  AppTypography lerp(covariant ThemeExtension<AppTypography>? other, double t) {
    if (other is! AppTypography) return this;
    return AppTypography(
      displayLarge: TextStyle.lerp(displayLarge, other.displayLarge, t)!,
      displayMedium: TextStyle.lerp(displayMedium, other.displayMedium, t)!,
      displaySmall: TextStyle.lerp(displaySmall, other.displaySmall, t)!,
      headlineLarge: TextStyle.lerp(headlineLarge, other.headlineLarge, t)!,
      headlineMedium: TextStyle.lerp(headlineMedium, other.headlineMedium, t)!,
      headlineSmall: TextStyle.lerp(headlineSmall, other.headlineSmall, t)!,
      titleLarge: TextStyle.lerp(titleLarge, other.titleLarge, t)!,
      titleMedium: TextStyle.lerp(titleMedium, other.titleMedium, t)!,
      titleSmall: TextStyle.lerp(titleSmall, other.titleSmall, t)!,
      bodyLarge: TextStyle.lerp(bodyLarge, other.bodyLarge, t)!,
      bodyMedium: TextStyle.lerp(bodyMedium, other.bodyMedium, t)!,
      bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t)!,
      labelLarge: TextStyle.lerp(labelLarge, other.labelLarge, t)!,
      labelMedium: TextStyle.lerp(labelMedium, other.labelMedium, t)!,
      labelSmall: TextStyle.lerp(labelSmall, other.labelSmall, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
    );
  }
}
