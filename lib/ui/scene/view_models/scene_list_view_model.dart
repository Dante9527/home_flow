/// 場景列表 ViewModel
///
/// 管理場景列表頁面的狀態,包含場景列表和執行操作
library;

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/repositories/scene_repository_impl.dart';
import '../../../domain/models/scene.dart';

part 'scene_list_view_model.g.dart';

/// 場景列表 ViewModel
///
/// 管理場景列表的狀態和業務邏輯,包含:
/// - 載入場景列表
/// - 執行場景
/// - 刪除場景
///
/// 範例:
/// ```dart
/// final scenesAsync = ref.watch(sceneListViewModelProvider);
/// final sceneNotifier = ref.read(sceneListViewModelProvider.notifier);
///
/// // 取得場景列表
/// scenesAsync.when(
///   data: (scenes) => SceneList(scenes: scenes),
///   loading: () => SceneListSkeleton(),
///   error: (e, st) => ErrorView(message: e.toString()),
/// );
///
/// // 執行場景
/// await sceneNotifier.executeScene('scene-1');
/// ```
@riverpod
class SceneListViewModel extends _$SceneListViewModel {
  /// 追蹤 Provider 是否已被 dispose
  bool _disposed = false;

  @override
  FutureOr<List<Scene>> build() async {
    // 重置 dispose 狀態
    _disposed = false;

    // 註冊 dispose 回調
    ref.onDispose(() {
      _disposed = true;
    });

    return _loadScenes();
  }

  /// 載入場景列表
  ///
  /// 從 Repository 取得場景列表。若 Provider 已被 dispose 則返回空列表
  Future<List<Scene>> _loadScenes() async {
    final repository = await ref.read(sceneRepositoryProvider.future);

    // 檢查 Provider 是否仍然活躍，防止 dispose 後存取
    if (_disposed) {
      return [];
    }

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
  /// 返回執行是否成功。若 Provider 已被 dispose 則返回 false
  Future<bool> executeScene(String sceneId) async {
    final repository = await ref.read(sceneRepositoryProvider.future);

    // 檢查 Provider 是否仍然活躍，防止 dispose 後存取
    if (_disposed) {
      return false;
    }

    final result = await repository.executeScene(sceneId);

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
  /// 返回刪除是否成功。若 Provider 已被 dispose 則返回 false
  Future<bool> deleteScene(String sceneId) async {
    final repository = await ref.read(sceneRepositoryProvider.future);

    // 檢查 Provider 是否仍然活躍，防止 dispose 後存取
    if (_disposed) {
      return false;
    }

    final result = await repository.deleteScene(sceneId);

    // 再次檢查，因為 deleteScene 也是異步操作
    if (_disposed) {
      return false;
    }

    return result.fold(
      onOk: (_) {
        // 從列表中移除已刪除的場景
        final currentState = state.value;
        if (currentState != null) {
          final updatedScenes = currentState
              .where((s) => s.id != sceneId)
              .toList();
          state = AsyncData(updatedScenes);
        }
        return true;
      },
      onError: (error) => false,
    );
  }

  /// 重新載入場景列表
  ///
  /// 若 Provider 已被 dispose 則直接返回，不更新狀態
  Future<void> refresh() async {
    state = const AsyncLoading();
    try {
      final scenes = await _loadScenes();

      // 檢查 Provider 是否仍然活躍，防止 dispose 後存取
      if (_disposed) {
        return;
      }

      state = AsyncData(scenes);
    } catch (e) {
      // 檢查 Provider 是否仍然活躍，防止 dispose 後存取
      if (_disposed) {
        return;
      }

      state = AsyncError(e, StackTrace.current);
    }
  }
}
