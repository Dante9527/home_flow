/// 卡片骨架屏
///
/// 提供卡片風格的骨架屏元件,用於列表項和網格項的載入狀態
library;

import 'package:flutter/material.dart';

import '../../../config/tokens/color_tokens.dart' as app_colors;
import '../../../config/tokens/ui_tokens.dart';
import 'skeleton_container.dart';
import 'skeleton_loader.dart';

/// 卡片骨架屏
///
/// 模擬卡片內容的骨架屏元件,包含標題、副標題和圖示佔位
///
/// 參數:
/// - [width] 卡片寬度,預設為 double.infinity
/// - [height] 卡片高度,預設 120
/// - [borderRadius] 圓角半徑,預設 12
/// - [padding] 內邊距,預設 EdgeInsets.all(16)
///
/// 範例:
/// ```dart
/// GridView.builder(
///   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
///     crossAxisCount: 2,
///   ),
///   itemBuilder: (context, index) => CardSkeleton(),
///   itemCount: 6,
/// )
/// ```
class CardSkeleton extends StatelessWidget {
  /// 卡片寬度
  final double? width;

  /// 卡片高度
  final double height;

  /// 圓角半徑
  final double borderRadius;

  /// 內邊距
  final EdgeInsetsGeometry padding;

  const CardSkeleton({
    super.key,
    this.width,
    this.height = skeletonCardHeight,
    this.borderRadius = cardRadius,
    this.padding = const EdgeInsets.all(spacingBase),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? app_colors.darkCard : app_colors.lightCard;

    return SkeletonLoader(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: app_colors.shadow.withValues(alpha: opacityMediumLight),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 標題骨架
            const SkeletonLine(
              width: skeletonTitleWidth,
              height: skeletonTextMedium,
            ),
            const SizedBox(height: spacingMedium),
            // 副標題骨架
            const SkeletonLine(height: skeletonTextExtraSmall),
            const SizedBox(height: spacingSmall),
            // 第三行骨架
            const SkeletonLine(
              width: skeletonChipWidth,
              height: skeletonTextExtraSmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// 設備卡片骨架屏
///
/// 專為設備卡片設計的骨架屏元件,包含圖示、名稱和狀態指示器。
///
/// 範例:
/// ```dart
/// GridView.builder(
///   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
///     crossAxisCount: 2,
///     childAspectRatio: 1.2,
///   ),
///   itemBuilder: (context, index) => DeviceCardSkeleton(),
///   itemCount: 6,
/// )
/// ```
class DeviceCardSkeleton extends StatelessWidget {
  const DeviceCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? app_colors.darkCard : app_colors.lightCard;

    return SkeletonLoader(
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(radiusExtraLarge),
          boxShadow: [
            BoxShadow(
              color: app_colors.shadow.withValues(alpha: opacityMediumLight),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 圖示和狀態
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SkeletonCircle(size: skeletonCircleSmall),
                SkeletonContainer(
                  width: skeletonWidthSmall,
                  height: skeletonTagHeight,
                  borderRadius: cardRadius,
                ),
              ],
            ),
            const Spacer(),
            // 設備名稱
            const SkeletonLine(
              width: skeletonWidthLarge,
              height: skeletonTextSmall,
            ),
            const SizedBox(height: spacingSmall),
            // 設備狀態
            const SkeletonLine(
              width: skeletonWidthMedium,
              height: skeletonTextExtraSmall,
            ),
          ],
        ),
      ),
    );
  }
}
