/// SceneMapper 測試
///
/// 測試 SceneActionDto/Scene 與 domain 之間的轉換、例外處理與列表 round-trip。
///
/// ## 測試涵蓋範圍
/// - actionToDomain 應對未知 command 拋出 ValidationException
/// - SceneActionDto roundtrip 保留 payload, order, delay 與 command
/// - SceneMapper.fromDomain/toDomain 保留 description 與 actions
/// - SceneMapper.fromDomainList/toDomainList 於批次轉換時保持數量與內容
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/models/dto/scene_dto.dart';
import 'package:home_flow/data/models/mappers/scene_mapper.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';

void main() {
  group('SceneMapper.actionToDomain', () {
    test('未知指令應拋出 ValidationException', () {
      final dto = SceneActionDto(
        deviceId: 'd1',
        command: 'unknown',
        payload: const {},
        order: 0,
        delayMs: 0,
      );

      expect(
        () => SceneMapper.actionToDomain(dto),
        throwsA(isA<ValidationException>()),
      );
    });

    test('action roundtrip 應保持 payload 與順序', () {
      final action = SceneAction(
        deviceId: 'd1',
        command: CommandType.setMode,
        payload: const {'mode': 'eco'},
        order: 2,
        delayMs: 500,
      );

      final dto = SceneMapper.actionFromDomain(action);
      final restored = SceneMapper.actionToDomain(dto);

      expect(dto.command, 'setMode');
      expect(restored.command, CommandType.setMode);
      expect(restored.payload['mode'], 'eco');
      expect(restored.order, 2);
    });
  });

  group('SceneMapper scene 轉換', () {
    test('toDomain/fromDomain 應保留描述與動作', () {
      final scene = Scene.create(
        id: 's1',
        name: '晨間模式',
        description: '開燈與調整冷氣',
        actions: const [
          SceneAction(
            deviceId: 'light-1',
            command: CommandType.toggle,
            payload: {},
            order: 0,
            delayMs: 0,
          ),
          SceneAction(
            deviceId: 'ac-1',
            command: CommandType.setLevel,
            payload: {'temp': 24},
            order: 1,
            delayMs: 100,
          ),
        ],
      );

      final dto = SceneMapper.fromDomain(scene);
      final restored = SceneMapper.toDomain(dto);

      expect(dto.actions.length, 2);
      expect(restored.description, scene.description);
      expect(restored.actions[1].command, CommandType.setLevel);
    });

    test('批次轉換應保持列表數量', () {
      final scenes = [
        Scene.create(
          id: 's1',
          name: '一號',
          actions: const [
            SceneAction(
              deviceId: 'd1',
              command: CommandType.toggle,
              payload: {},
              order: 0,
              delayMs: 0,
            ),
          ],
        ),
        Scene.create(
          id: 's2',
          name: '二號',
          actions: const [
            SceneAction(
              deviceId: 'd2',
              command: CommandType.setLevel,
              payload: {'level': 80},
              order: 0,
              delayMs: 0,
            ),
          ],
        ),
      ];

      final dtos = SceneMapper.fromDomainList(scenes);
      final restored = SceneMapper.toDomainList(dtos);

      expect(dtos, hasLength(2));
      expect(restored[0].id, 's1');
      expect(restored[1].actions.first.payload['level'], 80);
    });
  });
}
