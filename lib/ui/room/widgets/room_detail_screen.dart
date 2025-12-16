/// 房間詳情畫面
///
/// 提供房間詳情介面,顯示房間資訊和設備列表
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/responsive/breakpoints.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/error_view.dart';
import '../../shared/responsive_builder.dart';
import '../../shared/section_header.dart';
import '../../shared/skeletons/card_skeleton.dart';
import '../../shared/skeletons/list_skeleton.dart';
import '../../shared/skeletons/skeleton_container.dart';
import '../../shared/skeletons/skeleton_loader.dart';
import '../view_models/room_detail_view_model.dart';
import 'room_device_list.dart';
import 'room_header.dart';

/// 房間詳情畫面
///
/// 顯示單一房間的詳細資訊和設備列表,包含:
/// - 房間標題和統計資訊
/// - 設備列表 (可切換開關)
/// - 支援下拉重新整理
///
/// 參數:
/// - [roomId] 房間 ID
///
/// 支援響應式佈局:
/// - 手機: 單欄列表
/// - 平板/桌面: 較寬的佈局
///
/// 範例:
/// ```dart
/// GoRoute(
///   path: RoutePaths.roomDetail,
///   builder: (context, state) {
///     final roomId = state.pathParameters['roomId']!;
///     return RoomDetailScreen(roomId: roomId);
///   },
/// )
/// ```
class RoomDetailScreen extends ConsumerWidget {
  /// 房間 ID
  final String roomId;

  const RoomDetailScreen({super.key, required this.roomId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomDetailAsync = ref.watch(roomDetailViewModelProvider(roomId));
    final s = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.roomDetailTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: roomDetailAsync.when(
        data: (state) => _RoomDetailContent(
          state: state,
          onToggleDevice: (deviceId) => ref
              .read(roomDetailViewModelProvider(roomId).notifier)
              .toggleDevice(deviceId),
          onRefresh: () =>
              ref.read(roomDetailViewModelProvider(roomId).notifier).refresh(),
        ),
        loading: () => ResponsiveBuilder(
          mobile: (context) => const _RoomDetailSkeletonContent(),
          tablet: (context) =>
              _RoomDetailGridSkeletonContent(crossAxisCount: mobileGridColumns),
          desktop: (context) =>
              _RoomDetailGridSkeletonContent(crossAxisCount: tabletGridColumns),
        ),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(roomDetailViewModelProvider(roomId)),
        ),
      ),
    );
  }
}

/// 房間詳情內容
class _RoomDetailContent extends StatelessWidget {
  final RoomDetailState state;
  final Future<bool> Function(String deviceId) onToggleDevice;
  final Future<void> Function() onRefresh;

  const _RoomDetailContent({
    required this.state,
    required this.onToggleDevice,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobile: (context) => _MobileRoomDetailContent(
        state: state,
        onToggleDevice: onToggleDevice,
        onRefresh: onRefresh,
      ),
      tablet: (context) => _TabletRoomDetailContent(
        state: state,
        onToggleDevice: onToggleDevice,
        onRefresh: onRefresh,
      ),
      desktop: (context) => _DesktopRoomDetailContent(
        state: state,
        onToggleDevice: onToggleDevice,
        onRefresh: onRefresh,
      ),
    );
  }
}

/// 手機版房間詳情內容
class _MobileRoomDetailContent extends StatelessWidget {
  final RoomDetailState state;
  final Future<bool> Function(String deviceId) onToggleDevice;
  final Future<void> Function() onRefresh;

  const _MobileRoomDetailContent({
    required this.state,
    required this.onToggleDevice,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        slivers: [
          // 房間標題
          SliverPadding(
            padding: const EdgeInsets.all(spacingBase),
            sliver: SliverToBoxAdapter(
              child: RoomHeader(
                room: state.room,
                activeCount: state.activeDeviceCount,
                offlineCount: state.offlineDeviceCount,
              ),
            ),
          ),

          // 設備列表標題
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: spacingBase),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: AppLocalizations.of(context).roomDevices,
                subtitle: AppLocalizations.of(
                  context,
                ).roomDeviceCountPlural(state.devices.length),
                padding: EdgeInsets.zero,
              ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(top: spacingSmall)),

          // 設備列表
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: spacingBase),
            sliver: SliverToBoxAdapter(
              child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: RoomDeviceList(
                  devices: state.devices,
                  onToggleDevice: onToggleDevice,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                ),
              ),
            ),
          ),

          // 底部間距
          const SliverPadding(
            padding: EdgeInsets.only(bottom: spacingExtraLarge),
          ),
        ],
      ),
    );
  }
}

