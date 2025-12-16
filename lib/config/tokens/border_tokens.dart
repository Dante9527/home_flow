/// 邊框寬度設計 Token
///
/// 定義應用中常用的邊框寬度，確保一致的視覺體驗
///
/// 範例：
/// ```dart
/// Container(
///   decoration: BoxDecoration(
///     border: Border.all(width: borderWidthThin),
///   ),
/// )
/// ```
library;

// ============================================
// 邊框寬度 (Border Width)
// ============================================

/// 細邊框寬度 - 1.0px
///
/// 使用場景：分隔線、輕量邊框、圖表邊框
const double borderWidthThin = 1.0;

/// 中等邊框寬度 - 2.0px
///
/// 使用場景：強調邊框、選中狀態邊框
const double borderWidthMedium = 2.0;

/// 粗邊框寬度 - 4.0px
///
/// 使用場景：重點區域邊框、錯誤狀態邊框
const double borderWidthThick = 4.0;

// ============================================
// 語意化別名 (Semantic Aliases)
// ============================================

/// 分隔線寬度
///
/// 用於列表項目之間的分隔線
const double dividerWidth = borderWidthThin;

/// 輸入框邊框寬度
///
/// 用於 TextField、Dropdown 等輸入元件
const double inputBorderWidth = borderWidthThin;

/// 輸入框聚焦邊框寬度
///
/// 用於輸入元件聚焦狀態
const double inputFocusBorderWidth = borderWidthMedium;

/// 卡片邊框寬度
///
/// 用於有邊框的卡片元件
const double cardBorderWidth = borderWidthThin;

/// 圖表邊框寬度
///
/// 用於圖表元件的外框
const double chartBorderWidth = borderWidthThin;
