/// SceneDto 與 SceneActionDto 序列化與 equality 測試
///
/// 驗證 SceneActionDto 與 SceneDto 的 JSON round-trip、比較與 toString。
///
/// ## 測試涵蓋範圍
/// - SceneActionDto toJson/fromJson roundtrip 與 hashCode/equals
/// - SceneActionDto 的 toString 包含類別名稱
/// - SceneDto equality/hashCode 與相同 actions 列表比較
/// - SceneDto 對 actions 順序變化應視為不同實例
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/models/dto/scene_dto.dart';

void main() {
  group('SceneDto 與 SceneActionDto', () {
    test('SceneActionDto toJson/fromJson roundtrip 與 equality', () {
      const dto = SceneActionDto(
        deviceId: 'd1',
        command: 'toggle',
        payload: {'k': 'v'},
        order: 1,
        delayMs: 10,
      );

      final restored = SceneActionDto.fromJson(dto.toJson());
      expect(restored, equals(dto));
      expect(restored.hashCode, equals(dto.hashCode));
      expect(dto.toString(), contains('SceneActionDto'));
    });

    test('SceneDto equality/hashCode 與列表比較', () {
      final a = SceneDto(
        id: 's1',
        name: 'scene',
        actions: const [
          SceneActionDto(
            deviceId: 'd1',
            command: 'toggle',
            payload: {},
            order: 0,
            delayMs: 0,
          ),
        ],
      );

      final b = SceneDto.fromJson(a.toJson());
      final c = SceneDto(
        id: 's1',
        name: 'scene',
        actions: const [
          SceneActionDto(
            deviceId: 'd1',
            command: 'toggle',
            payload: {},
            order: 1,
            delayMs: 0,
          ),
        ],
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a == c, isFalse);
    });
  });
}
