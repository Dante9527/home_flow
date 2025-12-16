/// 圖表骨架屏
///
/// 提供圖表載入狀態的骨架屏元件。
library;

import 'package:flutter/material.dart';

import '../../../config/tokens/color_tokens.dart' as app_colors;
import '../../../config/tokens/ui_tokens.dart';
import 'skeleton_container.dart';
import 'skeleton_loader.dart';

/// 折線圖骨架屏
///
/// 模擬折線圖的骨架屏元件。
///
/// 參數:
/// - [height] 圖表高度，預設為 200
/// - [showTitle] 是否顯示標題骨架，預設為 true
/// - [showLegend] 是否顯示圖例骨架，預設為 false
///
/// 範例:
/// ```dart
/// asyncValue.when(
///   data: (data) => LineChartWidget(data: data),
///   loading: () => const LineChartSkeleton(),
///   error: (e, st) => ErrorView(message: e.toString()),
/// )
/// ```
class LineChartSkeleton extends StatelessWidget {
  /// 圖表高度
  final double height;

  /// 是否顯示標題骨架
  final bool showTitle;

  /// 是否顯示圖例骨架
  final bool showLegend;

  const LineChartSkeleton({
    super.key,
    this.height = skeletonChartHeight,
    this.showTitle = true,
    this.showLegend = false,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 標題
          if (showTitle) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: spacingBase),
              child: SkeletonContainer(
                width: skeletonTitleWidth,
                height: skeletonLabelHeight,
                borderRadius: radiusSmall,
              ),
            ),
            const SizedBox(height: spacingBase),
          ],
          // 圖表區域
          SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: spacingBase),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Y 軸標籤
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(
                      5,
                      (index) => SkeletonContainer(
                        width: skeletonWidthSmall - 10,
                        height: skeletonTextTiny,
                        borderRadius: radiusSmall,
                      ),
                    ),
                  ),
                  const SizedBox(width: spacingSmall),
                  // 圖表主體
                  Expanded(
                    child: Column(
                      children: [
                        // 折線區域（模擬波浪形狀）
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(radiusMedium),
                            child: CustomPaint(
                              painter: _LineChartSkeletonPainter(
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? app_colors.skeletonDark
                                    : app_colors.skeletonLight,
                              ),
                              size: Size.infinite,
                            ),
                          ),
                        ),
                        const SizedBox(height: spacingSmall),
                        // X 軸標籤
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(
                            6,
                            (index) => SkeletonContainer(
                              width: skeletonIconSmall + 4,
                              height: skeletonTextTiny,
                              borderRadius: radiusSmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 圖例
          if (showLegend) ...[
            const SizedBox(height: spacingBase),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: spacingBase),
              child: Row(
                children: [
                  SkeletonContainer(
                    width: skeletonTextTiny,
                    height: skeletonTextTiny,
                    borderRadius: legendColorRadius,
                  ),
                  const SizedBox(width: spacingSmall),
                  SkeletonContainer(
                    width: skeletonLegendItemWidth,
                    height: skeletonTextTiny,
                    borderRadius: radiusSmall,
                  ),
                  const SizedBox(width: spacingExtraLarge),
                  SkeletonContainer(
                    width: skeletonTextTiny,
                    height: skeletonTextTiny,
                    borderRadius: legendColorRadius,
                  ),
                  const SizedBox(width: spacingSmall),
                  SkeletonContainer(
                    width: skeletonLegendItemWidth,
                    height: skeletonTextTiny,
                    borderRadius: radiusSmall,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 長條圖骨架屏
///
/// 模擬長條圖的骨架屏元件。
///
/// 參數:
/// - [height] 圖表高度，預設為 200
/// - [barCount] 長條數量，預設為 7
/// - [showTitle] 是否顯示標題骨架，預設為 true
///
/// 範例:
/// ```dart
/// const BarChartSkeleton(barCount: 7)
/// ```
class BarChartSkeleton extends StatelessWidget {
  /// 圖表高度
  final double height;

  /// 長條數量
  final int barCount;

  /// 是否顯示標題骨架
  final bool showTitle;

  const BarChartSkeleton({
    super.key,
    this.height = skeletonChartHeight,
    this.barCount = 7,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    // 模擬不同高度的長條
    final barHeights = [0.6, 0.8, 0.5, 0.9, 0.7, 0.4, 0.75];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = isDark
        ? app_colors.skeletonDark
        : app_colors.skeletonLight;

    return SkeletonLoader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 標題
          if (showTitle) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: spacingBase),
              child: SkeletonContainer(
                width: skeletonTitleWidth,
                height: skeletonLabelHeight,
                borderRadius: radiusSmall,
              ),
            ),
            const SizedBox(height: spacingBase),
          ],
          // 圖表區域
          SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: spacingBase),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Y 軸標籤
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(
                      5,
                      (index) => SkeletonContainer(
                        width: skeletonWidthSmall - 10,
                        height: skeletonTextTiny,
                        borderRadius: radiusSmall,
                      ),
                    ),
                  ),
                  const SizedBox(width: spacingSmall),
                  // 長條區域
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(barCount, (index) {
                              final heightRatio =
                                  barHeights[index % barHeights.length];
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: FractionallySizedBox(
                                    heightFactor: heightRatio,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: barColor,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(barRadius),
                                          topRight: Radius.circular(barRadius),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: spacingSmall),
                        // X 軸標籤
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: List.generate(
                            barCount,
                            (index) => SkeletonContainer(
                              width: skeletonIconSmall,
                              height: skeletonTextTiny,
                              borderRadius: radiusSmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 圓餅圖骨架屏
///
/// 模擬圓餅圖的骨架屏元件。
///
/// 參數:
/// - [size] 圓餅圖大小，預設為 150
/// - [showTitle] 是否顯示標題骨架，預設為 true
/// - [showLegend] 是否顯示圖例骨架，預設為 true
/// - [legendItemCount] 圖例項目數量，預設為 4
///
/// 範例:
/// ```dart
/// const PieChartSkeleton(legendItemCount: 5)
/// ```
class PieChartSkeleton extends StatelessWidget {
  /// 圓餅圖大小
  final double size;

  /// 是否顯示標題骨架
  final bool showTitle;

  /// 是否顯示圖例骨架
  final bool showLegend;

  /// 圖例項目數量
  final int legendItemCount;

  const PieChartSkeleton({
    super.key,
    this.size = skeletonChartPlaceholderSize,
    this.showTitle = true,
    this.showLegend = true,
    this.legendItemCount = 4,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: Column(
        children: [
          // 標題
          if (showTitle) ...[
            SkeletonContainer(
              width: skeletonTitleWidth,
              height: skeletonLabelHeight,
              borderRadius: radiusSmall,
            ),
            const SizedBox(height: spacingBase),
          ],
          // 圓餅圖
          SkeletonContainer(width: size, height: size, borderRadius: size / 2),
          // 圖例
          if (showLegend) ...[
            const SizedBox(height: spacingBase),
            Wrap(
              spacing: spacingBase,
              runSpacing: spacingSmall,
              alignment: WrapAlignment.center,
              children: List.generate(
                legendItemCount,
                (index) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SkeletonContainer(
                      width: skeletonTextTiny,
                      height: skeletonTextTiny,
                      borderRadius: legendColorRadius,
                    ),
                    const SizedBox(width: spacingSmall),
                    SkeletonContainer(
                      width: skeletonLegendItemWidth - 10,
                      height: skeletonTextTiny,
                      borderRadius: radiusSmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 折線圖骨架繪製器
class _LineChartSkeletonPainter extends CustomPainter {
  final Color color;

  _LineChartSkeletonPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();

    // 繪製模擬的折線區域
    path.moveTo(0, size.height);
    path.lineTo(0, size.height * 0.6);
    path.quadraticBezierTo(
      size.width * 0.15,
      size.height * 0.4,
      size.width * 0.3,
      size.height * 0.5,
    );
    path.quadraticBezierTo(
      size.width * 0.45,
      size.height * 0.6,
      size.width * 0.55,
      size.height * 0.3,
    );
    path.quadraticBezierTo(
      size.width * 0.7,
      size.height * 0.1,
      size.width * 0.85,
      size.height * 0.4,
    );
    path.lineTo(size.width, size.height * 0.35);
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
