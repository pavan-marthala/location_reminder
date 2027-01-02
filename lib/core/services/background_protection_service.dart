import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:geolocator/geolocator.dart';
import 'package:reminders/core/services/location_service.dart';
import 'package:reminders/core/services/notification_service.dart';
import 'package:reminders/core/services/background_service.dart';

class DeviceInfo {
  final String manufacturer;
  final String brand;
  final String model;
  final int sdkInt;
  final bool isOppoOrColorOS;

  const DeviceInfo({
    required this.manufacturer,
    required this.brand,
    required this.model,
    required this.sdkInt,
    required this.isOppoOrColorOS,
  });

  factory DeviceInfo.fromMap(Map<String, dynamic> map) {
    return DeviceInfo(
      manufacturer: map['manufacturer'] as String? ?? '',
      brand: map['brand'] as String? ?? '',
      model: map['model'] as String? ?? '',
      sdkInt: map['sdkInt'] as int? ?? 0,
      isOppoOrColorOS: map['isOppoOrColorOS'] as bool? ?? false,
    );
  }
}

enum ProtectionOverallState {
  protected,
  partiallyProtected,
  needsAttention,
}

class ProtectionStatus {
  final ProtectionOverallState overallState;
  final bool isBatteryOptimizationExempt;
  final bool isLocationAlwaysGranted;
  final bool isNotificationGranted;
  final bool isOppoOrColorOS;
  final bool oemReviewNeeded;
  final bool isForegroundServiceRunning;

  /// Exact-alarm access lets the watchdog wake precisely; when denied the
  /// watchdog degrades to allow-while-idle cadence instead of failing.
  final bool isExactAlarmGranted;

  const ProtectionStatus({
    required this.overallState,
    required this.isBatteryOptimizationExempt,
    required this.isLocationAlwaysGranted,
    required this.isNotificationGranted,
    required this.isOppoOrColorOS,
    required this.oemReviewNeeded,
    required this.isForegroundServiceRunning,
    this.isExactAlarmGranted = true,
  });
}

abstract class BackgroundProtectionService {
  Future<DeviceInfo> getDeviceInfo();
  Future<bool> isIgnoringBatteryOptimizations();
  Future<bool> requestBatteryOptimizationExemption();
  Future<bool> openBatteryOptimizationSettings();
  Future<bool> openApplicationDetails();
  Future<bool> openOppoAutoLaunchSettings();
  Future<bool> openOppoAppBatterySettings();
  Future<bool> canScheduleExactAlarms();
  Future<bool> openExactAlarmSettings();

  /// Ends alarm-only lock-screen presentation (clears the native pending
  /// signal and the show-when-locked flags). Called when an alarm is
  /// dismissed, snoozed, or completed.
  Future<bool> clearAlarmLockScreen();

  /// Opens this app's permission settings screen directly. Used by
  /// onboarding for the "Allow all the time" step, where the generic
  /// application-details intent has no handler on some ColorOS builds.
  /// When [permission] is given (e.g. ACCESS_FINE_LOCATION), the native
  /// side deep-links straight to that permission's page.
  Future<bool> openAppPermissionSettings({String? permission});

  /// Whether full-screen-intent special access is granted (Android 14+).
  /// Without it, alarm notifications post as heads-ups only.
  Future<bool> canUseFullScreenIntent();

  /// Opens the full-screen-intent special-access settings page.
  Future<bool> openFullScreenIntentSettings();
  Future<ProtectionStatus> getProtectionStatus();
}

@LazySingleton(as: BackgroundProtectionService)
class BackgroundProtectionServiceImpl implements BackgroundProtectionService {
  static const MethodChannel _channel =
      MethodChannel('com.pk.reminders/background_protection');

  final LocationService _locationService;
  final NotificationService _notificationService;
  final BackgroundService _backgroundService;

  DeviceInfo? _cachedDeviceInfo;

  BackgroundProtectionServiceImpl(
    this._locationService,
    this._notificationService,
    this._backgroundService,
  );

  void _log(String tag, String message) {
    final formatted = '[$tag] $message';
    debugPrint(formatted);
  }

