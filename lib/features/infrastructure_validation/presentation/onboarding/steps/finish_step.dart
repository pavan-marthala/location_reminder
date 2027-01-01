import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../onboarding_step.dart';
import '../widgets/dashed_border_painter.dart';
import '../widgets/onboarding_action_button.dart';
import '../widgets/onboarding_chip.dart';
import '../widgets/onboarding_palette.dart';
import '../widgets/onboarding_skip_button.dart';
import '../widgets/onboarding_template.dart';

/// Final step. Shows the status of each permission and opens the app. Missing
/// permissions are shown as dashed chips; they never block the user, who can
/// grant them later from inside the app.
class FinishStep extends StatelessWidget {
  final LocationPermission location;
  final bool batteryExempt;
  final bool notificationsEnabled;
  final bool fullScreenAllowed;
  final VoidCallback onStart;

  const FinishStep({
    super.key,
    required this.location,
    required this.batteryExempt,
    required this.notificationsEnabled,
    required this.fullScreenAllowed,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalettes.done;
    final hasAnyLocation =
        location == LocationPermission.whileInUse ||
        location == LocationPermission.always;

    return OnboardingTemplate(
      palette: palette,
      step: OnboardingStep.finish,
      svgAsset: 'assets/onboarding/done.svg',
      overlays: [
        Positioned(
          left: 24,
          right: 24,
          top: 318,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              _PermissionChip(
                label: 'Location',
                granted: hasAnyLocation,
                palette: palette,
              ),
              _PermissionChip(
                label: 'All the time',
                granted: location == LocationPermission.always,
                palette: palette,
              ),
              _PermissionChip(
                label: 'Alerts',
                granted: notificationsEnabled,
                palette: palette,
              ),
              _PermissionChip(
                label: 'Full-screen',
                granted: fullScreenAllowed,
                palette: palette,
              ),
              _PermissionChip(
                label: 'Battery',
                granted: batteryExempt,
                palette: palette,
              ),
            ],
          ),
        ),
      ],
      headline: 'All aboard!',
      description:
          'Your phone is ready. Create your first reminder and we’ll wake you before your stop.',
      skipAction: OnboardingSkipButton(
        label: 'Explore app',
        palette: palette,
        onPressed: onStart,
      ),
      primaryAction: OnboardingActionButton(
        label: 'Get started',
        palette: palette,
        onPressed: onStart,
      ),
    );
  }
}

/// A permission status chip. Granted: filled with a tick. Missing: dashed
/// outline with a dashed circle and a short line, as on the design.
class _PermissionChip extends StatelessWidget {
  final String label;
  final bool granted;
  final OnboardingPalette palette;

  const _PermissionChip({
    required this.label,
    required this.granted,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingChip(
      label: label,
      outlined: !granted,
      background: palette.text.withValues(alpha: 0.14),
      foreground: granted ? palette.text : palette.text.withValues(alpha: 0.8),
      leading: granted ? _tick() : _missingMark(),
    );
  }

  Widget _tick() {
    return Container(
      width: 22,
      height: 22,
      decoration: const BoxDecoration(
        color: Color(0xFFBCD8C8),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check_rounded,
        size: 13,
        color: Color(0xFF14172E),
      ),
    );
  }

  Widget _missingMark() {
    // The fixed box gives the painter the full 22 x 22 circle. Without it,
    // CustomPaint sizes itself to the 8 x 2 line inside and the circle is
    // drawn as a thin strip.
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(
        painter: DashedBorderPainter(
          color: palette.text.withValues(alpha: 0.6),
          strokeWidth: 1.5,
          isCircle: true,
        ),
        child: Center(
          child: Container(
            width: 8,
            height: 2,
            color: palette.text.withValues(alpha: 0.8),
          ),
        ),
      ),
    );
  }
}
