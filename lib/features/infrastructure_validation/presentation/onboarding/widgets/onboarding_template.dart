import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../onboarding_step.dart';
import 'onboarding_palette.dart';
import 'onboarding_progress.dart';

/// Shared layout for every onboarding screen, matching the approved designs:
/// a solid background, a progress bar with an optional skip pill at the top,
/// an illustration canvas (390 x 496 design units, scaled to fit), then the
/// headline, description, optional notice and the primary action at the
/// bottom. Text and the illustration scale with the screen width.
class OnboardingTemplate extends StatelessWidget {
  /// Design size of the illustration canvas. Overlays are positioned in these
  /// units.
  static const canvasWidth = 390.0;
  static const canvasHeight = 496.0;

  final OnboardingPalette palette;
  final OnboardingStep step;
  final String svgAsset;
  final List<Widget> overlays;
  final String headline;
  final String description;
  final Widget? notice;
  final Widget primaryAction;
  final Widget? skipAction;

  const OnboardingTemplate({
    super.key,
    required this.palette,
    required this.step,
    required this.svgAsset,
    this.overlays = const [],
    required this.headline,
    required this.description,
    this.notice,
    required this.primaryAction,
    this.skipAction,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: palette.background,
      child: DefaultTextStyle(
        style: TextStyle(fontFamily: 'Manrope', color: palette.text),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = (constraints.maxWidth / canvasWidth).clamp(
                0.85,
                1.12,
              );
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 26, 24, 0),
                    child: SizedBox(
                      height: 36,
                      child: Row(
                        children: [
                          Expanded(
                            // Shrinks on narrow screens when a wide skip pill
                            // (such as "Explore app") sits beside it.
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: OnboardingProgress(
                                current: step.index,
                                total: OnboardingStep.values.length,
                                palette: palette,
                              ),
                            ),
                          ),
                          if (skipAction != null) ...[
                            const SizedBox(width: 12),
                            skipAction!,
                          ],
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: canvasWidth,
                          height: canvasHeight,
                          child: Stack(
                            children: [
                              SvgPicture.asset(
                                svgAsset,
                                width: canvasWidth,
                                height: canvasHeight,
                              ),
                              ...overlays,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    // Caps the text and button block on very short phones;
                    // it scrolls there, so the artwork shrinks instead.
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.55,
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            headline,
                            style: TextStyle(
                              fontFamily: 'Bricolage Grotesque',
                              color: palette.text,
                              fontSize: 36 * scale,
                              height: 1.05,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            description,
                            style: TextStyle(
                              color: palette.body,
                              fontSize: 16 * scale,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (notice != null) ...[
                            const SizedBox(height: 16),
                            notice!,
                          ],
                          const SizedBox(height: 24),
                          primaryAction,
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
