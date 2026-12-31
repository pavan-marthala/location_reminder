import 'package:geolocator/geolocator.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/services/background_protection_service.dart';
import 'package:reminders/core/services/location_service.dart';
import 'package:reminders/core/services/notification_service.dart';
import 'package:reminders/core/services/settings_service.dart';

/// Live permission status read from the OS at one moment. Routing decisions
/// are made from a snapshot, never from cached widget state.
class OnboardingSnapshot {
  final LocationPermission location;
  final bool notificationsEnabled;
  final bool fullScreenAllowed;
  final bool batteryExempt;
  final bool onboardingCompleted;

  const OnboardingSnapshot({
    required this.location,
    required this.notificationsEnabled,
    required this.fullScreenAllowed,
    required this.batteryExempt,
    required this.onboardingCompleted,
  });

  /// Gate for the final step: background location and battery exemption.
  /// Notifications and full-screen access are not required to finish.
  bool get canFinish =>
      location == LocationPermission.always && batteryExempt;
}

/// Reads the current permission state. Failures fall back to "not granted",
/// the same defaults the onboarding used before.
Future<OnboardingSnapshot> readOnboardingSnapshot({
  required bool isAndroid,
}) async {
  var location = LocationPermission.denied;
  try {
    location = await getIt<LocationService>().checkPermission();
  } catch (_) {}

  var notifications = false;
  try {
    notifications = await getIt<NotificationService>().areNotificationsEnabled();
  } catch (_) {}

  var fullScreen = true;
  var batteryExempt = true;
  if (isAndroid) {
    final bg = getIt<BackgroundProtectionService>();
    fullScreen = await bg
        .canUseFullScreenIntent()
        .catchError((Object _) => false);
    try {
      batteryExempt = await bg.isIgnoringBatteryOptimizations();
    } catch (_) {
      batteryExempt = false;
    }
  }

  return OnboardingSnapshot(
    location: location,
    notificationsEnabled: notifications,
    fullScreenAllowed: fullScreen,
    batteryExempt: batteryExempt,
    onboardingCompleted: getIt<SettingsService>().isOnboardingCompleted(),
  );
}
