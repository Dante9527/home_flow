/// 間距設計 Token
///
/// 基於 4px 基礎單位的 8 點網格系統，提供一致的間距尺度
///
/// 符合 Material 3 間距規範
///
/// 範例：
/// ```dart
/// Container(
///   padding: EdgeInsets.all(spacingBase),
///   margin: EdgeInsets.symmetric(horizontal: spacingSmall),
/// )
/// ```
library;

// ============================================
// 基礎間距尺度 (Base Spacing Scale)
// ============================================

/// 微小間距 - 2px
///
/// 使用場景：極緊密的元素間距、圖示與文字微調
const double spacingTiny = 2.0;

/// 超小間距 - 4px
///
/// 使用場景：緊密佈局、列表項內部微間距
const double spacingExtraSmall = 4.0;

/// 迷你間距 - 6px
///
/// 使用場景：特殊緊密佈局
const double spacingMini = 6.0;

/// 小間距 - 8px
///
/// 使用場景：元素內部間距、相關元素間距
const double spacingSmall = 8.0;

/// 中間距 - 12px
///
/// 使用場景：卡片內部、區段內元素間距
const double spacingMedium = 12.0;

/// 標準間距 - 16px（基準值）
///
/// 使用場景：頁面邊距、卡片內邊距、區段間距
const double spacingBase = 16.0;

/// 大間距 - 20px
///
/// 使用場景：重要區塊間距
const double spacingLarge = 20.0;

/// 超大間距 - 24px
///
/// 使用場景：主要區段分隔、桌面版頁面邊距
const double spacingExtraLarge = 24.0;

/// 巨大間距 - 32px
///
/// 使用場景：主要內容區塊分隔、桌面版大間距
const double spacing2xl = 32.0;

/// 特大間距 - 48px
///
/// 使用場景：頁面級別分隔、視覺重點區域
const double spacing3xl = 48.0;

/// 極大間距 - 64px
///
/// 使用場景：特殊佈局需求
const double spacing4xl = 64.0;

// ============================================
// 語意化間距 (Semantic Spacing)
// ============================================

/// 頁面水平邊距（手機）
const double pagePaddingMobile = spacingBase; // 16

/// 頁面水平邊距（平板）
const double pagePaddingTablet = spacingExtraLarge; // 24

/// 頁面水平邊距（桌面）
const double pagePaddingDesktop = spacing2xl; // 32

/// 卡片內邊距
const double cardPadding = spacingBase; // 16

/// 列表項間距
const double listItemSpacing = spacingMedium; // 12

/// 區段標題與內容間距
const double sectionContentSpacing = spacingMedium; // 12

/// 區段之間間距
const double sectionSpacing = spacingExtraLarge; // 24

/// 表單欄位間距
const double formFieldSpacing = spacingBase; // 16

/// 按鈕內水平邊距
const double buttonPaddingHorizontal = spacingExtraLarge; // 24

/// 按鈕內垂直邊距
const double buttonPaddingVertical = spacingMedium; // 12

/// 圖表內容邊距
const double chartContentPadding = spacingBase; // 16

/// 圖表標題間距
const double chartTitleSpacing = spacingMedium; // 12

/// 圖表卡片間距
const double chartCardSpacing = spacingExtraLarge; // 24

/// Tooltip 水平邊距
const double tooltipPaddingHorizontal = spacingMedium; // 12

/// Tooltip 垂直邊距
const double tooltipPaddingVertical = spacingSmall; // 8

// ============================================
// 分隔線高度 (Divider Heights)
// ============================================

/// 細分隔線高度 - 1px
///
/// 使用場景：列表項分隔、設定頁面分隔線
const double dividerHeightThin = 1.0;

/// 中分隔線高度 - 12px
///
/// 使用場景：區段間適度分隔
const double dividerHeightMedium = 12.0;

/// 粗分隔線高度 - 24px
///
/// 使用場景：主要區塊分隔、設備控制區段分隔
const double dividerHeightLarge = 24.0;

// ============================================
// 全螢幕模式間距 (Fullscreen Spacing)
// ============================================

/// 全螢幕控制層漸層高度
const double fullscreenOverlayHeight = 120.0;

/// 全螢幕邊距
const double fullscreenPadding = spacingExtraLarge; // 24

/// 全螢幕控制按鈕邊距
const double fullscreenButtonPadding = spacingBase; // 16

// ============================================
// 登入頁面間距 (Login Spacing)
// ============================================

/// 登入頁面內邊距
const double loginPadding = spacingExtraLarge; // 24

/// 登入頁面大間距
const double loginLargePadding = spacing2xl; // 32

/// 登入頁面特大間距
const double loginExtraLargePadding = spacing3xl; // 48

// ============================================
// 設備控制間距 (Device Control Spacing)
// ============================================

/// 設備控制頁面邊距
const double deviceControlPadding = spacingExtraLarge; // 24

/// 設備控制元件間距
const double deviceControlSpacing = spacingBase; // 16

/// 感測器資料項寬度
const double sensorDataItemWidth = 140.0;
