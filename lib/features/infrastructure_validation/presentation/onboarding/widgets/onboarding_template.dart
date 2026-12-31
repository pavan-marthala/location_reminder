import 'package:material_ui/material_ui.dart';
import 'package:reminders/core/theme/app_theme.dart';

import 'onboarding_perk.dart';

/// Shared layout for every onboarding step.
///
/// Full-height hero image at the back, a fade to the background colour, and a
/// bottom panel with fixed slots in this order: headline, description, perks,
/// notice, primary action, secondary action. Each slot is its own widget, so
/// a step never has to position things itself and nothing overlaps. If the
/// panel is taller than its limit it scrolls rather than covering the hero.
class OnboardingTemplate extends StatelessWidget {
  final String imagePath;
  final String headline;
  final String description;
  final List<String> perks;
  final Widget? notice;
  final Widget primaryAction;
  final Widget? secondaryAction;

  const OnboardingTemplate({
    super.key,
    required this.imagePath,
    required this.headline,
    required this.description,
    this.perks = const [],
    this.notice,
    required this.primaryAction,
    this.secondaryAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final size = MediaQuery.sizeOf(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: size.height,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            builder: (context, opacity, child) =>
                Opacity(opacity: opacity, child: child),
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  colors.background.withValues(alpha: 0.15),
                  colors.background,
                ],
                stops: const [0.0, 0.40, 1.0],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, 30 * (1 - t)),
                child: child,
              ),
            ),
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: size.height * 0.66),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        headline,
                        textAlign: TextAlign.center,
                        style: typography.headlineLarge.copyWith(
                          fontWeight: FontWeight.w900,
                          height: 1.25,
                          color: colors.textPrimary,
                          fontSize: 28,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: typography.bodyMedium.copyWith(
                          color: colors.textSecondary,
                          height: 1.5,
                          fontSize: 15,
                        ),
                      ),
                      if (perks.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        for (final perk in perks) OnboardingPerk(text: perk),
                      ],
                      if (notice != null) ...[
                        const SizedBox(height: 16),
                        notice!,
                      ],
                      const SizedBox(height: 28),
                      primaryAction,
                      if (secondaryAction != null) ...[
                        const SizedBox(height: 8),
                        secondaryAction!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
