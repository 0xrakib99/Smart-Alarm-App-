import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_alarm/data/models/alarm_model.dart';
import 'package:smart_alarm/data/models/app_settings.dart';
import 'package:smart_alarm/data/providers/settings_local_provider.dart';
import 'package:smart_alarm/data/repositories/alarm_repository.dart';
import 'package:smart_alarm/core/services/local_storage_service.dart';
import 'package:smart_alarm/data/repositories/settings_repository.dart';
import 'package:smart_alarm/features/home/controllers/home_controller.dart';
import 'package:smart_alarm/features/home/presentation/widgets/dashboard_scene.dart';

class _FakeStorage implements LocalStorageService {
  final Map<String, dynamic> values = <String, dynamic>{};

  @override
  T? read<T>(String key) => values[key] as T?;

  @override
  Map<String, dynamic>? readMap(String key) {
    final value = values[key];
    return value is Map<String, dynamic> ? value : null;
  }

  @override
  Future<void> write(String key, dynamic value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

class _FakeAlarmRepository implements AlarmRepository {
  @override
  List<AlarmModel> getAlarms() => const <AlarmModel>[];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('DashboardScene', () {
    test('has exactly 15 scenes including Moon & Stars', () {
      expect(DashboardScene.values, hasLength(15));
      expect(DashboardScene.values.first, DashboardScene.moonStars);
      final ids = DashboardScene.values.map((scene) => scene.id).toSet();
      expect(ids, hasLength(15));
    });

    test('fromId resolves known ids and falls back for unknown', () {
      expect(DashboardScene.fromId('aurora'), DashboardScene.aurora);
      expect(DashboardScene.fromId('rainbow'), DashboardScene.rainbow);
      expect(DashboardScene.fromId('nope'), DashboardScene.moonStars);
      expect(DashboardScene.fromId(null), DashboardScene.moonStars);
    });

    test('settings round-trip keeps the scene id', () {
      const settings = AppSettings(dashboardSceneId: 'oceanWaves');
      final restored = AppSettings.fromMap(settings.toMap());
      expect(restored.dashboardSceneId, 'oceanWaves');
      expect(AppSettings.fromMap(const {}).dashboardSceneId, 'moonStars');
    });
  });

  group('scene selection persistence', () {
    test('selectScene persists and a fresh controller reloads it', () async {
      final storage = _FakeStorage();
      final settingsRepository = SettingsRepository(
        SettingsLocalProvider(storage),
      );
      final controller = HomeController(
        _FakeAlarmRepository(),
        settingsRepository: settingsRepository,
      );
      controller.onInit();
      expect(controller.scene, DashboardScene.moonStars);

      final saved = await controller.selectScene(DashboardScene.aurora);
      expect(saved, isTrue);
      expect(controller.scene, DashboardScene.aurora);
      expect(settingsRepository.load().dashboardSceneId, 'aurora');
      controller.onClose();

      final restarted = HomeController(
        _FakeAlarmRepository(),
        settingsRepository: settingsRepository,
      );
      restarted.onInit();
      expect(restarted.scene, DashboardScene.aurora);
      restarted.onClose();
    });
  });

  test('reloadScene picks up a scene changed from Settings', () async {
    final storage = _FakeStorage();
    final settingsRepository = SettingsRepository(
      SettingsLocalProvider(storage),
    );
    final controller = HomeController(
      _FakeAlarmRepository(),
      settingsRepository: settingsRepository,
    );
    controller.onInit();
    expect(controller.scene, DashboardScene.moonStars);

    // Settings persists the new scene, then notifies the dashboard.
    await settingsRepository.save(
      settingsRepository.load().copyWith(dashboardSceneId: 'sunset'),
    );
    controller.reloadScene();
    expect(controller.scene, DashboardScene.sunset);
    controller.onClose();
  });

  testWidgets('picker shows previews and reports selection', (tester) async {
    DashboardScene? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardScenePicker(
            selected: DashboardScene.moonStars,
            onSelected: (scene) => picked = scene,
          ),
        ),
      ),
    );
    expect(find.text('Moon & Stars'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.tap(find.text('Sunrise'));
    expect(picked, DashboardScene.sunrise);
  });

  testWidgets('every scene paints without error', (tester) async {
    for (final scene in DashboardScene.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: AnimatedDashboardScene(scene: scene)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: scene.label);
    }
  });
}
