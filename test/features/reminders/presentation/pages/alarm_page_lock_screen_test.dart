import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:reminders/core/di/injection.dart';
import 'package:reminders/core/services/alarm_scheduler_service.dart';
import 'package:reminders/core/services/alarm_service.dart';
import 'package:reminders/core/services/background_protection_service.dart';
import 'package:reminders/core/services/monitoring_coordinator.dart';
import 'package:reminders/core/services/notification_service.dart';
import 'package:reminders/core/theme/app_theme.dart';
import 'package:reminders/features/reminders/domain/entities/reminder_entity.dart';
import 'package:reminders/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:reminders/features/reminders/presentation/pages/alarm_page.dart';

class FakeReminderRepository implements ReminderRepository {
  ReminderEntity? stored;
  final List<ReminderEntity> updates = [];

  @override
  Future<ReminderEntity?> getReminderById(int id) async => stored;

  @override
  Stream<ReminderEntity?> watchReminderById(int id) => const Stream.empty();

  @override
  Future<void> updateReminder(ReminderEntity reminder) async {
    updates.add(reminder);
    stored = reminder;
  }

  @override
  Future<List<ReminderEntity>> getAllReminders() async =>
      stored == null ? [] : [stored!];

  @override
  Stream<List<ReminderEntity>> watchAllReminders() => const Stream.empty();

  @override
  Future<int> createReminder(ReminderEntity reminder) async => reminder.id ?? 9;

  @override
  Future<void> deleteReminder(int id) async {}

  @override
  Future<void> toggleReminder(int id, bool isEnabled) async {}

  @override
  Future<int> claimTrigger(int id, DateTime now) async => 0;
}

class FakeAlarmService implements AlarmService {
  int playCalls = 0;
  int stopCalls = 0;

  @override
  Future<void> init() async {}

  @override
  Future<void> playAlarm([String? tonePath, int? reminderId, String? title]) async =>
      playCalls++;

  @override
  Future<int> pendingAlarmId() async => 0;

  @override
  Future<void> stopAlarm() async => stopCalls++;

  @override
  bool get isPlaying => playCalls > stopCalls;
}

class FakeBackgroundProtectionService implements BackgroundProtectionService {
  int clearLockScreenCalls = 0;

  @override
  Future<bool> clearAlarmLockScreen() async {
    clearLockScreenCalls++;
    return true;
  }

  @override
  Future<bool> openAppPermissionSettings({String? permission}) async => true;
  @override
  Future<bool> canUseFullScreenIntent() async => true;
  @override
  Future<bool> openFullScreenIntentSettings() async => true;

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
  Future<bool> canScheduleExactAlarms() async => true;
  @override
  Future<bool> openExactAlarmSettings() async => true;

  @override
  Future<ProtectionStatus> getProtectionStatus() async =>
      const ProtectionStatus(
        overallState: ProtectionOverallState.protected,
        isBatteryOptimizationExempt: true,
        isLocationAlwaysGranted: true,
        isNotificationGranted: true,
        isOppoOrColorOS: false,
        oemReviewNeeded: false,
        isForegroundServiceRunning: true,
      );
}

class FakeAlarmSchedulerService implements AlarmSchedulerService {
  final List<Duration> scheduled = [];

  @override
  Future<void> scheduleSnooze(
    int reminderId,
    Duration duration, {
    bool? forceExact,
  }) async =>
      scheduled.add(duration);

  @override
  Future<void> cancelSnooze(int reminderId) async {}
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

class FakeNotificationService implements NotificationService {
  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermissions() async => true;
  @override
  Future<void> showTestNotification({
    required String title,
    required String body,
  }) async {}
  @override
  Future<void> showFullScreenTestNotification() async {}
  @override
  Future<bool> areNotificationsEnabled() async => true;
  @override
  Future<void> cancelAlarm(int reminderId) async {}
  @override
  int? takePendingLaunchReminderId() => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeReminderRepository repository;
  late FakeAlarmService alarmService;
  late FakeBackgroundProtectionService protection;
  late FakeAlarmSchedulerService scheduler;

  ReminderEntity triggeredReminder() => ReminderEntity(
        id: 9,
        title: 'NearTest',
        latitude: 14.6997,
        longitude: 78.7442,
        radiusMeters: 200,
        alarmTone: 'assets/audio/Daybreak.mp3',
        isEnabled: true,
        isTriggered: true,
        status: 'triggered',
        createdAt: DateTime(2026),
      );

  setUp(() async {
    await getIt.reset();
    repository = FakeReminderRepository()..stored = triggeredReminder();
    alarmService = FakeAlarmService();
    protection = FakeBackgroundProtectionService();
    scheduler = FakeAlarmSchedulerService();
    getIt
      ..registerLazySingleton<ReminderRepository>(() => repository)
      ..registerLazySingleton<AlarmService>(() => alarmService)
      ..registerLazySingleton<BackgroundProtectionService>(() => protection)
      ..registerLazySingleton<AlarmSchedulerService>(() => scheduler)
      ..registerLazySingleton<MonitoringCoordinator>(
        () => FakeMonitoringCoordinator(),
      )
      ..registerLazySingleton<NotificationService>(
        () => FakeNotificationService(),
      );
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpAlarmPage(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Text('HOME'),
        ),
        GoRoute(
          path: '/alarm',
          builder: (context, state) => const AlarmPage(
            reminderId: 9,
            reminderTitle: 'NearTest',
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        routerConfig: router,
      ),
    );
    await tester.pump();
    // Production always pushes /alarm over home; mirror that so pop works.
    router.push('/alarm');
    // Bounded pumps only: AlarmPage runs a 1s clock timer, so
    // pumpAndSettle would never settle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('dismiss clears alarm lock-screen presentation',
      (tester) async {
    await pumpAlarmPage(tester);

    expect(find.text('ARRIVED & DISMISS'), findsOneWidget);
    expect(alarmService.playCalls, greaterThan(0));

    await tester.tap(find.text('ARRIVED & DISMISS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(protection.clearLockScreenCalls, greaterThanOrEqualTo(1));
    expect(alarmService.stopCalls, greaterThanOrEqualTo(1));
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('snooze 2 minutes clears alarm lock-screen presentation',
      (tester) async {
    await pumpAlarmPage(tester);

    await tester.tap(find.text('SNOOZE FOR LATER'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Snooze for 2 minutes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(scheduler.scheduled, contains(const Duration(minutes: 2)));
    expect(protection.clearLockScreenCalls, greaterThanOrEqualTo(1));
    expect(find.text('HOME'), findsOneWidget);
  });
}
