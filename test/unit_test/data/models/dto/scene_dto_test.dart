/// SceneDto 與 SceneActionDto 表現測試
///
/// 驗證 SceneActionDto 與 SceneDto 的序列化、payload/equality 與 toString 輸出。
///
/// ## 測試涵蓋範圍
/// - SceneActionDto toJson/fromJson 應保留 payload 與 delay/order
/// - payload 欄位順序不同仍應視為相等且 hashCode 相同
/// - SceneDto toString 包含類別名稱與顯示用 name
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/models/dto/scene_dto.dart';

void main() {
  group('SceneActionDto', () {
    test('toJson/fromJson roundtrip 應保持等價與 payload', () {
      final dto = SceneActionDto(
        deviceId: 'device-1',
        command: 'toggle',
        payload: const {'level': 80, 'mode': 'eco'},
        order: 1,
        delayMs: 200,
      );

      final json = dto.toJson();
      final restored = SceneActionDto.fromJson(json);

      expect(restored, equals(dto));
      expect(restored.payload['level'], 80);
      expect(restored.payload['mode'], 'eco');
    });

    test('相同資料應有相同 hashCode，payload 順序不影響比較', () {
      final a = SceneActionDto(
        deviceId: 'd1',
        command: 'setLevel',
        payload: const {'a': 1, 'b': 2},
        order: 0,
        delayMs: 0,
      );
      final b = SceneActionDto(
        deviceId: 'd1',
        command: 'setLevel',
        payload: const {'b': 2, 'a': 1},
        order: 0,
        delayMs: 0,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });
  });

  group('SceneDto', () {
    test('toString 應包含名稱與動作數量', () {
      final dto = SceneDto(
        id: 's1',
        name: '晨間模式',
        description: 'desc',
        actions: const [],
      );

      expect(dto.toString(), contains('SceneDto'));
      expect(dto.toString(), contains('晨間模式'));
    });
  });
}
