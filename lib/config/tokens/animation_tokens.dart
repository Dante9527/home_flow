/// 動畫時長設計 Token
///
/// 定義應用程式中所有動畫效果的標準化時長
///
/// 遵循 Material 3 的 Motion 規範
///
/// 範例：
/// ```dart
/// AnimatedContainer(
///   duration: durationMedium,
///   // ...
/// )
/// ```
library;

// ============================================
// 基礎動畫時長 (Base Duration Scale)
// ============================================

/// 即時動畫 - 50ms
///
/// 使用場景：微互動、狀態切換
const Duration durationInstant = Duration(milliseconds: 50);

/// 快速動畫 - 100ms
///
/// 使用場景：按鈕按壓、hover 效果
const Duration durationFast = Duration(milliseconds: 100);

/// 較快動畫 - 150ms
///
/// 使用場景：小型元件動畫
const Duration durationQuick = Duration(milliseconds: 150);

/// 標準動畫 - 200ms
///
/// 使用場景：一般過渡效果
const Duration durationBase = Duration(milliseconds: 200);

/// 中等動畫 - 300ms
///
/// 使用場景：大多數 UI 動畫、圖表動畫
const Duration durationMedium = Duration(milliseconds: 300);

/// 較慢動畫 - 350ms
///
/// 使用場景：頁面轉場
const Duration durationSlow = Duration(milliseconds: 350);

/// 慢速動畫 - 500ms
///
/// 使用場景：強調動畫、複雜過渡
const Duration durationSlower = Duration(milliseconds: 500);

/// 延長動畫 - 1000ms
///
/// 使用場景：特殊效果、載入動畫
const Duration durationExtended = Duration(milliseconds: 1000);

/// 骨架屏動畫 - 1500ms
///
/// 使用場景：骨架屏閃爍週期
const Duration durationSkeleton = Duration(milliseconds: 1500);

// ============================================
// 語意化動畫時長 (Semantic Durations)
// ============================================

/// 按鈕回饋動畫
const Duration animationButton = durationFast; // 100ms

/// 圖表動畫
const Duration animationChart = durationMedium; // 300ms

/// 長條圖動畫
const Duration animationBar = durationMedium; // 300ms

/// 頁面轉場動畫
const Duration animationPageTransition = durationSlow; // 350ms

/// 觸發器編輯器動畫
const Duration animationTriggerEditor = durationBase; // 200ms

/// 骨架屏動畫
const Duration animationSkeleton = durationSkeleton; // 1500ms

/// 防抖延遲
const Duration debounceDelay = Duration(milliseconds: 500);

/// 節流延遲
const Duration throttleDelay = durationMedium; // 300ms

/// 觸控延遲
const Duration touchDelay = durationMedium; // 300ms

// ============================================
// 全螢幕模式動畫 (Fullscreen Animations)
// ============================================

/// 控制層淡入淡出動畫
const Duration animationControlFade = durationBase; // 200ms

/// 脈動動畫週期（錄影指示器等）
const Duration animationPulse = durationExtended; // 1000ms

/// 時間戳更新間隔
const Duration intervalTimestamp = Duration(seconds: 1);

// ============================================
// 設備控制動畫 (Device Control Animations)
// ============================================

/// 電源按鈕動畫
const Duration animationPowerButton = durationBase; // 200ms

/// 卡片 hover 動畫
const Duration animationCardHover = durationFast; // 100ms

/// 裝置狀態切換動畫
const Duration animationDeviceState = durationBase; // 200ms

// ============================================
// UI 互動參數 (UI Interaction Values)
// ============================================

/// 卡片按壓縮放比例
///
/// 預設 0.95，按壓卡片時的縮放效果
const double cardPressScale = 0.95;

/// 進度指示器線條寬度
///
/// 預設 2.0，CircularProgressIndicator 的 strokeWidth
const double progressIndicatorStrokeWidth = 2.0;

// ============================================
// 骨架屏動畫參數 (Skeleton Animation Values)
// ============================================

/// 骨架屏動畫起始位置
///
/// 預設 -2.0，用於 Shimmer 動畫的 Tween 起始值
const double skeletonAnimationBegin = -2.0;

/// 骨架屏動畫結束位置
///
/// 預設 2.0，用於 Shimmer 動畫的 Tween 結束值
const double skeletonAnimationEnd = 2.0;
