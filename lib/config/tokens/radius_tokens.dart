/// 圓角設計 Token
///
/// 定義應用程式中所有圓角半徑的標準化尺度
///
/// 遵循 Material 3 的圓角規範
///
/// 範例：
/// ```dart
/// Container(
///   decoration: BoxDecoration(
///     borderRadius: BorderRadius.circular(radiusLarge),
///   ),
/// )
/// ```
library;

// ============================================
// 基礎圓角尺度 (Base Radius Scale)
// ============================================

/// 無圓角 - 0px
const double radiusNone = 0.0;

/// 超小圓角 - 2px
///
/// 使用場景：微小元件、圖例色塊
const double radiusExtraSmall = 2.0;

/// 小圓角 - 4px
///
/// 使用場景：長條圖、小型標籤
const double radiusSmall = 4.0;

/// 中圓角 - 8px
///
/// 使用場景：按鈕、輸入框、Chip、Tooltip
const double radiusMedium = 8.0;

/// 大圓角 - 12px
///
/// 使用場景：卡片、圖表容器
const double radiusLarge = 12.0;

/// 超大圓角 - 16px
///
/// 使用場景：Dialog、BottomSheet、FAB
const double radiusExtraLarge = 16.0;

/// 巨大圓角 - 24px
///
/// 使用場景：特殊強調元件
const double radius2xl = 24.0;

/// 完全圓形
///
/// 使用場景：圓形按鈕、Avatar、狀態指示器
const double radiusFull = 9999.0;

// ============================================
// 語意化圓角 (Semantic Radius)
// ============================================

/// 卡片圓角
const double cardRadius = radiusLarge; // 12

/// 按鈕圓角
const double buttonRadius = radiusMedium; // 8

/// 輸入框圓角
const double inputRadius = radiusMedium; // 8

/// 對話框圓角
const double dialogRadius = radiusExtraLarge; // 16

/// BottomSheet 圓角
const double bottomSheetRadius = radiusExtraLarge; // 16

/// Chip 圓角
const double chipRadius = radiusMedium; // 8

/// Tooltip 圓角
const double tooltipRadius = radiusMedium; // 8

/// 圖表圓角
const double chartRadius = radiusLarge; // 12

/// 骨架屏圓角
const double skeletonRadius = radiusMedium; // 8

/// 長條圖圓角
const double barRadius = radiusSmall; // 4

/// 圖例色塊圓角
const double legendColorRadius = radiusExtraSmall; // 2
