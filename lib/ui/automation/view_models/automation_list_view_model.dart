/// 自動化列表 ViewModel
///
/// 管理自動化列表頁面的狀態,包含自動化列表和啟用/停用操作
library;

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/repositories/automation_repository_impl.dart';
import '../../../domain/models/automation.dart';

part 'automation_list_view_model.g.dart';

/// 自動化列表 ViewModel
///
/// 管理自動化列表的狀態和業務邏輯,包含:
/// - 載入自動化列表
/// - 切換啟用/停用狀態
/// - 刪除自動化
///
/// 範例:
/// ```dart
/// final automationsAsync = ref.watch(automationListViewModelProvider);
/// final automationNotifier = ref.read(automationListViewModelProvider.notifier);
///
/// // 取得自動化列表
/// automationsAsync.when(
///   data: (automations) => AutomationList(automations: automations),
///   loading: () => AutomationListSkeleton(),
///   error: (e, st) => ErrorView(message: e.toString()),
/// );
///
/// // 切換啟用狀態
/// await automationNotifier.toggleEnabled('auto-1');
/// ```
@riverpod
class AutomationListViewModel extends _$AutomationListViewModel {
  @override
  FutureOr<List<Automation>> build() async {
    return _loadAutomations();
  }

  /// 載入自動化列表
  Future<List<Automation>> _loadAutomations() async {
    final repository = await ref.read(automationRepositoryProvider.future);
    final result = await repository.getAutomations();

    return result.fold(
      onOk: (automations) => automations,
      onError: (error) => throw error,
    );
  }

  /// 切換自動化啟用狀態
  ///
  /// 參數:
  /// - [automationId] 要切換的自動化 ID
  ///
  /// 返回操作是否成功。
  Future<bool> toggleEnabled(String automationId) async {
    final currentState = state.value;
    if (currentState == null) return false;

    final automation = currentState
        .where((a) => a.id == automationId)
        .firstOrNull;
    if (automation == null) return false;

    final updatedAutomation = automation.copyWith(enabled: !automation.enabled);

    final repository = await ref.read(automationRepositoryProvider.future);
    final result = await repository.updateAutomation(updatedAutomation);

    return result.fold(
      onOk: (updated) {
        // 更新列表中的自動化
        final updatedList = currentState.map((a) {
          return a.id == automationId ? updated : a;
        }).toList();
        state = AsyncData(updatedList);
        return true;
      },
      onError: (error) => false,
    );
  }

  /// 刪除自動化
  ///
  /// 參數:
  /// - [automationId] 要刪除的自動化 ID
  ///
  /// 返回刪除是否成功。
  Future<bool> deleteAutomation(String automationId) async {
    final repository = await ref.read(automationRepositoryProvider.future);
    final result = await repository.deleteAutomation(automationId);

    return result.fold(
      onOk: (_) {
        // 從列表中移除已刪除的自動化
        final currentState = state.value;
        if (currentState != null) {
          final updatedList = currentState
              .where((a) => a.id != automationId)
              .toList();
          state = AsyncData(updatedList);
        }
        return true;
      },
      onError: (error) => false,
    );
  }

  /// 重新載入自動化列表
  Future<void> refresh() async {
    state = const AsyncLoading();
    try {
      final automations = await _loadAutomations();
      state = AsyncData(automations);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }
}
