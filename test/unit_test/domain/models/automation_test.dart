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
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';

void main() {
  group('Automation validation', () {
    test('TimeTrigger 時間格式錯誤應丟 ValidationException', () {
      expect(
        () => TimeTrigger(timeOfDay: '7:30'),
        throwsA(isA<ValidationException>()),
      );
    });

    test('TimeTrigger weekday 越界應丟 ValidationException', () {
      expect(
        () => TimeTrigger(timeOfDay: '07:30', weekdays: const [0]),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => TimeTrigger(timeOfDay: '07:30', weekdays: const [8]),
        throwsA(isA<ValidationException>()),
      );
    });

    test('CronTrigger 空字串應丟 ValidationException', () {
      expect(() => CronTrigger(''), throwsA(isA<ValidationException>()));
    });

    test('SensorThresholdTrigger 空 sensorKey 應丟 ValidationException', () {
      expect(
        () => SensorThresholdTrigger(sensorKey: '', operator: '>', value: 10),
        throwsA(isA<ValidationException>()),
      );
    });

    test('Automation 必填欄位與 triggers/actions 驗證', () {
      expect(
        () => Automation(
          id: '',
          name: 'Invalid',
          triggers: [TimeTrigger(timeOfDay: '08:00')],
          actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
        ),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => Automation(
          id: 'a1',
          name: '',
          triggers: [TimeTrigger(timeOfDay: '08:00')],
          actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
        ),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => Automation(
          id: 'a1',
          name: 'No triggers',
          triggers: const [],
          actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
        ),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => Automation(
          id: 'a1',
          name: 'No actions',
          triggers: [TimeTrigger(timeOfDay: '08:00')],
          actions: const [],
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('copyWith 應回傳新實例並覆寫欄位', () {
      final automation = _automationAt('09:00');

      final copied = automation.copyWith(
        name: 'Updated',
        enabled: false,
        triggers: [CronTrigger('* * * * *')],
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
        triggers: [CronTrigger('* * * * *')],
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
    triggers: [TimeTrigger(timeOfDay: timeOfDay, weekdays: weekdays)],
    actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
  );
}
