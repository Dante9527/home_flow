/// SceneListViewModel 測試
///
/// 測試場景列表頁面的狀態管理邏輯
///
/// ## 測試涵蓋範圍
/// - 初始化: 載入場景列表、載入失敗處理
/// - executeScene: 執行場景成功/失敗
/// - deleteScene: 刪除並更新列表
/// - refresh: 重新載入
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/repositories/scene_repository_impl.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/repositories/scene_repository.dart';
import 'package:home_flow/ui/scene/view_models/scene_list_view_model.dart';
import 'package:home_flow/utils/result.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../test/helpers/test_data.dart';
import 'scene_list_view_model_test.mocks.dart';

@GenerateMocks([SceneRepository])
void main() {
  group('SceneListViewModel', () {
    late MockSceneRepository mockSceneRepository;
    late ProviderContainer container;

    setUpAll(() {
      // 提供 Mockito 需要的預設值
      provideDummy<Result<List<Scene>>>(Result.ok([]));
      provideDummy<Result<Scene>>(Result.ok(TestData.fixedScene()));
      provideDummy<Result<void>>(const Result.ok(null));
    });

    setUp(() {
      mockSceneRepository = MockSceneRepository();
    });

    tearDown(() {
      container.dispose();
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          sceneRepositoryProvider.overrideWith(
            (_) async => mockSceneRepository,
          ),
        ],
      );
    }

    group('初始化', () {
      test('應該載入場景列表', () async {
        final scenes = TestData.sceneList(count: 3);
        when(
          mockSceneRepository.getScenes(),
        ).thenAnswer((_) async => Result.ok(scenes));

        container = createContainer();

        final state = await container.read(sceneListViewModelProvider.future);

        expect(state.scenes, hasLength(3));
        verify(mockSceneRepository.getScenes()).called(1);
      });

      test('載入失敗時應拋出錯誤', () async {
        when(
          mockSceneRepository.getScenes(),
        ).thenAnswer((_) async => Result.error(Exception('載入失敗')));

        container = createContainer();

        // 等待異步操作完成
        Object? caughtError;
        try {
          await container.read(sceneListViewModelProvider.future);
        } catch (e) {
          caughtError = e;
        }

        // 可能是原始 Exception 或 Riverpod 的 StateError
        expect(caughtError, isNotNull);
        expect(caughtError, anyOf(isA<Exception>(), isA<StateError>()));
      });
    });

    group('executeScene', () {
      test('成功執行場景應返回 true', () async {
        final scenes = [TestData.fixedScene()];
        when(
          mockSceneRepository.getScenes(),
        ).thenAnswer((_) async => Result.ok(scenes));
        when(
          mockSceneRepository.executeScene(any),
        ).thenAnswer((_) async => const Result.ok(null));

        container = createContainer();
        await container.read(sceneListViewModelProvider.future);

        final result = await container
            .read(sceneListViewModelProvider.notifier)
            .executeScene('test-scene-1');

        expect(result, isTrue);
        verify(mockSceneRepository.executeScene('test-scene-1')).called(1);
      });

      test('執行失敗應返回 false', () async {
        final scenes = [TestData.fixedScene()];
        when(
          mockSceneRepository.getScenes(),
        ).thenAnswer((_) async => Result.ok(scenes));
        when(
          mockSceneRepository.executeScene(any),
        ).thenAnswer((_) async => Result.error(Exception('執行失敗')));

        container = createContainer();
        await container.read(sceneListViewModelProvider.future);

        final result = await container
            .read(sceneListViewModelProvider.notifier)
            .executeScene('test-scene-1');

        expect(result, isFalse);
      });
    });

    group('deleteScene', () {
      test('成功刪除場景應更新列表', () async {
        final scene1 = Scene.create(
          id: 'scene-1',
          name: '場景 1',
          actions: [
            const SceneAction(
              deviceId: 'device-1',
              command: CommandType.toggle,
            ),
          ],
        );
        final scene2 = Scene.create(
          id: 'scene-2',
          name: '場景 2',
          actions: [
            const SceneAction(
              deviceId: 'device-2',
              command: CommandType.toggle,
            ),
          ],
        );

        when(
          mockSceneRepository.getScenes(),
        ).thenAnswer((_) async => Result.ok([scene1, scene2]));
        when(
          mockSceneRepository.deleteScene(any),
        ).thenAnswer((_) async => const Result.ok(null));

        container = createContainer();
        await container.read(sceneListViewModelProvider.future);

        await container
            .read(sceneListViewModelProvider.notifier)
            .deleteScene('scene-1');

        verify(mockSceneRepository.deleteScene('scene-1')).called(1);
        final state = await container.read(sceneListViewModelProvider.future);
        expect(state.scenes, hasLength(1));
        expect(state.scenes.first.id, 'scene-2');
      });
    });

    group('refresh', () {
      test('應該重新載入場景列表', () async {
        final initialScenes = TestData.sceneList(count: 2);
        final updatedScenes = TestData.sceneList(count: 4);

        when(
          mockSceneRepository.getScenes(),
        ).thenAnswer((_) async => Result.ok(initialScenes));

        container = createContainer();
        await container.read(sceneListViewModelProvider.future);

        // 更新 mock 返回值
        when(
          mockSceneRepository.getScenes(),
        ).thenAnswer((_) async => Result.ok(updatedScenes));

        await container.read(sceneListViewModelProvider.notifier).refresh();

        final state = await container.read(sceneListViewModelProvider.future);
        expect(state.scenes, hasLength(4));
        verify(mockSceneRepository.getScenes()).called(2); // 初始 + refresh
      });
    });
  });
}
