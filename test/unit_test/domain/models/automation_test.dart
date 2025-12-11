/// Automation 模型測試
///
/// 驗證 Automation 與 Trigger 的驗證邏輯、nextRunAt 計算。
///
/// ## 測試涵蓋範圍
/// - TimeTrigger 時間格式 (HH:MM) 與 weekday (1-7) 驗證
/// - CronTrigger 與 SensorThresholdTrigger 驗證
/// - Automation 必填欄位 (id/name) 與 triggers/actions 非空
/// - copyWith immutability 與欄位覆蓋
/// - Condition 模型 (key/expected)
/// - nextRunAt 計算: 當日/跨日、weekday 篩選、CronTrigger 回傳 null
/// - 午夜時間觸發 (00:00)
/// - 接近午夜觸發 (23:59)
/// - 週末專屬觸發 (weekdays = [6, 7])
/// - 單一工作日觸發
/// - 跨月邊界觸發
/// - 當前時間恰好等於觸發時間
/// - SensorThresholdTrigger 無法預測執行時間回傳 null
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';

void main() {
  group('Automation validation', () {
    test('TimeTrigger 時間格式錯誤應丟 AssertionError', () {
      expect(
        () => Trigger.time(timeOfDay: '7:30'),
        throwsA(isA<AssertionError>()),
      );
    });

    test('TimeTrigger weekday 越界應拋出 AssertionError', () {
      // 現在有 @Assert 驗證 weekdays 範圍 1-7
      expect(
        () => Trigger.time(timeOfDay: '07:30', weekdays: const [0]),
        throwsA(isA<AssertionError>()),
      );

      expect(
        () => Trigger.time(timeOfDay: '07:30', weekdays: const [8]),
        throwsA(isA<AssertionError>()),
      );
    });

    test('CronTrigger 空字串應丟 AssertionError', () {
      expect(
        () => Trigger.cron(expression: ''),
        throwsA(isA<AssertionError>()),
      );
    });

    test('SensorThresholdTrigger 空 sensorKey 應丟 AssertionError', () {
      expect(
        () => Trigger.sensorThreshold(sensorKey: '', operator: '>', value: 10),
        throwsA(isA<AssertionError>()),
      );
    });

    test('Automation 必填欄位應由 Freezed @Assert 驗證', () {
      expect(
        () => Automation(
          id: '',
          name: 'Invalid',
          triggers: [Trigger.time(timeOfDay: '08:00')],
          actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
        ),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => Automation(
          id: 'a1',
          name: '',
          triggers: [Trigger.time(timeOfDay: '08:00')],
          actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
        ),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => Automation(
          id: 'a1',
          name: 'No triggers',
          triggers: const [],
          actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
        ),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => Automation(
          id: 'a1',
          name: 'No actions',
          triggers: [Trigger.time(timeOfDay: '08:00')],
          actions: const [],
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('copyWith 應回傳新實例並覆寫欄位', () {
      final automation = _automationAt('09:00');

      final copied = automation.copyWith(
        name: 'Updated',
        enabled: false,
        triggers: [Trigger.cron(expression: '* * * * *')],
        actions: [
          SceneAction(
            deviceId: 'd1',
            command: CommandType.toggle,
            payload: {'k': 1},
          ),
        ],
        conditions: const [Condition(key: 'mode', expected: 'auto')],
        timezone: 'Asia/Taipei',
      );

      expect(identical(automation, copied), isFalse);
      expect(copied.name, 'Updated');
      expect(copied.enabled, isFalse);
      expect(copied.triggers.first, isA<CronTrigger>());
      expect(copied.actions.first.payload['k'], 1);
      expect(copied.conditions.first.key, 'mode');
      expect(copied.timezone, 'Asia/Taipei');
      expect(automation.name, 'Morning');
      expect(automation.enabled, isTrue);
    });

    test('copyWith 未提供值時應保留原欄位', () {
      final automation = _automationAt('09:00');

      final copied = automation.copyWith();

      expect(copied.id, automation.id);
      expect(copied.name, automation.name);
      expect(copied.triggers, automation.triggers);
      expect(copied.actions, automation.actions);
      expect(copied.conditions, automation.conditions);
      expect(copied.enabled, automation.enabled);
      expect(copied.timezone, automation.timezone);
    });

    test('Condition 應保存 key/expected，非 const 建構也覆蓋', () {
      final condition = Condition(key: 'mode', expected: 'eco');

      expect(condition.key, 'mode');
      expect(condition.expected, 'eco');
    });
  });

  group('nextRunAt', () {
    final now = DateTime(2024, 1, 1, 8, 0); // 週一 08:00

    test('未指定 weekday 且時間在未來，回傳當日時間', () {
      final automation = _automationAt('09:00');

      final next = automation.nextRunAt(now);

      expect(next, DateTime(now.year, now.month, now.day, 9, 0));
    });

    test('未指定 weekday 且時間已過，回傳 null', () {
      final automation = _automationAt('07:00');

      final next = automation.nextRunAt(now);

      expect(next, isNull);
    });

    test('指定 weekday 且當日符合且未來，回傳當日', () {
      final automation = _automationAt('09:00', weekdays: const [1, 3]);

      final next = automation.nextRunAt(now);

      expect(next, DateTime(now.year, now.month, now.day, 9, 0));
    });

    test('指定 weekday 且當日已過，回傳下一個符合日', () {
      final automation = _automationAt('07:00', weekdays: const [1, 3]);

      final next = automation.nextRunAt(now);

      // 下一個符合日為週三（+2 天）
      expect(next, DateTime(2024, 1, 3, 7, 0));
    });

    test('含 CronTrigger 時 nextRunAt 由資料層處理，回傳 null', () {
      final automation = Automation(
        id: 'a1',
        name: 'Cron',
        triggers: [Trigger.cron(expression: '* * * * *')],
        actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
      );

      expect(automation.nextRunAt(now), isNull);
    });

    // ============================================
    // 補充測試：時間計算邊界情況
    // ============================================

    test('午夜時間觸發（00:00）', () {
      final midnightNow = DateTime(2024, 1, 1, 23, 30); // 週一 23:30
      final automation = _automationAt('00:00');

      final next = automation.nextRunAt(midnightNow);

      // 應回傳明天午夜（已過當日午夜）
      expect(next, isNull, reason: '當日午夜已過，且無 weekday 限制應回傳 null');
    });

    test('接近午夜觸發（23:59）', () {
      final lateNow = DateTime(2024, 1, 1, 23, 50); // 週一 23:50
      final automation = _automationAt('23:59');

      final next = automation.nextRunAt(lateNow);

      // 應回傳當日 23:59
      expect(next, DateTime(2024, 1, 1, 23, 59));
    });

    test('週末專屬觸發（weekdays = [6, 7]）', () {
      final mondayNow = DateTime(2024, 1, 1, 8, 0); // 週一 08:00
      final automation = _automationAt('10:00', weekdays: const [6, 7]);

      final next = automation.nextRunAt(mondayNow);

      // 下一個週六是 1/6
      expect(next, DateTime(2024, 1, 6, 10, 0), reason: '應跳到週六');
    });

    test('單一工作日觸發（weekdays = [2] 僅週二）', () {
      final mondayNow = DateTime(2024, 1, 1, 8, 0); // 週一 08:00
      final automation = _automationAt('09:00', weekdays: const [2]);

      final next = automation.nextRunAt(mondayNow);

      // 下一個週二是 1/2
      expect(next, DateTime(2024, 1, 2, 9, 0), reason: '應跳到明天週二');
    });

    test('跨月邊界觸發', () {
      final jan31 = DateTime(2024, 1, 31, 20, 0); // 1月31日 20:00
      final automation = _automationAt('21:00');

      final next = automation.nextRunAt(jan31);

      // 當日 21:00 尚未到達
      expect(next, DateTime(2024, 1, 31, 21, 0));

      // 測試已過時間跨月
      final jan31Late = DateTime(2024, 1, 31, 22, 0);
      final nextMonth = automation.nextRunAt(jan31Late);

      expect(nextMonth, isNull, reason: '時間已過且無 weekday 限制');
    });

    test('當前時間恰好等於觸發時間（應回傳 null）', () {
      final exactTime = DateTime(2024, 1, 1, 9, 0); // 週一 09:00
      final automation = _automationAt('09:00');

      final next = automation.nextRunAt(exactTime);

      // 時間相等不算 "after"，應回傳 null
      expect(next, isNull, reason: '觸發時間已到達且無 weekday 限制');
    });

    test('指定 weekdays 時當日符合但時間恰好相等', () {
      final exactTime = DateTime(2024, 1, 1, 9, 0); // 週一 09:00
      final automation = _automationAt('09:00', weekdays: const [1, 3, 5]);

      final next = automation.nextRunAt(exactTime);

      // 時間相等不算 "after"，應跳到週三
      expect(next, DateTime(2024, 1, 3, 9, 0), reason: '當日時間已過，跳到下一個符合日');
    });

    test('SensorThresholdTrigger 無法預測執行時間應回傳 null', () {
      final automation = Automation(
        id: 'a_sensor',
        name: 'sensor',
        triggers: [
          Trigger.sensorThreshold(
            sensorKey: 'temperature',
            operator: '>',
            value: 30,
          ),
        ],
        actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
      );

      expect(automation.nextRunAt(now), isNull);
    });
  });
}

Automation _automationAt(String timeOfDay, {List<int> weekdays = const []}) {
  return Automation(
    id: 'a1',
    name: 'Morning',
    triggers: [Trigger.time(timeOfDay: timeOfDay, weekdays: weekdays)],
    actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
  );
}
