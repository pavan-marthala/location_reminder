import 'package:material_ui/material_ui.dart';

import '../onboarding_step.dart';

/// Colours for one onboarding screen, taken from the approved designs.
class OnboardingPalette {
  final Color background;
  final Color text;
  final Color body;

  /// Colour of the completed and current progress segments.
  final Color accent;
  final Color actionBackground;
  final Color actionForeground;
  final Color actionIconBackground;
  final Color actionIconForeground;
  final Color skipBackground;
  final Color skipForeground;

  const OnboardingPalette({
    required this.background,
    required this.text,
    required this.body,
    required this.accent,
    required this.actionBackground,
    required this.actionForeground,
    required this.actionIconBackground,
    required this.actionIconForeground,
    required this.skipBackground,
    required this.skipForeground,
  });
}

/// One palette per onboarding step. The step order matches [OnboardingStep].
class OnboardingPalettes {
  OnboardingPalettes._();

  static final welcome = OnboardingPalette(
    background: const Color(0xFF2E3B86),
    text: const Color(0xFFF6F1E7),
    body: const Color(0xFFF6F1E7).withValues(alpha: 0.84),
    accent: const Color(0xFFDDA463),
    actionBackground: const Color(0xFFF6F1E7),
    actionForeground: const Color(0xFF2E3B86),
    actionIconBackground: const Color(0xFF2E3B86),
    actionIconForeground: const Color(0xFFF6F1E7),
    skipBackground: Colors.transparent,
    skipForeground: const Color(0xFFF6F1E7),
  );

  static final location = OnboardingPalette(
    background: const Color(0xFFF3EBDD),
    text: const Color(0xFF14172E),
    body: const Color(0xFF444768),
    accent: const Color(0xFF2E3B86),
    actionBackground: const Color(0xFF2E3B86),
    actionForeground: const Color(0xFFF6F1E7),
    actionIconBackground: const Color(0xFFDDA463),
    actionIconForeground: const Color(0xFF14172E),
    skipBackground: const Color(0xFF14172E).withValues(alpha: 0.08),
    skipForeground: const Color(0xFF14172E),
  );

  static final allTheTime = OnboardingPalette(
    background: const Color(0xFF101326),
    text: const Color(0xFFF6F1E7),
    body: const Color(0xFFF6F1E7).withValues(alpha: 0.8),
    accent: const Color(0xFFDDA463),
    actionBackground: const Color(0xFFDDA463),
    actionForeground: const Color(0xFF14172E),
    actionIconBackground: const Color(0xFF14172E),
    actionIconForeground: const Color(0xFFDDA463),
    skipBackground: const Color(0xFFF6F1E7).withValues(alpha: 0.14),
    skipForeground: const Color(0xFFF6F1E7),
  );

  static final notifications = OnboardingPalette(
    background: const Color(0xFFE3C9A3),
    text: const Color(0xFF14172E),
    body: const Color(0xFF14172E).withValues(alpha: 0.84),
    accent: const Color(0xFF14172E),
    actionBackground: const Color(0xFF14172E),
    actionForeground: const Color(0xFFF6F1E7),
    actionIconBackground: const Color(0xFFDDA463),
    actionIconForeground: const Color(0xFF14172E),
    skipBackground: const Color(0xFF14172E).withValues(alpha: 0.12),
    skipForeground: const Color(0xFF14172E),
  );

  static final fullScreen = OnboardingPalette(
    background: const Color(0xFFCFCBE4),
    text: const Color(0xFF14172E),
    body: const Color(0xFF363A66),
    accent: const Color(0xFF2E3B86),
    actionBackground: const Color(0xFF14172E),
    actionForeground: const Color(0xFFF6F1E7),
    actionIconBackground: const Color(0xFFDDA463),
    actionIconForeground: const Color(0xFF14172E),
    skipBackground: const Color(0xFF14172E).withValues(alpha: 0.1),
    skipForeground: const Color(0xFF14172E),
  );

  static final background = OnboardingPalette(
    background: const Color(0xFFBCD8C8),
    text: const Color(0xFF14172E),
    body: const Color(0xFF2A4036),
    accent: const Color(0xFF14172E),
    actionBackground: const Color(0xFF14172E),
    actionForeground: const Color(0xFFF6F1E7),
    actionIconBackground: const Color(0xFFBCD8C8),
    actionIconForeground: const Color(0xFF14172E),
    skipBackground: const Color(0xFF14172E).withValues(alpha: 0.1),
    skipForeground: const Color(0xFF14172E),
  );

  static final done = OnboardingPalette(
    background: const Color(0xFF2E3B86),
    text: const Color(0xFFF6F1E7),
    body: const Color(0xFFF6F1E7).withValues(alpha: 0.84),
    accent: const Color(0xFFDDA463),
    actionBackground: const Color(0xFFF6F1E7),
    actionForeground: const Color(0xFF2E3B86),
    actionIconBackground: const Color(0xFF2E3B86),
    actionIconForeground: const Color(0xFFF6F1E7),
    skipBackground: const Color(0xFFF6F1E7).withValues(alpha: 0.18),
    skipForeground: const Color(0xFFF6F1E7),
  );

  /// Palette for [step]. Both location steps use their own screen colours.
  static OnboardingPalette forStep(OnboardingStep step) => switch (step) {
    OnboardingStep.welcome => welcome,
    OnboardingStep.locationWhileInUse => location,
    OnboardingStep.locationAlways => allTheTime,
    OnboardingStep.notifications => notifications,
    OnboardingStep.fullScreen => fullScreen,
    OnboardingStep.backgroundActivity => background,
    OnboardingStep.finish => done,
  };
}
