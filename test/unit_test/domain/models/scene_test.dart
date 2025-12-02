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
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';

void main() {
  group('Scene', () {
    test('動作應依 order 排序且不可重複設備', () {
      final scene = Scene(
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
        () => Scene(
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

    test('負 delay 應丟 ValidationException', () {
      expect(
        () => Scene(
          id: 's1',
          name: 'Invalid delay',
          actions: [
            SceneAction(
              deviceId: 'd1',
              command: CommandType.toggle,
              delayMs: -1,
            ),
          ],
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('空 actions 或空 id/name/deviceId 應丟 ValidationException', () {
      expect(
        () => Scene(id: 's1', name: 'Empty actions', actions: const []),
        throwsA(isA<ValidationException>()),
      );

      expect(
        () => Scene(
          id: '',
          name: 'No id',
          actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
        ),
        throwsA(isA<ValidationException>()),
      );

      expect(
        () => Scene(
          id: 's1',
          name: '',
          actions: [SceneAction(deviceId: 'd1', command: CommandType.toggle)],
        ),
        throwsA(isA<ValidationException>()),
      );

      expect(
        () => SceneAction(deviceId: '', command: CommandType.toggle),
        throwsA(isA<ValidationException>()),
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
  });
}
