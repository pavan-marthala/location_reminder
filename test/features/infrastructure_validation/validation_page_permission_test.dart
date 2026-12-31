import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/services/alarm_service.dart';
import 'package:reminders/core/services/app_routing_notifier.dart';
import 'package:reminders/core/services/background_protection_service.dart';
import 'package:reminders/core/services/background_service.dart';
import 'package:reminders/core/services/location_service.dart';
import 'package:reminders/core/services/monitoring_coordinator.dart';
import 'package:reminders/core/services/notification_service.dart';
import 'package:reminders/core/services/permission_validation_service.dart';
import 'package:reminders/core/services/settings_service.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/features/infrastructure_validation/presentation/bloc/validation_bloc.dart';
import 'package:reminders/features/infrastructure_validation/presentation/pages/validation_page.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_enums.dart';

class FakeLocationService implements LocationService {
  LocationPermission status = LocationPermission.denied;
  Completer<LocationPermission>? pendingRequest;

  @override
  Future<LocationPermission> checkPermission() async => status;

  @override
  Future<LocationPermission> requestPermission() {
    pendingRequest = Completer<LocationPermission>();
    return pendingRequest!.future;
  }

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<Position> getCurrentLocation() async => throw UnimplementedError();

  @override
  Stream<Position> getLocationStream() => const Stream.empty();

  @override
  Future<bool> openAppSettings() async => true;

  @override
  double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) =>
      Geolocator.distanceBetween(
        startLatitude,
        startLongitude,
        endLatitude,
        endLongitude,
      );
}

class FakeNotificationService implements NotificationService {
  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermissions() async => false;
  @override
  Future<void> showTestNotification({
    required String title,
    required String body,
  }) async {}
  @override
  Future<void> showFullScreenTestNotification() async {}
  @override
  Future<bool> areNotificationsEnabled() async => false;
  @override
  Future<void> cancelAlarm(int reminderId) async {}
  @override
  int? takePendingLaunchReminderId() => null;
}

class FakeAlarmService implements AlarmService {
  @override
  Future<void> init() async {}
  @override
  Future<void> playAlarm([String? tonePath, int? reminderId, String? title]) async {}
  @override
  Future<void> stopAlarm() async {}
  @override
  Future<int> pendingAlarmId() async => 0;
  @override
  bool get isPlaying => false;
}

class FakeBackgroundService implements BackgroundService {
  @override
  Future<void> init() async {}
  @override
  Future<void> startService() async {}
  @override
  Future<void> stopService() async {}
  @override
  Future<bool> isRunning() async => false;
  @override
  Future<void> refreshMonitoring({
    int? cycleId,
    String? source,
    String? reason,
  }) async {}
  @override
  Stream<Map<String, dynamic>?> get backgroundUpdates =>
      const Stream.empty();
}

class FakeSettingsService implements SettingsService {
  @override
  Future<void> saveSelectedAlarmTonePath(String path) async {}
  @override
  String getSelectedAlarmTonePath() => 'assets/audio/Daybreak.mp3';
  @override
  Future<void> saveMonitoringEnabled(bool enabled) async {}
  @override
  bool isMonitoringEnabled() => true;
  @override
  Future<void> setOnboardingCompleted(bool completed) async {}
  @override
  bool isOnboardingCompleted() => false;
  @override
  Future<void> saveVibrationEnabled(bool enabled) async {}
  @override
  bool isVibrationEnabled() => true;
  @override
  Future<void> saveVibrationPattern(VibrationPattern pattern) async {}
  @override
  VibrationPattern getVibrationPattern() => VibrationPattern.defaultPattern;
  @override
  Future<void> saveSortOption(SortOption option) async {}
  @override
  SortOption getSortOption() => SortOption.recentlyCreated;
}

class FakeMonitoringCoordinator implements MonitoringCoordinator {
  @override
  Future<void> evaluateMonitoringState({
    String source = 'unknown',
    String reason = 'unknown',
    bool forceGeofenceResync = false,
  }) async {}
  @override
  Future<void> setMonitoringEnabled(bool enabled) async {}
  @override
  bool isMonitoringEnabled() => true;
}

