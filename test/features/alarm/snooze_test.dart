import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:smart_alarm/core/services/alarm_native_service.dart';
import 'package:smart_alarm/core/services/alarm_state_service.dart';
import 'package:smart_alarm/data/models/alarm_history_record.dart';
import 'package:smart_alarm/data/models/alarm_model.dart';
import 'package:smart_alarm/data/repositories/alarm_history_repository.dart';
import 'package:smart_alarm/data/repositories/alarm_repository.dart';

class _FakeAlarmRepository implements AlarmRepository {
  final List<AlarmModel> alarms = <AlarmModel>[];
  @override
  List<AlarmModel> getAlarms() => List<AlarmModel>.from(alarms);
  @override
  Future<bool> saveAlarm(AlarmModel alarm) async {
    alarms.add(alarm);
    return true;
  }

  @override
  Future<bool> deleteAlarm(String id) async => true;
  @override
  Future<bool> setEnabled(String id, bool enabled) async => true;
}

class _FakeHistoryRepository implements AlarmHistoryRepository {
  final List<AlarmHistoryRecord> records = <AlarmHistoryRecord>[];
  @override
  Future<bool> addRecord(AlarmHistoryRecord record) async {
    records.add(record);
    return true;
  }

  @override
  Future<bool> clearHistory() async => true;
  @override
  Future<bool> deleteRecord(String id) async => true;
  @override
  List<AlarmHistoryRecord> filter({
    DateTime? from,
    DateTime? to,
    AlarmHistoryStatus? status,
    bool newestFirst = true,
  }) => getAll();
  @override
  List<AlarmHistoryRecord> getAll({bool newestFirst = true}) =>
      List<AlarmHistoryRecord>.from(records);
  @override
  AlarmHistoryRecord? getById(String id) =>
      records.firstWhereOrNull((r) => r.id == id);
}

class _MockNative extends AlarmNativeService {
  int snoozeCalls = 0;
  int? lastMinutes;
  @override
  Future<bool> snooze(String id, int snoozeMinutes) async {
    snoozeCalls++;
    lastMinutes = snoozeMinutes;
    return true;
  }

  @override
  Future<Map<String, dynamic>?> getActiveAlarm() async => null;
}

AlarmModel _alarm({required bool snoozeEnabled}) => AlarmModel(
  id: 'a1',
  hour: 7,
  minute: 0,
  label: 'Wake',
  repeatDays: const <int>[],
  soundId: 'default',
  vibrationEnabled: true,
  snoozeEnabled: snoozeEnabled,
  snoozeMinutes: 10,
  enabled: true,
  createdAt: DateTime(2026, 12, 20),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => Get.testMode = true);
  tearDown(() => Get.reset());

  test('snooze schedules native, logs history, decrements remaining', () async {
    final native = _MockNative();
    final history = _FakeHistoryRepository();
    final service = AlarmStateService(
      nativeService: native,
      alarmRepository: _FakeAlarmRepository(),
      historyRepository: history,
    );
    service.handleTrigger(_alarm(snoozeEnabled: true).toMap());
    expect(service.canSnooze, isTrue);
    final ok = await service.snoozeAlarm();
    expect(ok, isTrue);
    expect(native.snoozeCalls, 1);
    expect(native.lastMinutes, 10);
    expect(service.remainingSnoozes.value, 2);
    expect(service.currentState.value, AlarmState.snoozed);
    expect(history.records.single.status, AlarmHistoryStatus.snoozed);
    // Re-trigger after snooze must not reset remaining count.
    service.handleTrigger(_alarm(snoozeEnabled: true).toMap());
    expect(service.remainingSnoozes.value, 2);
  });

  test('snooze disabled alarm cannot snooze', () async {
    final native = _MockNative();
    final service = AlarmStateService(
      nativeService: native,
      alarmRepository: _FakeAlarmRepository(),
    );
    service.handleTrigger(_alarm(snoozeEnabled: false).toMap());
    expect(service.canSnooze, isFalse);
    expect(await service.snoozeAlarm(), isFalse);
    expect(native.snoozeCalls, 0);
  });
}
