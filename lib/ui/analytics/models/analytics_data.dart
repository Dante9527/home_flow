/// 分析資料模型
///
/// 定義資料分析頁面所需的資料結構
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../l10n/app_localizations.dart';
import 'analytics_enums.dart';

part 'analytics_data.freezed.dart';

/// 日期範圍選項
enum DateRange {
  /// 過去 7 天
  last7Days(7),

  /// 過去 30 天
  last30Days(30),

  /// 過去 90 天
  last90Days(90);

  final int days;

  const DateRange(this.days);
}

/// DateRange 的本地化擴展
///
/// 提供本地化的標籤顯示。
extension DateRangeL10n on DateRange {
  /// 取得本地化的日期範圍標籤
  ///
  /// 參數:
  /// - [l10n] 本地化物件
  ///
  /// 返回:
  /// - 本地化的標籤文字
  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case DateRange.last7Days:
        return l10n.dateRangeLast7Days;
      case DateRange.last30Days:
        return l10n.dateRangeLast30Days;
      case DateRange.last90Days:
        return l10n.dateRangeLast90Days;
    }
  }
}

/// 能源使用資料點
@freezed
abstract class EnergyDataPoint with _$EnergyDataPoint {
  const factory EnergyDataPoint({
    /// 日期
    required DateTime date,

    /// 能源使用量 (kWh)
    required double usage,
  }) = _EnergyDataPoint;
}

/// 設備使用資料
@freezed
abstract class DeviceUsageData with _$DeviceUsageData {
  const factory DeviceUsageData({
    /// 設備類型 (使用 enum 識別符)
    required AnalyticsDeviceType deviceType,

    /// 使用次數
    required int usageCount,

    /// 百分比
    required double percentage,
  }) = _DeviceUsageData;
}

/// 房間活動資料
@freezed
abstract class RoomActivityData with _$RoomActivityData {
  const factory RoomActivityData({
    /// 房間類型 (使用 enum 識別符)
    required AnalyticsRoomType roomType,

    /// 活動次數
    required int activityCount,

    /// 百分比
    required double percentage,
  }) = _RoomActivityData;
}

/// 分析資料狀態
@freezed
abstract class AnalyticsState with _$AnalyticsState {
  const factory AnalyticsState({
    /// 當前選擇的日期範圍
    required DateRange dateRange,

    /// 能源使用趨勢資料
    required List<EnergyDataPoint> energyUsage,

    /// 設備使用統計
    required List<DeviceUsageData> deviceUsage,

    /// 房間活動統計
    required List<RoomActivityData> roomActivity,

    /// 總能源消耗 (kWh)
    required double totalEnergyUsage,

    /// 平均日消耗 (kWh)
    required double averageDailyUsage,

    /// 較上期變化百分比
    required double changePercentage,

    /// 最活躍設備類型 (使用 enum 識別符)
    required AnalyticsDeviceType mostActiveDeviceType,

    /// 最活躍房間類型 (使用 enum 識別符)
    required AnalyticsRoomType mostActiveRoomType,
  }) = _AnalyticsState;
}
