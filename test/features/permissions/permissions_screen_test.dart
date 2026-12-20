import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:smart_alarm/app/theme/app_theme.dart';
import 'package:smart_alarm/core/services/permission_service.dart';
import 'package:smart_alarm/features/permissions/presentation/permissions_screen.dart';

class _TestPermissionService extends PermissionService {
  bool exactRequested = false;
  bool notificationRequested = false;
  bool fullScreenRequested = false;
  bool overlayRequested = false;

  @override
  Future<void> checkPermissions() async {
    hasCheckedPermissions.value = true;
  }

  @override
  Future<void> requestExactAlarmPermission() async {
    exactRequested = true;
  }

  @override
  Future<void> requestNotificationPermission() async {
    notificationRequested = true;
  }

  @override
  Future<void> requestFullScreenIntentPermission() async {
    fullScreenRequested = true;
  }

  @override
  Future<void> requestOverlayPermission() async {
    overlayRequested = true;
  }
}

void main() {
  late _TestPermissionService permService;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    permService = Get.put<_TestPermissionService>(_TestPermissionService());
    Get.put<PermissionService>(permService);
  });

  tearDown(() {
    Get.reset();
  });

  group('PermissionsScreen & PermissionService', () {
    testWidgets('shows Action Required buttons when permissions are missing', (
      tester,
    ) async {
      permService.exactAlarmGranted.value = false;
      permService.notificationGranted.value = false;
      permService.fullScreenIntentGranted.value = false;
      permService.overlayGranted.value = false;

      expect(permService.hasAllRequiredPermissions, isFalse);
      expect(permService.alarmLockReady, isFalse);

      tester.view.physicalSize = const Size(900, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        GetMaterialApp(theme: AppTheme.light, home: const PermissionsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Exact Alarm Scheduling'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Full-Screen Intent'), findsOneWidget);
      expect(find.text('Display Over Other Apps (Alarm Lock)'), findsOneWidget);

      await tester.tap(find.text('Enable in Settings').first);
      await tester.pump();
      expect(permService.exactRequested, isTrue);

      await tester.tap(find.text('Allow Notifications'));
      await tester.pump();
      expect(permService.notificationRequested, isTrue);

      await tester.tap(find.text('Enable in Settings').at(1));
      await tester.pump();
      expect(permService.fullScreenRequested, isTrue);

      await tester.tap(find.text('Enable in Settings').last);
      await tester.pump();
      expect(permService.overlayRequested, isTrue);
    });

    testWidgets('shows Granted statuses cleanly in Dark theme', (tester) async {
      permService.exactAlarmGranted.value = true;
      permService.notificationGranted.value = true;
      permService.fullScreenIntentGranted.value = true;
      permService.overlayGranted.value = true;

      expect(permService.hasAllRequiredPermissions, isTrue);
      expect(permService.alarmLockReady, isTrue);

      tester.view.physicalSize = const Size(900, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          home: const PermissionsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Granted'), findsNWidgets(4));
      expect(tester.takeException(), isNull);
    });
    test('alarm lock permissions are required, not optional', () {
      permService.exactAlarmGranted.value = true;
      permService.notificationGranted.value = true;
      permService.fullScreenIntentGranted.value = true;
      permService.overlayGranted.value = false;
      // This was the v3 hole: lock silently could not work.
      expect(permService.hasAllRequiredPermissions, isFalse);
      expect(permService.alarmLockReady, isFalse);

      permService.overlayGranted.value = true;
      permService.fullScreenIntentGranted.value = false;
      expect(permService.hasAllRequiredPermissions, isFalse);
      expect(permService.alarmLockReady, isFalse);

      permService.fullScreenIntentGranted.value = true;
      expect(permService.hasAllRequiredPermissions, isTrue);
      expect(permService.alarmLockReady, isTrue);
    });
  });
}
