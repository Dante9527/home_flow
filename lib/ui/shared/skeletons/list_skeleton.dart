/// 列表骨架屏
///
/// 提供列表載入狀態的骨架屏元件
library;

import 'package:flutter/material.dart';

import '../../../config/tokens/ui_tokens.dart';
import 'skeleton_container.dart';
import 'skeleton_loader.dart';

/// 列表項骨架屏
///
/// 模擬 ListTile 的骨架屏元件。
///
/// 參數:
/// - [hasLeading] 是否顯示前導圖示骨架，預設為 true
/// - [hasTrailing] 是否顯示尾隨元件骨架，預設為 false
/// - [hasSubtitle] 是否顯示副標題骨架，預設為 true
/// - [leadingSize] 前導圖示大小，預設為 40
///
/// 範例:
/// ```dart
/// ListView.builder(
///   itemCount: 5,
///   itemBuilder: (context, index) => const ListItemSkeleton(),
/// )
/// ```
class ListItemSkeleton extends StatelessWidget {
  /// 是否顯示前導圖示骨架
  final bool hasLeading;

  /// 是否顯示尾隨元件骨架
  final bool hasTrailing;

  /// 是否顯示副標題骨架
  final bool hasSubtitle;

  /// 前導圖示大小
  final double leadingSize;

  const ListItemSkeleton({
    super.key,
    this.hasLeading = true,
    this.hasTrailing = false,
    this.hasSubtitle = true,
    this.leadingSize = icon2xl,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: spacingBase,
          vertical: spacingMedium,
        ),
        child: Row(
          children: [
            // 前導圖示
            if (hasLeading) ...[
              SkeletonContainer(
                width: leadingSize,
                height: leadingSize,
                borderRadius: leadingSize / 2,
              ),
              const SizedBox(width: spacingBase),
            ],
            // 標題和副標題
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonContainer(
                    width: skeletonWidthExtraLarge,
                    height: skeletonTextSmall,
                    borderRadius: radiusSmall,
                  ),
                  if (hasSubtitle) ...[
                    const SizedBox(height: spacingSmall),
                    SkeletonContainer(
                      width: skeletonWidthLarge,
                      height: skeletonTextTiny,
                      borderRadius: radiusSmall,
                    ),
                  ],
                ],
              ),
            ),
            // 尾隨元件
            if (hasTrailing) ...[
              const SizedBox(width: spacingBase),
              SkeletonContainer(
                width: iconLarge,
                height: iconLarge,
                borderRadius: radiusSmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 列表骨架屏
///
/// 顯示多個列表項骨架的元件。
///
/// 參數:
/// - [itemCount] 列表項數量，預設為 5
/// - [hasLeading] 是否顯示前導圖示骨架
/// - [hasTrailing] 是否顯示尾隨元件骨架
/// - [hasSubtitle] 是否顯示副標題骨架
/// - [shrinkWrap] 是否收縮包裝
/// - [physics] 滾動物理特性
///
/// 範例:
/// ```dart
/// asyncValue.when(
///   data: (items) => ItemList(items: items),
///   loading: () => const ListSkeleton(itemCount: 10),
///   error: (e, st) => ErrorView(message: e.toString()),
/// )
/// ```
class ListSkeleton extends StatelessWidget {
  /// 列表項數量
  final int itemCount;

  /// 是否顯示前導圖示骨架
  final bool hasLeading;

  /// 是否顯示尾隨元件骨架
  final bool hasTrailing;

  /// 是否顯示副標題骨架
  final bool hasSubtitle;

  /// 是否收縮包裝
  final bool shrinkWrap;

  /// 滾動物理特性
  final ScrollPhysics? physics;

  const ListSkeleton({
    super.key,
    this.itemCount = 5,
    this.hasLeading = true,
    this.hasTrailing = false,
    this.hasSubtitle = true,
    this.shrinkWrap = false,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: itemCount,
      separatorBuilder: (context, index) =>
          const Divider(height: dividerHeightThin),
      itemBuilder: (context, index) => ListItemSkeleton(
        hasLeading: hasLeading,
        hasTrailing: hasTrailing,
        hasSubtitle: hasSubtitle,
      ),
    );
  }
}

/// 網格骨架屏
///
/// 顯示網格佈局的骨架屏元件，適用於卡片網格載入狀態。
///
/// 參數:
/// - [crossAxisCount] 網格列數，預設為 2
/// - [itemCount] 項目數量，預設為 6
/// - [childAspectRatio] 子項寬高比，預設為 1.0
/// - [mainAxisSpacing] 主軸間距，預設為 spacingBase
/// - [crossAxisSpacing] 交叉軸間距，預設為 spacingBase
/// - [padding] 外邊距
/// - [shrinkWrap] 是否收縮包裝，預設為 false
/// - [physics] 滾動物理特性
/// - [itemBuilder] 項目建構器，預設為 CardSkeleton
///
/// 範例:
/// ```dart
/// asyncValue.when(
///   data: (items) => GridView.builder(...),
///   loading: () => const GridSkeleton(
///     crossAxisCount: 2,
///     itemCount: 6,
///     childAspectRatio: 1.2,
///   ),
///   error: (e, st) => ErrorView(message: e.toString()),
/// )
/// ```
class GridSkeleton extends StatelessWidget {
  /// 網格列數
  final int crossAxisCount;

  /// 項目數量
  final int itemCount;

  /// 子項寬高比
  final double childAspectRatio;

  /// 主軸間距
  final double mainAxisSpacing;

  /// 交叉軸間距
  final double crossAxisSpacing;

  /// 外邊距
  final EdgeInsetsGeometry? padding;

  /// 是否收縮包裝
  final bool shrinkWrap;

  /// 滾動物理特性
  final ScrollPhysics? physics;

  /// 項目建構器
  final Widget Function(BuildContext context, int index)? itemBuilder;

  const GridSkeleton({
    super.key,
    this.crossAxisCount = 2,
    this.itemCount = 6,
    this.childAspectRatio = 1.0,
    this.mainAxisSpacing = spacingBase,
    this.crossAxisSpacing = spacingBase,
    this.padding,
    this.shrinkWrap = false,
    this.physics,
    this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: padding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: mainAxisSpacing,
        crossAxisSpacing: crossAxisSpacing,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: itemCount,
      itemBuilder: itemBuilder ?? (context, index) => const _DefaultGridItem(),
    );
  }
}

/// 預設網格項目骨架
class _DefaultGridItem extends StatelessWidget {
  const _DefaultGridItem();

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: SkeletonContainer(
        height: double.infinity,
        borderRadius: radiusLarge,
      ),
    );
  }
}
