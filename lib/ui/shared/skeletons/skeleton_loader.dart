/// 骨架屏動畫載入器
///
/// 提供閃爍動畫效果的骨架屏元件,用於載入狀態的優雅顯示。
library;

import 'package:flutter/material.dart';

import '../../../config/tokens/color_tokens.dart' as app_colors;
import '../../../config/tokens/ui_tokens.dart';

/// 骨架屏載入器
///
/// 為子元件添加閃爍動畫效果,模擬載入中的視覺效果
/// 使用 [LinearGradient] 和 [ShaderMask] 實現平滑的閃爍動畫
///
/// 參數:
/// - [child] 需要添加動畫效果的子元件
/// - [duration] 動畫週期時長,預設 1500 毫秒
/// - [baseColor] 基礎顏色,預設根據主題自動選擇
/// - [highlightColor] 高亮顏色,預設根據主題自動選擇
///
/// 範例:
/// ```dart
/// SkeletonLoader(
///   child: Container(
///     width: 200,
///     height: 100,
///     decoration: BoxDecoration(
///       color: Colors.white,
///       borderRadius: BorderRadius.circular(8),
///     ),
///   ),
/// )
/// ```
class SkeletonLoader extends StatefulWidget {
  /// 需要添加動畫效果的子元件
  final Widget child;

  /// 動畫週期時長
  final Duration duration;

  /// 基礎顏色
  final Color? baseColor;

  /// 高亮顏色
  final Color? highlightColor;

  const SkeletonLoader({
    super.key,
    required this.child,
    this.duration = animationSkeleton,
    this.baseColor,
    this.highlightColor,
  });

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this)
      ..repeat();

    _animation =
        Tween<double>(
          begin: skeletonAnimationBegin,
          end: skeletonAnimationEnd,
        ).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        widget.baseColor ??
        (isDark ? app_colors.darkCard : app_colors.lightDivider);
    final highlightColor =
        widget.highlightColor ??
        (isDark ? app_colors.darkDivider : app_colors.brightnessBright);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(_animation.value - 1, 0),
              end: Alignment(_animation.value + 1, 0),
              colors: [baseColor, highlightColor, baseColor],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: widget.child,
        );
      },
    );
  }
}
