import 'package:geolocator/geolocator.dart';

import 'onboarding_snapshot.dart';

/// Onboarding steps, in the order the user sees them. The index is the page
/// index in the flow.
enum OnboardingStep {
  welcome,
  locationWhileInUse,
  locationAlways,
  notifications,
  fullScreen,
  backgroundActivity,
  finish;

  /// Whether this step's permission is already satisfied.
  bool isMet(OnboardingSnapshot s) => switch (this) {
    OnboardingStep.welcome => true,
    OnboardingStep.locationWhileInUse =>
      s.location == LocationPermission.whileInUse ||
          s.location == LocationPermission.always,
    OnboardingStep.locationAlways =>
      s.location == LocationPermission.always,
    OnboardingStep.notifications => s.notificationsEnabled,
    OnboardingStep.fullScreen => s.fullScreenAllowed,
    OnboardingStep.backgroundActivity => s.batteryExempt,
    OnboardingStep.finish => s.canFinish,
  };
}

/// The first step at or after [from] whose permission is not yet met, or
/// [OnboardingStep.finish] when every permission step is met.
OnboardingStep firstUnmetFrom(OnboardingStep from, OnboardingSnapshot s) {
  for (final step in OnboardingStep.values.skip(from.index)) {
    if (step == OnboardingStep.finish) break;
    if (!step.isMet(s)) return step;
  }
  return OnboardingStep.finish;
}

/// Where onboarding opens. A fresh install (location denied, not finished)
/// starts at the welcome step; otherwise at the first unmet permission step.
OnboardingStep startStep(OnboardingSnapshot s) {
  final fresh =
      s.location == LocationPermission.denied && !s.onboardingCompleted;
  if (fresh) return OnboardingStep.welcome;
  return firstUnmetFrom(OnboardingStep.locationWhileInUse, s);
}

/// Whether [current] should move forward now. Only a met permission step
/// moves on, and welcome and finish never move on by themselves. A step the
/// user skipped stays unmet, so it is not pulled back into view.
bool shouldAdvanceFrom(OnboardingStep current, OnboardingSnapshot s) {
  if (current == OnboardingStep.welcome ||
      current == OnboardingStep.finish) {
    return false;
  }
  return current.isMet(s);
}
