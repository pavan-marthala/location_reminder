import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:reminders/features/infrastructure_validation/presentation/onboarding/onboarding_snapshot.dart';
import 'package:reminders/features/infrastructure_validation/presentation/onboarding/onboarding_step.dart';

OnboardingSnapshot snap({
  LocationPermission location = LocationPermission.denied,
  bool notifications = false,
  bool fullScreen = false,
  bool battery = false,
  bool completed = false,
}) {
  return OnboardingSnapshot(
    location: location,
    notificationsEnabled: notifications,
    fullScreenAllowed: fullScreen,
    batteryExempt: battery,
    onboardingCompleted: completed,
  );
}

void main() {
  group('startStep', () {
    test('fresh install starts at welcome', () {
      expect(startStep(snap()), OnboardingStep.welcome);
    });

    test('location while in use starts at allow-all-the-time', () {
      expect(
        startStep(snap(location: LocationPermission.whileInUse)),
        OnboardingStep.locationAlways,
      );
    });

    test('location always and notifications missing starts at notifications', () {
      expect(
        startStep(snap(location: LocationPermission.always)),
        OnboardingStep.notifications,
      );
    });

    test('everything granted except battery starts at background activity', () {
      expect(
        startStep(snap(
          location: LocationPermission.always,
          notifications: true,
          fullScreen: true,
          completed: true,
        )),
        OnboardingStep.backgroundActivity,
      );
    });

    test('everything granted finishes', () {
      expect(
        startStep(snap(
          location: LocationPermission.always,
          notifications: true,
          fullScreen: true,
          battery: true,
          completed: true,
        )),
        OnboardingStep.finish,
      );
    });

    test('denied after onboarding was completed does not restart at welcome', () {
      expect(
        startStep(snap(completed: true)),
        OnboardingStep.locationWhileInUse,
      );
    });
  });

  group('shouldAdvanceFrom', () {
    test('welcome and finish never advance by themselves', () {
      final all = snap(
        location: LocationPermission.always,
        notifications: true,
        fullScreen: true,
        battery: true,
      );
      expect(shouldAdvanceFrom(OnboardingStep.welcome, all), isFalse);
      expect(shouldAdvanceFrom(OnboardingStep.finish, all), isFalse);
    });

    test('location step advances once location is while in use', () {
      expect(
        shouldAdvanceFrom(
          OnboardingStep.locationWhileInUse,
          snap(location: LocationPermission.whileInUse),
        ),
        isTrue,
      );
    });

    test('notification step does not advance while notifications are missing', () {
      expect(
        shouldAdvanceFrom(
          OnboardingStep.notifications,
          snap(location: LocationPermission.always),
        ),
        isFalse,
      );
    });

    test('skipped notification step stays put for routing', () {
      // The user skipped notifications and is on background activity; the
      // skipped step must not be pulled back into view.
      final s = snap(location: LocationPermission.always);
      expect(firstUnmetFrom(OnboardingStep.backgroundActivity, s), OnboardingStep.backgroundActivity);
    });
  });

  group('firstUnmetFrom', () {
    test('returns the next unmet step after a satisfied one', () {
      final s = snap(
        location: LocationPermission.always,
        notifications: true,
      );
      expect(
        firstUnmetFrom(OnboardingStep.notifications, s),
        OnboardingStep.fullScreen,
      );
    });

    test('returns finish when nothing is unmet', () {
      final s = snap(
        location: LocationPermission.always,
        notifications: true,
        fullScreen: true,
        battery: true,
      );
      expect(firstUnmetFrom(OnboardingStep.locationWhileInUse, s), OnboardingStep.finish);
    });
  });
}
