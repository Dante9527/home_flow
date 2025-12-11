/// AutomationDto 與相關 DTO 序列化測試
///
/// 驗證 TriggerDto/ConditionDto/AutomationDto 的 JSON round-trip、相等性與儲存欄位一致性。
///
/// ## 測試涵蓋範圍
/// - TriggerDto 的 cron/time/event 欄位序列化與 hashCode/equals
/// - AutomationDto toJson/fromJson 應保持完整欄位與 list 順序
/// - ConditionDto 應正確序列化與還原
/// - AutomationDto equality 對 timezone、name 等欄位的差異敏感
library;

import 'package:home_flow/data/models/dto/automation_dto.dart';
import 'package:home_flow/data/models/dto/scene_dto.dart';
import 'package:test/test.dart';

void main() {
  group('TriggerDto', () {
    test('time 觸發器 toJson/fromJson roundtrip', () {
      final dto = TriggerDto(
        type: 'time',
        timeOfDay: '07:00',
        weekdays: const [1, 2, 3, 4, 5],
      );

      final json = dto.toJson();
      final restored = TriggerDto.fromJson(json);

      expect(restored, equals(dto));
      expect(restored.weekdays, [1, 2, 3, 4, 5]);
    });

    test('cron 觸發器 null 欄位 equality 覆蓋', () {
      const a = TriggerDto(type: 'cron', expression: '0 9 * * *');
      final b = TriggerDto.fromJson(a.toJson());
      const c = TriggerDto(type: 'cron', expression: '0 9 * * *');

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, equals(c));
    });
  });

  group('AutomationDto', () {
    test('toJson/fromJson roundtrip 應保持等價', () {
      final triggers = [
        TriggerDto(type: 'cron', expression: '0 9 * * 1-5'),
        TriggerDto(
          type: 'sensorThreshold',
          sensorKey: 'temperature',
          operator: '>',
          value: 30,
        ),
      ];
      final conditions = [ConditionDto(key: 'weather', expected: 'sunny')];
      final actions = [
        SceneActionDto(
          deviceId: 'device-1',
          command: 'toggle',
          payload: const {'level': 1},
          order: 0,
          delayMs: 0,
        ),
      ];

      final dto = AutomationDto(
        id: 'auto-1',
        name: '早晨自動化',
        enabled: true,
        timezone: 'Asia/Taipei',
        triggers: triggers,
        conditions: conditions,
        actions: actions,
      );

      final json = dto.toJson();
      final restored = AutomationDto.fromJson(json);

      expect(restored, equals(dto));
      expect(restored.triggers.first.type, 'cron');
      expect(restored.actions.single.deviceId, 'device-1');
    });

    test('TriggerDto equality 與不同列表順序比較', () {
      final weekdays = [1, 2, 3];
      final a = TriggerDto(
        type: 'time',
        timeOfDay: '07:00',
        weekdays: weekdays,
      );
      final b = TriggerDto(
        type: 'time',
        timeOfDay: '07:00',
        weekdays: [1, 2, 3],
      );
      final c = TriggerDto(
        type: 'time',
        timeOfDay: '07:00',
        weekdays: [3, 2, 1],
      );

      expect(a, equals(b));
      expect(a == c, isFalse, reason: '順序不同應視為不相等');
      expect(a.hashCode, equals(b.hashCode));
    });

    test('ConditionDto 序列化', () {
      const condition = ConditionDto(key: 'weather', expected: 'rainy');

      final json = condition.toJson();
      final restored = ConditionDto.fromJson(json);

      expect(restored.key, 'weather');
      expect(restored.expected, 'rainy');
    });

    test('AutomationDto equality 與 hashCode 覆蓋 edge cases', () {
      final base = AutomationDto(
        id: 'a1',
        name: 'n1',
        enabled: true,
        timezone: null,
        triggers: const [TriggerDto(type: 'cron', expression: '0 0 * * *')],
        conditions: const [],
        actions: const [],
      );
      final same = AutomationDto.fromJson(base.toJson());
      final different = AutomationDto(
        id: 'a1',
        name: 'n2',
        enabled: true,
        timezone: null,
        triggers: const [TriggerDto(type: 'cron', expression: '0 0 * * *')],
        conditions: const [],
        actions: const [],
      );

      expect(base, equals(same));
      expect(base.hashCode, equals(same.hashCode));
      expect(base == different, isFalse);
    });

    test('toString 與 null 列表情境', () {
      const triggerWithNull = TriggerDto(
        type: 'cron',
        expression: '*/5 * * * *',
      );
      const triggerWithNullWeekdays = TriggerDto(
        type: 'time',
        timeOfDay: '07:00',
        weekdays: null,
      );
      const condition = ConditionDto(key: 'k', expected: 1);
      final automation = AutomationDto(
        id: 'a2',
        name: 't',
        enabled: false,
        timezone: null,
        triggers: const [triggerWithNull],
        conditions: const [condition],
        actions: const [],
      );

      expect(triggerWithNull.toString(), contains('TriggerDto'));
      expect(
        triggerWithNullWeekdays ==
            const TriggerDto(type: 'time', timeOfDay: '07:00', weekdays: null),
        isTrue,
      );
      expect(condition.toString(), contains('ConditionDto'));
      expect(automation.toString(), contains('AutomationDto'));
    });

    test('TriggerDto _listEquals null 分支與 ConditionDto hashCode', () {
      const a = TriggerDto(type: 'time', timeOfDay: '07:00', weekdays: null);
      const b = TriggerDto(type: 'time', timeOfDay: '07:00', weekdays: null);
      expect(a, equals(b));

      const condA = ConditionDto(key: 'k', expected: null);
      const condB = ConditionDto(key: 'k', expected: null);
      expect(condA, equals(condB));
      expect(condA.hashCode, equals(condB.hashCode));
    });

    test('TriggerDto _listEquals 一側為 null 應視為不相等', () {
      const withNull = TriggerDto(
        type: 'time',
        timeOfDay: '07:00',
        weekdays: null,
      );
      const withWeekdays = TriggerDto(
        type: 'time',
        timeOfDay: '07:00',
        weekdays: [1, 2],
      );

      expect(withNull == withWeekdays, isFalse);
    });
  });
}
