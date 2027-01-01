import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/services/background_protection_service.dart';
import 'package:reminders/core/services/settings_service.dart';
import 'location_service.dart';
import 'notification_service.dart';

abstract class PermissionValidationService {
  Future<bool> isAppReady();
  Future<bool> isLocationAlwaysGranted();
  Future<bool> isNotificationGranted();

  /// Exact-alarm access for the resurrection watchdog. Reported for
  /// diagnostics/onboarding guidance; unlike the other gates it does not
  /// block readiness, because the watchdog degrades to allow-while-idle
  /// cadence when exact alarms are denied (task 7.4).
  Future<bool> isExactAlarmGranted();
}

@LazySingleton(as: PermissionValidationService)
class PermissionValidationServiceImpl implements PermissionValidationService {
  final LocationService _locationService;
  final NotificationService _notificationService;

  PermissionValidationServiceImpl(
    this._locationService,
    this._notificationService,
  );

  /// The app opens once onboarding is finished. Skipped permissions are not a
  /// blocker: the user can grant them later from inside the app.
  @override
  Future<bool> isAppReady() async {
    return getIt<SettingsService>().isOnboardingCompleted();
  }

  /// "While using the app" is not enough: geofences and the foreground
  /// location service need "Allow all the time" to work while the screen is
  /// locked (and to restart on Android 14+).
  @override
  Future<bool> isLocationAlwaysGranted() async {
    final status = await _locationService.checkPermission();
    return status == LocationPermission.always;
  }

  @override
  Future<bool> isNotificationGranted() async {
    return _notificationService.areNotificationsEnabled();
  }

  @override
  Future<bool> isExactAlarmGranted() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      return await getIt<BackgroundProtectionService>()
          .canScheduleExactAlarms();
    } catch (e) {
      debugPrint('[PERMISSIONS] Exact alarm check failed: $e');
      return false;
    }
  }
}
