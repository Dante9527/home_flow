/// UI Design Token 系統
///
/// 統一匯出所有 Design Token，提供單一入口點
///
/// 範例：
/// ```dart
/// import 'package:home_flow/config/tokens/ui_tokens.dart';
///
/// Container(
///   padding: EdgeInsets.all(spacingBase),
///   decoration: BoxDecoration(
///     borderRadius: BorderRadius.circular(cardRadius),
///   ),
/// )
/// ```
///
/// Token 類別：
/// - **Spacing**: 間距常數（spacingSmall, spacingBase, spacingLarge...）
/// - **Radius**: 圓角常數（radiusMedium, cardRadius, dialogRadius...）
/// - **Icon**: 圖示尺寸常數（iconSmall, iconLarge, iconCard...）
/// - **Animation**: 動畫時長常數（durationFast, durationMedium...）
/// - **Elevation**: 陰影常數（elevationLow, cardElevation...）
/// - **Skeleton**: 骨架屏常數（skeletonTextLarge, skeletonTitleWidth...）
/// - **Size**: 元件尺寸常數（listItemHeight, appBarHeight, switchWidth...）
/// - **Border**: 邊框寬度常數（borderWidthThin, borderWidthMedium...）
/// - **Color**: 顏色常數（fullscreenBackground, opacityMedium...）
library;

export 'animation_tokens.dart';
export 'border_tokens.dart';
export 'color_tokens.dart';
export 'elevation_tokens.dart';
export 'icon_tokens.dart';
export 'radius_tokens.dart';
export 'size_tokens.dart';
export 'skeleton_tokens.dart';
export 'spacing_tokens.dart';
export 'typography_tokens.dart';
