/// Scene 模型測試
///
/// 驗證 Scene 與 SceneAction 的排序、驗證與 immutability。
///
/// ## 測試涵蓋範圍
/// - 動作依 order 欄位排序
/// - 重複 deviceId 檢測 (ConflictException)
/// - delayMs 非負驗證 (ValidationException)
/// - 必填欄位驗證 (id/name/actions/deviceId 非空)
/// - SceneAction 與 Scene 的 copyWith
/// - equality/hashCode 比較 actions 順序與 payload 內容
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';

void main() {
  group('Scene', () {
    test('動作應依 order 排序且不可重複設備', () {
      final scene = Scene.create(
        id: 's1',
        name: 'Evening',
        actions: [
          SceneAction(deviceId: 'd2', command: CommandType.toggle, order: 2),
          SceneAction(deviceId: 'd1', command: CommandType.toggle, order: 1),
        ],
      );

      expect(scene.actions.first.deviceId, 'd1');
      expect(scene.actions.last.deviceId, 'd2');
    });

    test('重複設備應丟 ConflictException', () {
      expect(
        () => Scene.create(
          id: 's1',
          name: 'Invalid',
          actions: [
            SceneAction(deviceId: 'd1', command: CommandType.toggle),
            SceneAction(deviceId: 'd1', command: CommandType.toggle),
          ],
        ),
        throwsA(isA<ConflictException>()),
      );
    });

    test('負 delay 應丟 AssertionError（Freezed @Assert 檢查）', () {
      expect(
        () => SceneAction(
          deviceId: 'd1',
          command: CommandType.toggle,
          delayMs: -1,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('空 actions 或空 id/name/deviceId 應丟 ValidationException', () {
      expect(
        () => Scene.create(id: 's1', name: 'Empty actions', actions: const []),
        throwsA(isA<ValidationException>()),
      );

      expect(
        () => Scene.create(
          id: '',
          name: 'No id',
          actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
        ),
        throwsA(isA<ValidationException>()),
      );

      expect(
        () => Scene.create(
          id: 's1',
          name: '',
          actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
        ),
        throwsA(isA<ValidationException>()),
      );

      expect(
        () => SceneAction(deviceId: '', command: CommandType.toggle),
        throwsA(isA<AssertionError>()),
      );
    });

    test('copyWith 應回傳新實例且包含更新欄位', () {
      final scene = Scene(
        id: 's1',
        name: 'Evening',
        actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
      );

      final copied = scene.copyWith(name: 'Morning');

      expect(identical(scene, copied), isFalse);
      expect(copied.name, 'Morning');
      expect(scene.name, 'Evening');
    });

    test(
      'SceneAction copyWith 與 equality/hashCode 應考量 payload/order/delay',
      () {
        final action = SceneAction(
          deviceId: 'd1',
          command: CommandType.toggle,
          payload: const {'k': 1},
          order: 1,
          delayMs: 10,
        );

        final copied = action.copyWith(
          payload: const {'k': 2},
          order: 2,
          delayMs: 20,
        );

        expect(identical(action, copied), isFalse);
        expect(copied.payload['k'], 2);
        expect(copied.order, 2);
        expect(copied.delayMs, 20);
        expect(action == copied, isFalse);

        final same = action.copyWith();
        expect(action == same, isTrue);
        expect(action.hashCode, same.hashCode);
      },
    );

    test('Scene equality 應比較 actions 順序與 payload', () {
      final sceneA = Scene(
        id: 's1',
        name: 'Evening',
        actions: [
          SceneAction(
            deviceId: 'd1',
            command: CommandType.toggle,
            payload: const {'k': 1},
          ),
        ],
      );

      final sceneB = Scene(
        id: 's1',
        name: 'Evening',
        actions: [
          SceneAction(
            deviceId: 'd1',
            command: CommandType.toggle,
            payload: const {'k': 1},
          ),
        ],
      );

      final sceneC = Scene(
        id: 's1',
        name: 'Evening',
        actions: [
          SceneAction(
            deviceId: 'd1',
            command: CommandType.toggle,
            payload: const {'k': 2},
          ),
        ],
      );

      final sceneD = Scene(
        id: 's1',
        name: 'Evening',
        actions: [
          SceneAction(deviceId: 'd2', command: CommandType.toggle),
          SceneAction(deviceId: 'd1', command: CommandType.toggle),
        ],
      );

      expect(sceneA == sceneB, isTrue);
      expect(sceneA == sceneC, isFalse, reason: 'payload 不同');
      expect(sceneA == sceneD, isFalse, reason: 'actions 順序與內容不同');
    });

    test('Scene hashCode 與 copyWith 覆蓋所有欄位', () {
      final base = Scene(
        id: 's1',
        name: 'Evening',
        description: 'desc',
        actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
      );

      final same = base.copyWith();
      final changed = base.copyWith(
        id: 's2',
        name: 'Morning',
        description: 'new',
        actions: [SceneAction(deviceId: 'd2', command: CommandType.toggle)],
      );

      expect(base.hashCode, same.hashCode);
      expect(base == same, isTrue);
      expect(base == changed, isFalse);
      expect(changed.id, 's2');
      expect(changed.description, 'new');
      expect(changed.actions.first.deviceId, 'd2');
    });

    // ============================================
    // 補充測試：排序邏輯驗證
    // ============================================

    test('相同 order 值的動作應保持輸入順序（穩定排序）', () {
      final scene = Scene.create(
        id: 's1',
        name: 'Same Order Test',
        actions: [
          SceneAction(deviceId: 'd1', command: CommandType.toggle, order: 1),
          SceneAction(deviceId: 'd2', command: CommandType.toggle, order: 1),
          SceneAction(deviceId: 'd3', command: CommandType.toggle, order: 1),
        ],
      );

      // 由於 order 都是 1，應保持輸入順序 d1, d2, d3
      expect(scene.actions[0].deviceId, 'd1');
      expect(scene.actions[1].deviceId, 'd2');
      expect(scene.actions[2].deviceId, 'd3');
      expect(scene.actions.every((a) => a.order == 1), isTrue);
    });

    test('負數 order 應在正數之前排序', () {
      final scene = Scene.create(
        id: 's1',
        name: 'Negative Order Test',
        actions: [
          SceneAction(deviceId: 'd1', command: CommandType.toggle, order: 10),
          SceneAction(deviceId: 'd2', command: CommandType.toggle, order: -5),
          SceneAction(deviceId: 'd3', command: CommandType.toggle, order: 0),
          SceneAction(deviceId: 'd4', command: CommandType.toggle, order: -10),
        ],
      );

      // 排序後應為: -10, -5, 0, 10
      expect(scene.actions[0].deviceId, 'd4');
      expect(scene.actions[0].order, -10);
      expect(scene.actions[1].deviceId, 'd2');
      expect(scene.actions[1].order, -5);
      expect(scene.actions[2].deviceId, 'd3');
      expect(scene.actions[2].order, 0);
      expect(scene.actions[3].deviceId, 'd1');
      expect(scene.actions[3].order, 10);
    });

    test('非連續 order 值應正確排序', () {
      final scene = Scene.create(
        id: 's1',
        name: 'Order Gaps Test',
        actions: [
          SceneAction(deviceId: 'd1', command: CommandType.toggle, order: 1000),
          SceneAction(deviceId: 'd2', command: CommandType.toggle, order: 0),
          SceneAction(deviceId: 'd3', command: CommandType.toggle, order: 100),
          SceneAction(deviceId: 'd4', command: CommandType.toggle, order: 5),
        ],
      );

      // 排序後應為: 0, 5, 100, 1000
      expect(scene.actions[0].order, 0);
      expect(scene.actions[0].deviceId, 'd2');
      expect(scene.actions[1].order, 5);
      expect(scene.actions[1].deviceId, 'd4');
      expect(scene.actions[2].order, 100);
      expect(scene.actions[2].deviceId, 'd3');
      expect(scene.actions[3].order, 1000);
      expect(scene.actions[3].deviceId, 'd1');
    });

    test('反向輸入的動作應被正確排序', () {
      final scene = Scene.create(
        id: 's1',
        name: 'Reverse Order Test',
        actions: [
          SceneAction(deviceId: 'd5', command: CommandType.toggle, order: 4),
          SceneAction(deviceId: 'd4', command: CommandType.toggle, order: 3),
          SceneAction(deviceId: 'd3', command: CommandType.toggle, order: 2),
          SceneAction(deviceId: 'd2', command: CommandType.toggle, order: 1),
          SceneAction(deviceId: 'd1', command: CommandType.toggle, order: 0),
        ],
      );

      // 排序後應為: 0, 1, 2, 3, 4
      expect(scene.actions[0].order, 0);
      expect(scene.actions[0].deviceId, 'd1');
      expect(scene.actions[1].order, 1);
      expect(scene.actions[1].deviceId, 'd2');
      expect(scene.actions[2].order, 2);
      expect(scene.actions[2].deviceId, 'd3');
      expect(scene.actions[3].order, 3);
      expect(scene.actions[3].deviceId, 'd4');
      expect(scene.actions[4].order, 4);
      expect(scene.actions[4].deviceId, 'd5');
    });
  });
}
