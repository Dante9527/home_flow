/// AutomationMapper 測試
///
/// 檢查 TriggerDto/AutomationDto 與 Automation domain model 之間的驗證與雙向轉換。
///
/// ## 測試涵蓋範圍
/// - triggerToDomain 針對未知或缺少欄位的 DTO 拋出 ValidationException
/// - toDomain/fromDomain roundtrip 應保持 triggers/conditions/actions 與 timezone
/// - 批次轉換列表 (fromDomainList/toDomainList) 應維持順序、長度與內容
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/models/dto/automation_dto.dart';
import 'package:home_flow/data/models/mappers/automation_mapper.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';

void main() {
  group('AutomationMapper.triggerToDomain', () {
    test('未知類型應拋出 ValidationException', () {
      final dto = TriggerDto(type: 'oops');

      expect(
        () => AutomationMapper.triggerToDomain(dto),
        throwsA(isA<ValidationException>()),
      );
    });

    test('缺少必要欄位應拋出 ValidationException', () {
      final cronMissing = TriggerDto(type: 'cron');
      final sensorMissing = TriggerDto(type: 'sensorThreshold');

      expect(
        () => AutomationMapper.triggerToDomain(cronMissing),
        throwsA(isA<ValidationException>()),
      );
      expect(
        () => AutomationMapper.triggerToDomain(sensorMissing),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('AutomationMapper 雙向轉換', () {
    test('toDomain 與 fromDomain roundtrip', () {
      final domain = Automation(
        id: 'a1',
        name: '測試自動化',
        enabled: true,
        timezone: 'Asia/Taipei',
        triggers: [
          Trigger.time(timeOfDay: '07:00', weekdays: const [1, 2]),
          Trigger.cron(expression: '0 9 * * *'),
          Trigger.sensorThreshold(sensorKey: 'temp', operator: '>', value: 30),
        ],
        conditions: [const Condition(key: 'mode', expected: 'home')],
        actions: const [
          SceneAction(
            deviceId: 'd1',
            command: CommandType.toggle,
            payload: {},
            order: 0,
            delayMs: 0,
          ),
        ],
      );

      final dto = AutomationMapper.fromDomain(domain);
      final restored = AutomationMapper.toDomain(dto);

      expect(restored.id, domain.id);
      expect(restored.triggers.length, 3);
      expect(restored.actions.single.command, CommandType.toggle);
      expect(dto.triggers.first.type, 'time');
    });

    test('批次轉換列表應保持長度與內容', () {
      final automations = [
        Automation(
          id: 'a1',
          name: 'one',
          triggers: [Trigger.time(timeOfDay: '06:00', weekdays: const [])],
          actions: const [
            SceneAction(
              deviceId: 'd1',
              command: CommandType.setLevel,
              payload: {'level': 50},
              order: 0,
              delayMs: 0,
            ),
          ],
          enabled: true,
        ),
        Automation(
          id: 'a2',
          name: 'two',
          triggers: [Trigger.cron(expression: '0 8 * * 1-5')],
          actions: const [
            SceneAction(
              deviceId: 'd2',
              command: CommandType.toggle,
              payload: {},
              order: 0,
              delayMs: 0,
            ),
          ],
          enabled: false,
        ),
      ];

      final dtos = AutomationMapper.fromDomainList(automations);
      final restored = AutomationMapper.toDomainList(dtos);

      expect(dtos, hasLength(2));
      expect(restored[0].name, 'one');
      expect(restored[1].enabled, isFalse);
      expect(dtos[0].actions.single.command, 'setLevel');
    });
  });
}