class FakePermissionValidationService implements PermissionValidationService {
  @override
  Future<bool> isAppReady() async => false;
  @override
  Future<bool> isLocationAlwaysGranted() async => false;
  @override
  Future<bool> isNotificationGranted() async => false;
  @override
  Future<bool> isExactAlarmGranted() async => false;
}

class FakeBackgroundProtectionService implements BackgroundProtectionService {
  @override
  Future<DeviceInfo> getDeviceInfo() async => const DeviceInfo(
        manufacturer: 'test',
        brand: 'test',
        model: 'test',
        sdkInt: 36,
        isOppoOrColorOS: false,
      );
  @override
  Future<bool> isIgnoringBatteryOptimizations() async => true;
  @override
  Future<bool> requestBatteryOptimizationExemption() async => true;
  @override
  Future<bool> openBatteryOptimizationSettings() async => true;
  @override
  Future<bool> openApplicationDetails() async => true;
  @override
  Future<bool> openOppoAutoLaunchSettings() async => true;
  @override
  Future<bool> openOppoAppBatterySettings() async => true;
  @override
  Future<bool> canScheduleExactAlarms() async => false;
  @override
  Future<bool> openExactAlarmSettings() async => true;
  @override
  Future<bool> clearAlarmLockScreen() async => true;
  @override
  Future<bool> openAppPermissionSettings({String? permission}) async => true;
  @override
  Future<bool> canUseFullScreenIntent() async => true;
  @override
  Future<bool> openFullScreenIntentSettings() async => true;
  @override
  Future<ProtectionStatus> getProtectionStatus() async => const ProtectionStatus(
        overallState: ProtectionOverallState.needsAttention,
        isBatteryOptimizationExempt: true,
        isLocationAlwaysGranted: false,
        isNotificationGranted: false,
        isOppoOrColorOS: false,
        oemReviewNeeded: false,
        isForegroundServiceRunning: false,
        isExactAlarmGranted: false,
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeLocationService locationService;

  setUp(() async {
    await getIt.reset();
    locationService = FakeLocationService();
    getIt
      ..registerLazySingleton<NotificationService>(
        () => FakeNotificationService(),
      )
      ..registerLazySingleton<AlarmService>(() => FakeAlarmService())
      ..registerLazySingleton<LocationService>(() => locationService)
      ..registerLazySingleton<BackgroundService>(
        () => FakeBackgroundService(),
      )
      ..registerLazySingleton<SettingsService>(() => FakeSettingsService())
      ..registerLazySingleton<MonitoringCoordinator>(
        () => FakeMonitoringCoordinator(),
      )
      ..registerLazySingleton<PermissionValidationService>(
        () => FakePermissionValidationService(),
      )
      ..registerLazySingleton<BackgroundProtectionService>(
        () => FakeBackgroundProtectionService(),
      )
      ..registerLazySingleton<AppRoutingNotifier>(
        () => AppRoutingNotifier(getIt<PermissionValidationService>()),
      )
      ..registerFactory<ValidationBloc>(
        () => ValidationBloc(
          getIt<NotificationService>(),
          getIt<AlarmService>(),
          getIt<LocationService>(),
          getIt<BackgroundService>(),
          getIt<AppRoutingNotifier>(),
          getIt<SettingsService>(),
          getIt<MonitoringCoordinator>(),
        ),
      );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets(
    'location denied error appears only after the permission result returns',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const ValidationPage(),
        ),
      );
      await tester.pumpAndSettle();

      // Welcome step -> location step.
      await tester.tap(find.text('Continue'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.text('Allow Location Permission'), findsOneWidget);
      expect(find.text('Location permission was denied.'), findsNothing);

      // Tap Allow Location: the request stays pending (system dialog up).
      await tester.tap(find.text('Allow Location'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Regression: previously the tap set _hasRequestedLocation immediately
      // and the denied error flashed before any result returned.
      expect(find.text('Location permission was denied.'), findsNothing);
      expect(find.text('Allow Location Permission'), findsOneWidget);

      // The user denies in the system dialog: guidance appears only now.
      locationService.pendingRequest!.complete(LocationPermission.denied);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.text('Location permission was denied.'), findsOneWidget);
    },
  );
}