  @override
  Future<DeviceInfo> getDeviceInfo() async {
    if (_cachedDeviceInfo != null) return _cachedDeviceInfo!;
    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('getDeviceInfo');
      if (result != null) {
        _cachedDeviceInfo = DeviceInfo.fromMap(result);
        _log(
          'BACKGROUND_PROTECTION',
          'DEVICE_INFO: manufacturer=${_cachedDeviceInfo!.manufacturer}, brand=${_cachedDeviceInfo!.brand}, model=${_cachedDeviceInfo!.model}, sdkInt=${_cachedDeviceInfo!.sdkInt}, isOppo=${_cachedDeviceInfo!.isOppoOrColorOS}',
        );
        return _cachedDeviceInfo!;
      }
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'DEVICE_INFO_ERROR: $e');
    }
    _cachedDeviceInfo = const DeviceInfo(
      manufacturer: 'Unknown',
      brand: 'Unknown',
      model: 'Unknown',
      sdkInt: 0,
      isOppoOrColorOS: false,
    );
    return _cachedDeviceInfo!;
  }

  @override
  Future<bool> isIgnoringBatteryOptimizations() async {
    try {
      final isExempt =
          await _channel.invokeMethod<bool>('isIgnoringBatteryOptimizations');
      // Fail closed: a null result means the check did not complete, and
      // onboarding must ask for the exemption rather than assume it.
      final result = isExempt ?? false;
      _log('BACKGROUND_PROTECTION', 'BATTERY_OPTIMIZATION_STATUS: exempt=$result');
      return result;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'BATTERY_OPTIMIZATION_CHECK_ERROR: $e');
      // On Android a failed check must not be reported as "protected" — that is
      // exactly the state where the OEM is free to kill the monitor.
      return defaultTargetPlatform != TargetPlatform.android;
    }
  }

  @override
  Future<bool> requestBatteryOptimizationExemption() async {
    _log('BACKGROUND_PROTECTION', 'BATTERY_EXEMPTION_REQUEST initiated');
    try {
      final success = await _channel
          .invokeMethod<bool>('requestBatteryOptimizationExemption');
      final res = success ?? false;
      _log('BACKGROUND_PROTECTION', 'BATTERY_EXEMPTION_RESULT: success=$res');
      return res;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'BATTERY_EXEMPTION_REQUEST_ERROR: $e');
      return false;
    }
  }

  @override
  Future<bool> openBatteryOptimizationSettings() async {
    _log('BACKGROUND_PROTECTION', 'OPENING_BATTERY_SETTINGS');
    try {
      final res = await _channel.invokeMethod<bool>('openBatteryOptimizationSettings');
      return res ?? false;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'OPEN_BATTERY_SETTINGS_ERROR: $e');
      return openApplicationDetails();
    }
  }

  @override
  Future<bool> openApplicationDetails() async {
    _log('BACKGROUND_PROTECTION', 'OPENING_APP_DETAILS');
    try {
      final res = await _channel.invokeMethod<bool>('openApplicationDetails');
      return res ?? false;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'OPEN_APP_DETAILS_ERROR: $e');
      return false;
    }
  }

  @override
  Future<bool> openOppoAutoLaunchSettings() async {
    _log('BACKGROUND_PROTECTION', 'OEM_SETTINGS_OPENED: Oppo AutoLaunch');
    try {
      final res = await _channel.invokeMethod<bool>('openOppoAutoLaunchSettings');
      if (res != true) {
        _log('BACKGROUND_PROTECTION', 'OEM_SETTINGS_FALLBACK: App Details');
      }
      return res ?? false;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'OEM_SETTINGS_ERROR: $e. Falling back.');
      return openApplicationDetails();
    }
  }

  @override
  Future<bool> openOppoAppBatterySettings() async {
    _log('BACKGROUND_PROTECTION', 'OEM_SETTINGS_OPENED: Oppo App Battery Settings');
    try {
      final res = await _channel.invokeMethod<bool>('openOppoAppBatterySettings');
      return res ?? false;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'OEM_SETTINGS_BATTERY_ERROR: $e. Falling back.');
      return openApplicationDetails();
    }
  }

  @override
  Future<bool> canScheduleExactAlarms() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      final result = await _channel.invokeMethod<bool>('canScheduleExactAlarms');
      final granted = result ?? false;
      _log('BACKGROUND_PROTECTION', 'EXACT_ALARM_STATUS: granted=$granted');
      return granted;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'EXACT_ALARM_CHECK_ERROR: $e');
      return false;
    }
  }

  @override
  Future<bool> openExactAlarmSettings() async {
    _log('BACKGROUND_PROTECTION', 'OPENING_EXACT_ALARM_SETTINGS');
    try {
      final res = await _channel.invokeMethod<bool>('openExactAlarmSettings');
      return res ?? false;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'EXACT_ALARM_SETTINGS_ERROR: $e');
      return openApplicationDetails();
    }
  }

  @override
  Future<bool> clearAlarmLockScreen() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      final res = await _channel.invokeMethod<bool>('clearAlarmLockScreen');
      return res ?? false;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'CLEAR_ALARM_LOCK_SCREEN_ERROR: $e');
      return false;
    }
  }

  @override
  Future<bool> openAppPermissionSettings({String? permission}) async {
    _log(
      'BACKGROUND_PROTECTION',
      'OPENING_APP_PERMISSION_SETTINGS permission=$permission',
    );
    try {
      final res = await _channel.invokeMethod<bool>(
        'openAppPermissionSettings',
        permission == null ? null : {'permission': permission},
      );
      return res ?? false;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'APP_PERMISSION_SETTINGS_ERROR: $e');
      return openApplicationDetails();
    }
  }

  @override
  Future<bool> canUseFullScreenIntent() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      final res = await _channel.invokeMethod<bool>('canUseFullScreenIntent');
      final granted = res ?? true;
      _log('BACKGROUND_PROTECTION', 'FULL_SCREEN_INTENT_STATUS: granted=$granted');
      return granted;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'FULL_SCREEN_INTENT_CHECK_ERROR: $e');
      return false;
    }
  }

  @override
  Future<bool> openFullScreenIntentSettings() async {
    _log('BACKGROUND_PROTECTION', 'OPENING_FULL_SCREEN_INTENT_SETTINGS');
    try {
      final res = await _channel.invokeMethod<bool>(
        'openFullScreenIntentSettings',
      );
      return res ?? false;
    } catch (e) {
      _log('BACKGROUND_PROTECTION', 'FULL_SCREEN_INTENT_SETTINGS_ERROR: $e');
      return openAppPermissionSettings();
    }
  }

  @override
  Future<ProtectionStatus> getProtectionStatus() async {
    final deviceInfo = await getDeviceInfo();
    if (deviceInfo.isOppoOrColorOS) {
      _log('BACKGROUND_PROTECTION', 'OEM_DETECTED: Oppo/ColorOS');
    }

    final isBatteryExempt = await isIgnoringBatteryOptimizations();

    final locPerm = await _locationService.checkPermission();
    final isLocationAlwaysGranted = locPerm == LocationPermission.always;

    final isNotificationGranted =
        await _notificationService.areNotificationsEnabled();

    final isForegroundServiceRunning = await _backgroundService.isRunning();

    final isExactAlarmGranted = await canScheduleExactAlarms();

    final oemReviewNeeded = deviceInfo.isOppoOrColorOS;

    ProtectionOverallState overallState;
    if (!isLocationAlwaysGranted || !isNotificationGranted) {
      overallState = ProtectionOverallState.needsAttention;
    } else if (!isBatteryExempt || oemReviewNeeded) {
      overallState = ProtectionOverallState.partiallyProtected;
    } else {
      overallState = ProtectionOverallState.protected;
    }

    return ProtectionStatus(
      overallState: overallState,
      isBatteryOptimizationExempt: isBatteryExempt,
      isLocationAlwaysGranted: isLocationAlwaysGranted,
      isNotificationGranted: isNotificationGranted,
      isOppoOrColorOS: deviceInfo.isOppoOrColorOS,
      oemReviewNeeded: oemReviewNeeded,
      isForegroundServiceRunning: isForegroundServiceRunning,
      isExactAlarmGranted: isExactAlarmGranted,
    );
  }
}
