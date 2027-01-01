import 'package:material_ui/material_ui.dart';

/// Location Reminder palette. Light = the designed screens. Dark = same hues, inverted scales.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  // -- Primary - Indigo (from the onboarding / home design) --
  final Color primary;
  final Color primary50;
  final Color primary100;
  final Color primary200;
  final Color primary300;
  final Color primary400;
  final Color primary500;
  final Color primary600;
  final Color primary800;
  final Color primary900;
  final Color primary950;
  // -- Secondary - Honey --
  final Color secondary;
  final Color secondary50;
  final Color secondary100;
  final Color secondary200;
  final Color secondary300;
  final Color secondary400;
  final Color secondary500;
  final Color secondary600;
  final Color secondary800;
  final Color secondary900;
  final Color secondary950;
  // -- Neutrals --
  final Color white;
  final Color black;
  final Color background;
  final Color surfaceLight;
  final Color surfaceDark;
  // -- Text --
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color text4;
  final Color text5;
  // -- Borders --
  final Color border;
  final Color borderLight;
  final Color activeBorder;
  final Color inActiveBorder;
  // -- Components --
  final Color card;
  final Color accent2;
  final Color accent3;
  // -- Grays --
  final Color gray;
  final Color gray2;
  final Color gray4;
  // -- Browns (amber / warn tones) --
  final Color brown;
  final Color brownLight;
  final Color brownExtraLight;
  // -- Status --
  final Color activeStatus;
  final Color inActiveStatus;
  final Color error;
  final Color errorLight;
  final Color errorExtraLight;
  final Color errorDark;
  final Color success;
  final Color successLight;
  final Color successDark;
  final Color warning;
  final Color warningLight;
  final Color warningDark;
  // -- Extra tokens used by the designed screens --
  final Color screenWash;
  final Color nearTint;
  final Color midTint;
  final Color farTint;
  final Color alarmTop;
  final Color alarmMid;
  final Color alarmBottom;

  const AppColors({
    required this.primary,
    required this.primary50,
    required this.primary100,
    required this.primary200,
    required this.primary300,
    required this.primary400,
    required this.primary500,
    required this.primary600,
    required this.primary800,
    required this.primary900,
    required this.primary950,
    required this.secondary,
    required this.secondary50,
    required this.secondary100,
    required this.secondary200,
    required this.secondary300,
    required this.secondary400,
    required this.secondary500,
    required this.secondary600,
    required this.secondary800,
    required this.secondary900,
    required this.secondary950,
    required this.white,
    required this.black,
    required this.background,
    required this.surfaceLight,
    required this.surfaceDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.text4,
    required this.text5,
    required this.border,
    required this.borderLight,
    required this.activeBorder,
    required this.inActiveBorder,
    required this.card,
    required this.accent2,
    required this.accent3,
    required this.gray,
    required this.gray2,
    required this.gray4,
    required this.brown,
    required this.brownLight,
    required this.brownExtraLight,
    required this.activeStatus,
    required this.inActiveStatus,
    required this.error,
    required this.errorLight,
    required this.errorExtraLight,
    required this.errorDark,
    required this.success,
    required this.successLight,
    required this.successDark,
    required this.warning,
    required this.warningLight,
    required this.warningDark,
    required this.screenWash,
    required this.nearTint,
    required this.midTint,
    required this.farTint,
    required this.alarmTop,
    required this.alarmMid,
    required this.alarmBottom,
  });

  // -- Dark preset --
  static const dark = AppColors(
    // Primary - Indigo (from the onboarding / home design)
    primary: Color(0xFF6571C6),
    primary50: Color(0xFF0F1433), // app background wash
    primary100: Color(0xFF1A2252), // tint: chips, icon circles
    primary200: Color(0xFF26316F),
    primary300: Color(0xFF3A4894),
    primary400: Color(0xFF5663B0), // brand indigo
    primary500: Color(0xFF6571C6),
    primary600: Color(0xFF8B95DC),
    primary800: Color(0xFFCDD2F3),
    primary900: Color(0xFFE3E6F2),
    primary950: Color(0xFFF3F4FA),
    // Secondary - Honey
    secondary: Color(0xFFDDA463), // honey accent: FAB, warnings, alarm button
    secondary50: Color(0xFF2E1C05),
    secondary100: Color(0xFF5A3A0C), // warning banner
    secondary200: Color(0xFF7A4F12),
    secondary300: Color(0xFFA66D2F),
    secondary400: Color(0xFFC98A45),
    secondary500: Color(0xFFDDA463),
    secondary600: Color(0xFFE8BB82),
    secondary800: Color(0xFFF3E2C4), // text on honey tint
    secondary900: Color(0xFFFAF3E6),
    secondary950: Color(0xFFFFFAF0),
    // Neutrals
    white: Color(0xFFFFFFFF),
    black: Color(0xFF000000),
    background: Color(0xFF0E1024), // screen background
    surfaceLight: Color(0xFF181B38), // cards, sheets
    surfaceDark: Color(0xFF242850),
    // Text
    textPrimary: Color(0xFFF3F4FA), // ink
    textSecondary: Color(0xFFC9CDE6),
    textTertiary: Color(0xFF9498B8), // muted
    text4: Color(0xFF6E7294),
    text5: Color(0xFF50547A),
    // Borders
    border: Color(0xFF2A2E55), // ink at 9% on light
    borderLight: Color(0xFF3C4170),
    activeBorder: Color(0xFF6571C6),
    inActiveBorder: Color(0xFF3C4170),
    // Components
    card: Color(0xFF181B38),
    accent2: Color(0xFF8B95DC),
    accent3: Color(0xFFDDA463),
    // Grays
    gray: Color(0xFF6E7294),
    gray2: Color(0xFF9498B8),
    gray4: Color(0xFF2A2E55),
    // Browns (amber / warn tones)
    brown: Color(0xFFDDA463),
    brownLight: Color(0xFF4A3510),
    brownExtraLight: Color(0xFF2E2108),
    // Status
    activeStatus: Color(0xFF5FB58A), // granted / active
    inActiveStatus: Color(0xFF6E7294), // switch off track
    error: Color(0xFFEF7A70), // not in the design, muted red chosen to match
    errorLight: Color(0xFF4A1F1C),
    errorExtraLight: Color(0xFF361513),
    errorDark: Color(0xFFD9574D),
    success: Color(0xFF5FB58A),
    successLight: Color(0xFF1F3A2C), // granted chip
    successDark: Color(0xFF3E8A63),
    warning: Color(0xFFDDA463),
    warningLight: Color(0xFF4A3510),
    warningDark: Color(0xFFE8BB82),
    // Extra tokens used by the designed screens
    screenWash: Color(0xFF1A2050), // soft top glow on home / settings
    nearTint: Color(0xFF4A3510), // reminder card: near
    midTint: Color(0xFF1F3A2C), // reminder card: mid
    farTint: Color(0xFF2A2E66), // reminder card: far
    alarmTop: Color(0xFF3D4BA0), // alarm + splash gradient, top glow
    alarmMid: Color(0xFF2E3B86), // alarm + splash gradient, middle
    alarmBottom: Color(0xFF222C6B), // alarm + splash gradient, bottom
  );

  // -- Light preset --
  static const light = AppColors(
    // Primary - Indigo (from the onboarding / home design)
    primary: Color(0xFF2E3B86),
    primary50: Color(0xFFF3F4FA), // app background wash
    primary100: Color(0xFFE3E6F2), // tint: chips, icon circles
    primary200: Color(0xFFC4CAE6),
    primary300: Color(0xFF7985C4),
    primary400: Color(0xFF2E3B86), // brand indigo
    primary500: Color(0xFF26316F),
    primary600: Color(0xFF1F295E),
    primary800: Color(0xFF161D45),
    primary900: Color(0xFF0F1433),
    primary950: Color(0xFF090C21),
    // Secondary - Honey
    secondary: Color(0xFFDDA463), // honey accent: FAB, warnings, alarm button
    secondary50: Color(0xFFFAF3E6),
    secondary100: Color(0xFFF3E2C4), // warning banner
    secondary200: Color(0xFFEBCB9A),
    secondary300: Color(0xFFE4B77D),
    secondary400: Color(0xFFDDA463),
    secondary500: Color(0xFFC98A45),
    secondary600: Color(0xFFA66D2F),
    secondary800: Color(0xFF6B430D), // text on honey tint
    secondary900: Color(0xFF4A2E09),
    secondary950: Color(0xFF2E1C05),
    // Neutrals
    white: Color(0xFFFFFFFF),
    black: Color(0xFF000000),
    background: Color(0xFFF3F4FA), // screen background
    surfaceLight: Color(0xFFFFFFFF), // cards, sheets
    surfaceDark: Color(0xFFE3E6F2),
    // Text
    textPrimary: Color(0xFF14172E), // ink
    textSecondary: Color(0xFF4A4D70),
    textTertiary: Color(0xFF5E6180), // muted
    text4: Color(0xFF8A8DA8),
    text5: Color(0xFFC5C9DB),
    // Borders
    border: Color(0x1714172E), // ink at 9% on light
    borderLight: Color(0xFFC5C9DB),
    activeBorder: Color(0xFF2E3B86),
    inActiveBorder: Color(0xFFC5C9DB),
    // Components
    card: Color(0xFFFFFFFF),
    accent2: Color(0xFF2E3B86),
    accent3: Color(0xFFDDA463),
    // Grays
    gray: Color(0xFF8A8DA8),
    gray2: Color(0xFF5E6180),
    gray4: Color(0xFFE3E6F2),
    // Browns (amber / warn tones)
    brown: Color(0xFF6B430D),
    brownLight: Color(0xFFF3E2C4),
    brownExtraLight: Color(0xFFFAF3E6),
    // Status
    activeStatus: Color(0xFF2F5E46), // granted / active
    inActiveStatus: Color(0xFFC5C9DB), // switch off track
    error: Color(0xFFB5483F), // not in the design, muted red chosen to match
    errorLight: Color(0xFFF6DAD6),
    errorExtraLight: Color(0xFFFBECEA),
    errorDark: Color(0xFF8E322B),
    success: Color(0xFF2F5E46),
    successLight: Color(0xFFD4E5DA), // granted chip
    successDark: Color(0xFF1F4A37),
    warning: Color(0xFFDDA463),
    warningLight: Color(0xFFF3E2C4),
    warningDark: Color(0xFF6B430D),
    // Extra tokens used by the designed screens
    screenWash: Color(0xFFDFE4F7), // soft top glow on home / settings
    nearTint: Color(0xFFF0DDBF), // reminder card: near
    midTint: Color(0xFFD4E5DA), // reminder card: mid
    farTint: Color(0xFFDDD9EE), // reminder card: far
    alarmTop: Color(0xFF3D4BA0), // alarm + splash gradient, top glow
    alarmMid: Color(0xFF2E3B86), // alarm + splash gradient, middle
    alarmBottom: Color(0xFF222C6B), // alarm + splash gradient, bottom
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? primary50,
    Color? primary100,
    Color? primary200,
    Color? primary300,
    Color? primary400,
    Color? primary500,
    Color? primary600,
    Color? primary800,
    Color? primary900,
    Color? primary950,
    Color? secondary,
    Color? secondary50,
    Color? secondary100,
    Color? secondary200,
    Color? secondary300,
    Color? secondary400,
    Color? secondary500,
    Color? secondary600,
    Color? secondary800,
    Color? secondary900,
    Color? secondary950,
    Color? white,
    Color? black,
    Color? background,
    Color? surfaceLight,
    Color? surfaceDark,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? text4,
    Color? text5,
    Color? border,
    Color? borderLight,
    Color? activeBorder,
    Color? inActiveBorder,
    Color? card,
    Color? accent2,
    Color? accent3,
    Color? gray,
    Color? gray2,
    Color? gray4,
    Color? brown,
    Color? brownLight,
    Color? brownExtraLight,
    Color? activeStatus,
    Color? inActiveStatus,
    Color? error,
    Color? errorLight,
    Color? errorExtraLight,
    Color? errorDark,
    Color? success,
    Color? successLight,
    Color? successDark,
    Color? warning,
    Color? warningLight,
    Color? warningDark,
    Color? screenWash,
    Color? nearTint,
    Color? midTint,
    Color? farTint,
    Color? alarmTop,
    Color? alarmMid,
    Color? alarmBottom,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      primary50: primary50 ?? this.primary50,
      primary100: primary100 ?? this.primary100,
      primary200: primary200 ?? this.primary200,
      primary300: primary300 ?? this.primary300,
      primary400: primary400 ?? this.primary400,
      primary500: primary500 ?? this.primary500,
      primary600: primary600 ?? this.primary600,
      primary800: primary800 ?? this.primary800,
      primary900: primary900 ?? this.primary900,
      primary950: primary950 ?? this.primary950,
      secondary: secondary ?? this.secondary,
      secondary50: secondary50 ?? this.secondary50,
      secondary100: secondary100 ?? this.secondary100,
      secondary200: secondary200 ?? this.secondary200,
      secondary300: secondary300 ?? this.secondary300,
      secondary400: secondary400 ?? this.secondary400,
      secondary500: secondary500 ?? this.secondary500,
      secondary600: secondary600 ?? this.secondary600,
      secondary800: secondary800 ?? this.secondary800,
      secondary900: secondary900 ?? this.secondary900,
      secondary950: secondary950 ?? this.secondary950,
      white: white ?? this.white,
      black: black ?? this.black,
      background: background ?? this.background,
      surfaceLight: surfaceLight ?? this.surfaceLight,
      surfaceDark: surfaceDark ?? this.surfaceDark,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      text4: text4 ?? this.text4,
      text5: text5 ?? this.text5,
      border: border ?? this.border,
      borderLight: borderLight ?? this.borderLight,
      activeBorder: activeBorder ?? this.activeBorder,
      inActiveBorder: inActiveBorder ?? this.inActiveBorder,
      card: card ?? this.card,
      accent2: accent2 ?? this.accent2,
      accent3: accent3 ?? this.accent3,
      gray: gray ?? this.gray,
      gray2: gray2 ?? this.gray2,
      gray4: gray4 ?? this.gray4,
      brown: brown ?? this.brown,
      brownLight: brownLight ?? this.brownLight,
      brownExtraLight: brownExtraLight ?? this.brownExtraLight,
      activeStatus: activeStatus ?? this.activeStatus,
      inActiveStatus: inActiveStatus ?? this.inActiveStatus,
      error: error ?? this.error,
      errorLight: errorLight ?? this.errorLight,
      errorExtraLight: errorExtraLight ?? this.errorExtraLight,
      errorDark: errorDark ?? this.errorDark,
      success: success ?? this.success,
      successLight: successLight ?? this.successLight,
      successDark: successDark ?? this.successDark,
      warning: warning ?? this.warning,
      warningLight: warningLight ?? this.warningLight,
      warningDark: warningDark ?? this.warningDark,
      screenWash: screenWash ?? this.screenWash,
      nearTint: nearTint ?? this.nearTint,
      midTint: midTint ?? this.midTint,
      farTint: farTint ?? this.farTint,
      alarmTop: alarmTop ?? this.alarmTop,
      alarmMid: alarmMid ?? this.alarmMid,
      alarmBottom: alarmBottom ?? this.alarmBottom,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      primary50: Color.lerp(primary50, other.primary50, t)!,
      primary100: Color.lerp(primary100, other.primary100, t)!,
      primary200: Color.lerp(primary200, other.primary200, t)!,
      primary300: Color.lerp(primary300, other.primary300, t)!,
      primary400: Color.lerp(primary400, other.primary400, t)!,
      primary500: Color.lerp(primary500, other.primary500, t)!,
      primary600: Color.lerp(primary600, other.primary600, t)!,
      primary800: Color.lerp(primary800, other.primary800, t)!,
      primary900: Color.lerp(primary900, other.primary900, t)!,
      primary950: Color.lerp(primary950, other.primary950, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondary50: Color.lerp(secondary50, other.secondary50, t)!,
      secondary100: Color.lerp(secondary100, other.secondary100, t)!,
      secondary200: Color.lerp(secondary200, other.secondary200, t)!,
      secondary300: Color.lerp(secondary300, other.secondary300, t)!,
      secondary400: Color.lerp(secondary400, other.secondary400, t)!,
      secondary500: Color.lerp(secondary500, other.secondary500, t)!,
      secondary600: Color.lerp(secondary600, other.secondary600, t)!,
      secondary800: Color.lerp(secondary800, other.secondary800, t)!,
      secondary900: Color.lerp(secondary900, other.secondary900, t)!,
      secondary950: Color.lerp(secondary950, other.secondary950, t)!,
      white: Color.lerp(white, other.white, t)!,
      black: Color.lerp(black, other.black, t)!,
      background: Color.lerp(background, other.background, t)!,
      surfaceLight: Color.lerp(surfaceLight, other.surfaceLight, t)!,
      surfaceDark: Color.lerp(surfaceDark, other.surfaceDark, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      text4: Color.lerp(text4, other.text4, t)!,
      text5: Color.lerp(text5, other.text5, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderLight: Color.lerp(borderLight, other.borderLight, t)!,
      activeBorder: Color.lerp(activeBorder, other.activeBorder, t)!,
      inActiveBorder: Color.lerp(inActiveBorder, other.inActiveBorder, t)!,
      card: Color.lerp(card, other.card, t)!,
      accent2: Color.lerp(accent2, other.accent2, t)!,
      accent3: Color.lerp(accent3, other.accent3, t)!,
      gray: Color.lerp(gray, other.gray, t)!,
      gray2: Color.lerp(gray2, other.gray2, t)!,
      gray4: Color.lerp(gray4, other.gray4, t)!,
      brown: Color.lerp(brown, other.brown, t)!,
      brownLight: Color.lerp(brownLight, other.brownLight, t)!,
      brownExtraLight: Color.lerp(brownExtraLight, other.brownExtraLight, t)!,
      activeStatus: Color.lerp(activeStatus, other.activeStatus, t)!,
      inActiveStatus: Color.lerp(inActiveStatus, other.inActiveStatus, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorLight: Color.lerp(errorLight, other.errorLight, t)!,
      errorExtraLight: Color.lerp(errorExtraLight, other.errorExtraLight, t)!,
      errorDark: Color.lerp(errorDark, other.errorDark, t)!,
      success: Color.lerp(success, other.success, t)!,
      successLight: Color.lerp(successLight, other.successLight, t)!,
      successDark: Color.lerp(successDark, other.successDark, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningLight: Color.lerp(warningLight, other.warningLight, t)!,
      warningDark: Color.lerp(warningDark, other.warningDark, t)!,
      screenWash: Color.lerp(screenWash, other.screenWash, t)!,
      nearTint: Color.lerp(nearTint, other.nearTint, t)!,
      midTint: Color.lerp(midTint, other.midTint, t)!,
      farTint: Color.lerp(farTint, other.farTint, t)!,
      alarmTop: Color.lerp(alarmTop, other.alarmTop, t)!,
      alarmMid: Color.lerp(alarmMid, other.alarmMid, t)!,
      alarmBottom: Color.lerp(alarmBottom, other.alarmBottom, t)!,
    );
  }
}
