/// 骨架屏設計 Token
///
/// 定義骨架屏（Skeleton Screen）相關的標準化常數
///
/// 用於載入狀態的佔位顯示
///
/// 範例：
/// ```dart
/// Container(
///   width: skeletonTitleWidth,
///   height: skeletonTextLarge,
///   decoration: BoxDecoration(
///     borderRadius: BorderRadius.circular(skeletonRadius),
///   ),
/// )
/// ```
library;

import 'animation_tokens.dart';
import 'radius_tokens.dart';

// ============================================
// 骨架屏文字高度 (Skeleton Text Heights)
// ============================================

/// 大型文字骨架高度 - 24px
///
/// 使用場景：標題文字佔位
const double skeletonTextLarge = 24.0;

/// 中型文字骨架高度 - 18px
///
/// 使用場景：副標題文字佔位
const double skeletonTextMedium = 18.0;

/// 小型文字骨架高度 - 16px
///
/// 使用場景：一般文字佔位
const double skeletonTextSmall = 16.0;

/// 超小型文字骨架高度 - 14px
///
/// 使用場景：說明文字佔位
const double skeletonTextExtraSmall = 14.0;

/// 極小型文字骨架高度 - 12px
///
/// 使用場景：標籤、次要文字佔位
const double skeletonTextTiny = 12.0;

// ============================================
// 骨架屏尺寸 (Skeleton Sizes)
// ============================================

/// 標題骨架寬度 - 120px
const double skeletonTitleWidth = 120.0;

/// 副標題骨架寬度 - 180px
const double skeletonSubtitleWidth = 180.0;

/// Chip 骨架寬度 - 80px
const double skeletonChipWidth = 80.0;

/// Chip 骨架高度 - 32px
const double skeletonChipHeight = 32.0;

/// 圖表骨架高度 - 200px
const double skeletonChartHeight = 200.0;

/// 卡片骨架高度 - 120px
const double skeletonCardHeight = 120.0;

/// 統計卡片骨架高度 - 100px
const double skeletonStatsCardHeight = 100.0;

/// 滑桿骨架高度 - 8px
const double skeletonSliderHeight = 8.0;

/// 按鈕骨架寬度 - 100px
const double skeletonButtonWidth = 100.0;

/// 按鈕骨架高度 - 36px
const double skeletonButtonHeight = 36.0;

/// 標籤骨架寬度 - 120px
const double skeletonLabelWidth = 120.0;

/// 標籤骨架高度 - 20px
const double skeletonLabelHeight = 20.0;

/// 圖表佔位尺寸 - 150px
const double skeletonChartPlaceholderSize = 150.0;

/// 狀態指示器骨架尺寸 - 8px
const double skeletonStatusIndicatorSize = 8.0;

/// 小圖示骨架尺寸 - 20px
const double skeletonIconSmall = 20.0;

/// 中型寬度骨架 - 60px
const double skeletonWidthMedium = 60.0;

/// 極小寬度骨架 - 30px
///
/// 使用場景：數值標籤、極短文字佔位
const double skeletonWidthExtraSmall = 30.0;

/// 小型寬度骨架 - 40px
const double skeletonWidthSmall = 40.0;

/// 小中寬度骨架 - 50px
///
/// 使用場景：控制項標籤佔位
const double skeletonWidthSmallMedium = 50.0;

/// 大型寬度骨架 - 100px
const double skeletonWidthLarge = 100.0;

/// 超大寬度骨架 - 150px
const double skeletonWidthExtraLarge = 150.0;

/// 設備標題骨架寬度 - 160px
///
/// 使用場景：設備控制頁面的設備名稱骨架
const double skeletonDeviceTitleWidth = 160.0;

/// 數字骨架高度 - 28px
const double skeletonNumberHeight = 28.0;

/// 圓點骨架尺寸 - 12px
const double skeletonDotSize = 12.0;

/// 日期骨架寬度 - 80px
const double skeletonDateWidth = 80.0;

/// 數值骨架寬度 - 100px
const double skeletonValueWidth = 100.0;

/// 次要文字骨架寬度 - 60px
const double skeletonSubtextWidth = 60.0;

/// 圖例項目骨架寬度 - 60px
const double skeletonLegendItemWidth = 60.0;

/// 開關骨架寬度 - 52px
const double skeletonSwitchWidth = 52.0;

/// 開關骨架高度 - 32px
const double skeletonSwitchHeight = 32.0;

/// 標籤高度 - 24px
const double skeletonTagHeight = 24.0;

/// 設定項寬度（小） - 80px
const double skeletonSettingWidthSmall = 80.0;

/// 設定項寬度（超大） - 200px
const double skeletonSettingWidthExtraLarge = 200.0;

// ============================================
// 骨架屏動畫 (Skeleton Animation)
// ============================================

/// 骨架屏動畫時長
const Duration skeletonAnimationDuration = durationSkeleton; // 1500ms

/// 骨架屏基底色透明度
const double skeletonBaseColorOpacity = 0.1;

/// 骨架屏高亮色透明度
const double skeletonHighlightColorOpacity = 0.2;

// ============================================
// 骨架屏圓角 (使用 radius_tokens)
// ============================================

/// 骨架屏預設圓角
const double skeletonBorderRadius = skeletonRadius; // 8

// ============================================
// 骨架屏項目數量 (Skeleton Item Counts)
// ============================================

/// 自動化列表骨架項目數
const int automationSkeletonItemCount = 4;

/// 房間列表骨架項目數
const int roomSkeletonItemCount = 3;

/// 設備列表骨架項目數
const int deviceSkeletonItemCount = 6;

/// 場景列表骨架項目數
const int sceneSkeletonItemCount = 4;
