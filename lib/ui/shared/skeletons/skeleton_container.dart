/// 骨架屏容器
///
/// 提供統一風格的骨架屏基礎容器元件。
library;

import 'package:flutter/material.dart';

import '../../../config/tokens/color_tokens.dart' as app_colors;
import '../../../config/tokens/ui_tokens.dart';
import 'skeleton_loader.dart';

/// 骨架屏容器
///
/// 建立帶有圓角和背景色的骨架屏矩形區塊。
/// 自動包裝 [SkeletonLoader] 以提供閃爍動畫效果。
///
/// 參數:
/// - [width] 容器寬度,預設為 double.infinity
/// - [height] 容器高度,必要參數
/// - [borderRadius] 圓角半徑,預設 8
/// - [margin] 外邊距,預設無
///
/// 範例:
/// ```dart
/// SkeletonContainer(
///   height: 100,
///   borderRadius: 12,
///   margin: EdgeInsets.all(8),
/// )
/// ```
class SkeletonContainer extends StatelessWidget {
  /// 容器寬度
  final double? width;

  /// 容器高度
  final double height;

  /// 圓角半徑
  final double borderRadius;

  /// 外邊距
  final EdgeInsetsGeometry? margin;

  const SkeletonContainer({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = skeletonRadius,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? app_colors.skeletonDark : app_colors.skeletonLight;

    return SkeletonLoader(
      child: Container(
        width: width ?? double.infinity,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// 骨架屏文字行
///
/// 模擬文字行的骨架屏元件,高度固定為文字行高度。
///
/// 參數:
/// - [width] 文字行寬度,預設為 double.infinity
/// - [height] 文字行高度,預設 14
///
/// 範例:
/// ```dart
/// Column(
///   children: [
///     SkeletonLine(width: 200),
///     SizedBox(height: 8),
///     SkeletonLine(width: 150),
///   ],
/// )
/// ```
class SkeletonLine extends StatelessWidget {
  /// 文字行寬度
  final double? width;

  /// 文字行高度
  final double height;

  const SkeletonLine({
    super.key,
    this.width,
    this.height = skeletonTextExtraSmall,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonContainer(
      width: width,
      height: height,
      borderRadius: radiusSmall,
    );
  }
}

/// 骨架屏圓形
///
/// 模擬頭像或圓形圖示的骨架屏元件。
///
/// 參數:
/// - [size] 圓形直徑,預設 48
///
/// 範例:
/// ```dart
/// Row(
///   children: [
///     SkeletonCircle(size: 56),
///     SizedBox(width: 16),
///     Column(
///       children: [
///         SkeletonLine(width: 120),
///         SizedBox(height: 8),
///         SkeletonLine(width: 80),
///       ],
///     ),
///   ],
/// )
/// ```
class SkeletonCircle extends StatelessWidget {
  /// 圓形直徑
  final double size;

  const SkeletonCircle({super.key, this.size = skeletonCircleSmall});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? app_colors.skeletonDark : app_colors.skeletonLight;

    return SkeletonLoader(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
