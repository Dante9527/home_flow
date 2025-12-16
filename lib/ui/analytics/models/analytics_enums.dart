/// 分析頁面專用枚舉
///
/// 定義分析統計使用的設備類型和房間類型，用於資料層與 UI 層的翻譯分離
library;

/// 分析統計的設備類型
///
/// 注意：這與 `domain/models/enums.dart` 中的 `DeviceType` 不同，
/// 此 enum 專門用於分析統計頁面，包含更細分的統計類別。
///
/// 範例:
/// ```dart
/// final type = AnalyticsDeviceType.light;
/// final name = type.localizedName(context); // "燈光" 或 "Light"
/// ```
enum AnalyticsDeviceType {
  /// 燈光設備
  light,

  /// 空調設備
  ac,

  /// 窗簾設備
  curtain,

  /// 插座設備
  socket,

  /// 感測器設備
  sensor,
}

/// 分析統計的房間類型
///
/// 用於房間活動統計，提供預設的房間分類。
///
/// 範例:
/// ```dart
/// final room = AnalyticsRoomType.livingRoom;
/// final name = room.localizedName(context); // "客廳" 或 "Living Room"
/// ```
enum AnalyticsRoomType {
  /// 客廳
  livingRoom,

  /// 臥室
  bedroom,

  /// 廚房
  kitchen,

  /// 浴室
  bathroom,

  /// 書房
  study,
}
