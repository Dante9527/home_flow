/// 場景列表 ViewModel
///
/// 管理場景列表頁面的狀態,包含場景列表和執行操作
library;

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/repositories/scene_repository_impl.dart';
import '../../../domain/models/scene.dart';

part 'scene_list_view_model.g.dart';

/// 場景列表狀態
///
/// 封裝場景列表所需的所有資料狀態。
class SceneListState {
  /// 場景列表
  final List<Scene> scenes;

  /// 正在執行中的場景 ID 集合
  final Set<String> executingSceneIds;

  const SceneListState({
    this.scenes = const [],
    this.executingSceneIds = const {},
  });

  /// 複製並修改
  SceneListState copyWith({
    List<Scene>? scenes,
    Set<String>? executingSceneIds,
  }) {
    return SceneListState(
      scenes: scenes ?? this.scenes,
      executingSceneIds: executingSceneIds ?? this.executingSceneIds,
    );
  }
}

/// 場景列表 ViewModel
///
/// 管理場景列表的狀態和業務邏輯,包含:
/// - 載入場景列表
/// - 執行場景
/// - 刪除場景
///
/// 範例:
/// ```dart
/// final stateAsync = ref.watch(sceneListViewModelProvider);
/// final sceneNotifier = ref.read(sceneListViewModelProvider.notifier);
///
/// // 取得場景列表
/// stateAsync.when(
///   data: (state) => SceneList(
///     scenes: state.scenes,
///     executingSceneIds: state.executingSceneIds,
///   ),
///   loading: () => SceneListSkeleton(),
///   error: (e, st) => ErrorView(message: e.toString()),
/// );
///
/// // 執行場景
/// await sceneNotifier.executeScene('scene-1');
/// ```
@riverpod
class SceneListViewModel extends _$SceneListViewModel {
  @override
  FutureOr<SceneListState> build() async {
    final scenes = await _loadScenes();
    return SceneListState(scenes: scenes);
  }

  /// 載入場景列表
  ///
  /// 從 Repository 取得場景列表。若 Provider 已被釋放則返回空列表
  Future<List<Scene>> _loadScenes() async {
    final repository = await ref.read(sceneRepositoryProvider.future);

    // 檢查 Provider 是否仍然有效
    if (!ref.mounted) return [];

    final result = await repository.getScenes();
    return result.fold(
      onOk: (scenes) => scenes,
      onError: (error) => throw error,
    );
  }

  /// 執行場景
  ///
  /// 參數:
  /// - [sceneId] 要執行的場景 ID
  ///
  /// 返回執行是否成功。若 Provider 已被釋放則返回 false
  Future<bool> executeScene(String sceneId) async {
    // 標記場景為執行中
    final currentState = state.value;
    if (currentState != null) {
      state = AsyncData(
        currentState.copyWith(
          executingSceneIds: {...currentState.executingSceneIds, sceneId},
        ),
      );
    }

    final repository = await ref.read(sceneRepositoryProvider.future);

    // 檢查 Provider 是否仍然有效
    if (!ref.mounted) return false;

    final result = await repository.executeScene(sceneId);

    // 移除執行中標記
    if (ref.mounted && state.value != null) {
      final updated = state.value!;
      state = AsyncData(
        updated.copyWith(
          executingSceneIds: {...updated.executingSceneIds}..remove(sceneId),
        ),
      );
    }

    return result.fold(
      onOk: (_) => true,
      onError: (error) {
        // 保持當前狀態,但可以透過其他方式顯示錯誤
        return false;
      },
    );
  }

  /// 刪除場景
  ///
  /// 參數:
  /// - [sceneId] 要刪除的場景 ID
  ///
  /// 返回刪除是否成功。若 Provider 已被釋放則返回 false
  Future<bool> deleteScene(String sceneId) async {
    final repository = await ref.read(sceneRepositoryProvider.future);

    // 檢查 Provider 是否仍然有效
    if (!ref.mounted) return false;

    final result = await repository.deleteScene(sceneId);

    // 再次檢查
    if (!ref.mounted) return false;

    return result.fold(
      onOk: (_) {
        // 從列表中移除已刪除的場景
        final currentState = state.value;
        if (currentState != null) {
          final updatedScenes = currentState.scenes
              .where((s) => s.id != sceneId)
              .toList();
          state = AsyncData(currentState.copyWith(scenes: updatedScenes));
        }
        return true;
      },
      onError: (error) => false,
    );
  }

  /// 重新載入場景列表
  ///
  /// 若 Provider 已被釋放則直接返回，不更新狀態
  Future<void> refresh() async {
    state = const AsyncLoading();
    try {
      final scenes = await _loadScenes();

      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return;

      state = AsyncData(SceneListState(scenes: scenes));
    } catch (e) {
      // 檢查 Provider 是否仍然有效
      if (!ref.mounted) return;

      state = AsyncError(e, StackTrace.current);
    }
  }
}
