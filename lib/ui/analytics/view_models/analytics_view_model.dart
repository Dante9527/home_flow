/// 分析頁面 ViewModel
///
/// 管理資料分析頁面的狀態,包含能源使用、設備統計等
library;

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/analytics_data.dart';
import '../providers/fake_analytics_provider.dart';

part 'analytics_view_model.g.dart';

/// Fake Analytics Provider
@riverpod
FakeAnalyticsProvider fakeAnalyticsProvider(Ref ref) {
  return FakeAnalyticsProvider();
}

/// 分析頁面 ViewModel
///
/// 管理資料分析的狀態和業務邏輯,包含:
/// - 載入分析資料
/// - 切換日期範圍
/// - 刷新資料
///
/// 範例:
/// ```dart
/// final analyticsAsync = ref.watch(analyticsViewModelProvider);
/// final analyticsNotifier = ref.read(analyticsViewModelProvider.notifier);
///
/// // 取得分析資料
/// analyticsAsync.when(
///   data: (state) => AnalyticsContent(state: state),
///   loading: () => AnalyticsSkeleton(),
///   error: (e, st) => ErrorView(message: e.toString()),
/// );
///
/// // 切換日期範圍
/// await analyticsNotifier.setDateRange(DateRange.last30Days);
/// ```
@riverpod
class AnalyticsViewModel extends _$AnalyticsViewModel {
  @override
  FutureOr<AnalyticsState> build() async {
    return _loadAnalytics(DateRange.last7Days);
  }

  /// 載入分析資料
  Future<AnalyticsState> _loadAnalytics(DateRange dateRange) async {
    final provider = ref.read(fakeAnalyticsProviderProvider);
    return provider.generateAnalyticsData(dateRange);
  }

  /// 設定日期範圍
  ///
  /// 參數:
  /// - [dateRange] 新的日期範圍
  Future<void> setDateRange(DateRange dateRange) async {
    try {
      state = const AsyncLoading();
      final analytics = await _loadAnalytics(dateRange);
      state = AsyncData(analytics);
    } on StateError {
      // Provider 已被 dispose，忽略狀態更新
    } catch (e) {
      try {
        state = AsyncError(e, StackTrace.current);
      } on StateError {
        // Provider 已被 dispose，忽略狀態更新
      }
    }
  }

  /// 重新載入分析資料
  Future<void> refresh() async {
    final currentDateRange = state.value?.dateRange ?? DateRange.last7Days;
    try {
      state = const AsyncLoading();
      final analytics = await _loadAnalytics(currentDateRange);
      state = AsyncData(analytics);
    } on StateError {
      // Provider 已被 dispose，忽略狀態更新
    } catch (e) {
      try {
        state = AsyncError(e, StackTrace.current);
      } on StateError {
        // Provider 已被 dispose，忽略狀態更新
      }
    }
  }
}
