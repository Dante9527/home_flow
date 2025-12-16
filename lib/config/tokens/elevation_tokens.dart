/// 陰影層級設計 Token
///
/// 定義應用程式中所有陰影/高度的標準化尺度
///
/// 遵循 Material 3 的 Elevation 規範
///
/// 範例：
/// ```dart
/// Card(
///   elevation: elevationLow,
///   // ...
/// )
/// ```
library;

// ============================================
// 基礎陰影尺度 (Base Elevation Scale)
// ============================================

/// 無陰影 - 0dp
///
/// 使用場景：平面元件、與背景融合
const double elevationNone = 0.0;

/// 極低陰影 - 1dp
///
/// 使用場景：懸浮卡片、列表項
const double elevationLowest = 1.0;

/// 低陰影 - 2dp
///
/// 使用場景：標準卡片、表面元件
const double elevationLow = 2.0;

/// 中陰影 - 4dp
///
/// 使用場景：FAB、懸浮按鈕
const double elevationMedium = 4.0;

/// 高陰影 - 6dp
///
/// 使用場景：Snackbar、導航選單
const double elevationHigh = 6.0;

/// 最高陰影 - 8dp
///
/// 使用場景：Dialog、底部抽屜
const double elevationHighest = 8.0;

// ============================================
// 語意化陰影 (Semantic Elevation)
// ============================================

/// 卡片陰影
const double cardElevation = elevationLow; // 2

/// Dialog 陰影
const double dialogElevation = elevationHighest; // 8

/// FAB 陰影
const double fabElevation = elevationMedium; // 4

/// BottomSheet 陰影
const double bottomSheetElevation = elevationHighest; // 8

/// AppBar 陰影
const double appBarElevation = elevationNone; // 0

/// NavigationRail 陰影
const double navigationRailElevation = elevationNone; // 0

/// Drawer 陰影
const double drawerElevation = elevationLowest; // 1

/// DropdownMenu 陰影
const double dropdownElevation = elevationMedium; // 4

/// Tooltip 陰影
const double tooltipElevation = elevationMedium; // 4

// ============================================
// 發光效果 (Glow Effects)
// ============================================

/// 發光效果模糊半徑（標準）- 16dp
///
/// 設備開啟時的發光效果標準模糊半徑
const double glowBlurRadius = 16.0;

/// 發光效果模糊半徑（大型）- 24dp
///
/// 設備標題和插座等較大元件的發光效果
const double glowBlurRadiusLarge = 24.0;

/// 發光效果擴散半徑（標準）- 2dp
///
/// 設備開啟時的發光效果標準擴散半徑
const double glowSpreadRadius = 2.0;

/// 發光效果擴散半徑（大型）- 4dp
///
/// 設備標題和插座等較大元件的發光效果擴散
const double glowSpreadRadiusLarge = 4.0;