/// 平板版房間詳情內容
class _TabletRoomDetailContent extends StatelessWidget {
  final RoomDetailState state;
  final Future<bool> Function(String deviceId) onToggleDevice;
  final Future<void> Function() onRefresh;

  const _TabletRoomDetailContent({
    required this.state,
    required this.onToggleDevice,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(spacingExtraLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 房間標題
            RoomHeader(
              room: state.room,
              activeCount: state.activeDeviceCount,
              offlineCount: state.offlineDeviceCount,
            ),
            const SizedBox(height: spacing2xl),

            // 設備列表標題
            SectionHeader(
              title: AppLocalizations.of(context).roomDevices,
              subtitle: AppLocalizations.of(
                context,
              ).roomDeviceCountPlural(state.devices.length),
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: spacingBase),

            // 設備列表
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: RoomDeviceList(
                devices: state.devices,
                onToggleDevice: onToggleDevice,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 桌面版房間詳情內容
class _DesktopRoomDetailContent extends StatelessWidget {
  final RoomDetailState state;
  final Future<bool> Function(String deviceId) onToggleDevice;
  final Future<void> Function() onRefresh;

  const _DesktopRoomDetailContent({
    required this.state,
    required this.onToggleDevice,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(spacing2xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 左側: 房間資訊
          SizedBox(
            width: roomDetailPanelWidth,
            child: RoomHeader(
              room: state.room,
              activeCount: state.activeDeviceCount,
              offlineCount: state.offlineDeviceCount,
            ),
          ),
          const SizedBox(width: spacing2xl),

          // 右側: 設備列表
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SectionHeader(
                        title: s.roomDevices,
                        subtitle: s.roomDeviceCountPlural(state.devices.length),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () => onRefresh(),
                      tooltip: s.analyticsRefresh,
                    ),
                  ],
                ),
                const SizedBox(height: spacingBase),
                Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: RoomDeviceList(
                    devices: state.devices,
                    onToggleDevice: onToggleDevice,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 手機版房間詳情骨架屏
class _RoomDetailSkeletonContent extends StatelessWidget {
  const _RoomDetailSkeletonContent();

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 房間標題骨架
            Row(
              children: [
                const SkeletonCircle(size: skeletonCircleMedium),
                const SizedBox(width: spacingBase),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLine(
                        width: skeletonWidthExtraLarge,
                        height: skeletonTextMedium,
                      ),
                      const SizedBox(height: spacingSmall),
                      SkeletonLine(
                        width: skeletonWidthLarge,
                        height: skeletonTextExtraSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: spacingExtraLarge),

            // 統計卡片骨架
            Row(
              children: List.generate(
                3,
                (index) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index < 2 ? spacingSmall : 0,
                    ),
                    child: const SkeletonContainer(
                      height: skeletonStatsCardHeight,
                      borderRadius: radiusLarge,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: spacingExtraLarge),

            // 設備列表標題骨架
            SkeletonLine(width: skeletonWidthLarge, height: skeletonTextSmall),
            const SizedBox(height: spacingBase),

            // 設備列表骨架
            const ListSkeleton(
              itemCount: 5,
              hasLeading: true,
              hasTrailing: true,
              hasSubtitle: true,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
            ),
          ],
        ),
      ),
    );
  }
}

/// 平板/桌面版房間詳情網格骨架屏
class _RoomDetailGridSkeletonContent extends StatelessWidget {
  final int crossAxisCount;

  const _RoomDetailGridSkeletonContent({required this.crossAxisCount});

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(spacingExtraLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 房間標題骨架
            Row(
              children: [
                const SkeletonCircle(size: skeletonCircleMedium),
                const SizedBox(width: spacingBase),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLine(
                        width: skeletonWidthExtraLarge,
                        height: skeletonTextMedium,
                      ),
                      const SizedBox(height: spacingSmall),
                      SkeletonLine(
                        width: skeletonWidthLarge,
                        height: skeletonTextExtraSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: spacing2xl),

            // 統計卡片骨架
            Row(
              children: List.generate(
                3,
                (index) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index < 2 ? spacingBase : 0,
                    ),
                    child: const SkeletonContainer(
                      height: skeletonStatsCardHeight,
                      borderRadius: radiusLarge,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: spacing2xl),

            // 設備列表標題骨架
            SkeletonLine(width: skeletonWidthLarge, height: skeletonTextSmall),
            const SizedBox(height: spacingBase),

            // 設備網格骨架
            GridSkeleton(
              crossAxisCount: crossAxisCount,
              itemCount: 6,
              childAspectRatio: deviceCardAspectRatio,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (_, _) => const DeviceCardSkeleton(),
            ),
          ],
        ),
      ),
    );
  }
}
