/// 首頁畫面
///
/// 提供智慧家居首頁介面,顯示房間列表和設備狀態摘要。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/responsive/breakpoints.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';
import '../../shared/adaptive_scaffold.dart';
import '../../shared/error_view.dart';
import '../../shared/responsive_builder.dart';
import '../../shared/skeletons/card_skeleton.dart';
import '../../shared/skeletons/list_skeleton.dart';
import '../../shared/skeletons/skeleton_container.dart';
import '../../shared/skeletons/skeleton_loader.dart';
import '../view_models/greeting_provider.dart';
import '../view_models/home_view_model.dart';
import 'device_status_summary.dart';
import 'room_card.dart';

/// 首頁畫面
///
/// 顯示智慧家居的主頁面,包含:
/// - 歡迎標題
/// - 設備狀態摘要
/// - 房間列表
///
/// 支援響應式佈局:
/// - 手機: 單欄列表
/// - 平板: 雙欄網格
/// - 桌面: 多欄網格
///
/// 範例:
/// ```dart
/// GoRoute(
///   path: RoutePaths.home,
///   builder: (context, state) => const HomeScreen(),
/// )
/// ```
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeViewModelProvider);

    return AdaptiveScaffold(
      currentPath: RoutePaths.home,
      child: homeAsync.when(
        data: (state) => _HomeContent(state: state),
        loading: () => ResponsiveBuilder(
          mobile: (context) => const _HomeSkeletonContent(),
          tablet: (context) =>
              _HomeGridSkeletonContent(crossAxisCount: mobileGridColumns),
          desktop: (context) =>
              _HomeGridSkeletonContent(crossAxisCount: tabletGridColumns),
        ),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(homeViewModelProvider),
        ),
      ),
    );
  }
}

/// 首頁內容
class _HomeContent extends ConsumerWidget {
  final HomeState state;

  const _HomeContent({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ResponsiveBuilder(
      mobile: (context) => _MobileHomeContent(state: state),
      tablet: (context) => _TabletHomeContent(state: state),
      desktop: (context) => _DesktopHomeContent(state: state),
    );
  }
}

/// 手機版首頁內容
class _MobileHomeContent extends StatelessWidget {
  final HomeState state;

  const _MobileHomeContent({required this.state});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        // 觸發重新整理
        // 這裡需要透過 ProviderScope 取得 ref
      },
      child: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            floating: true,
            title: Text(appName),
            actions: [
              IconButton(
                icon: const Icon(Icons.account_circle),
                onPressed: () => context.push(RoutePaths.settings),
              ),
            ],
          ),

          // 內容
          SliverPadding(
            padding: const EdgeInsets.all(spacingBase),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 歡迎標題
                const _WelcomeHeader(),
                const SizedBox(height: spacingExtraLarge),

                // 設備狀態摘要
                DeviceStatusSummary(
                  totalCount: state.totalDeviceCount,
                  onlineCount: state.onlineDeviceCount,
                  activeCount: state.activeDeviceCount,
                ),
                const SizedBox(height: spacingExtraLarge),

                // 房間標題
                _SectionTitle(
                  title: AppLocalizations.of(context).homeRoomsTitle,
                  count: state.rooms.length,
                ),
                const SizedBox(height: spacingMedium),
              ]),
            ),
          ),

          // 房間列表
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: spacingBase),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final room = state.rooms[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: spacingMedium),
                  child: RoomListTile(
                    room: room,
                    onTap: () =>
                        context.push(RoutePaths.roomDetailWithId(room.id)),
                  ),
                );
              }, childCount: state.rooms.length),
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

/// 平板版首頁內容
class _TabletHomeContent extends StatelessWidget {
  final HomeState state;

  const _TabletHomeContent({required this.state});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // App Bar
        SliverAppBar(
          floating: true,
          title: Text(appName),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.account_circle),
              onPressed: () => context.push(RoutePaths.settings),
            ),
          ],
        ),

        // 內容
        SliverPadding(
          padding: const EdgeInsets.all(spacingExtraLarge),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // 歡迎標題
              const _WelcomeHeader(),
              const SizedBox(height: spacing2xl),

              // 設備狀態摘要
              DeviceStatusSummary(
                totalCount: state.totalDeviceCount,
                onlineCount: state.onlineDeviceCount,
                activeCount: state.activeDeviceCount,
              ),
              const SizedBox(height: spacing2xl),

              // 房間標題
              _SectionTitle(
                title: AppLocalizations.of(context).homeRoomsTitle,
                count: state.rooms.length,
              ),
              const SizedBox(height: spacingBase),
            ]),
          ),
        ),

        // 房間網格
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: spacingExtraLarge),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: mobileGridColumns,
              mainAxisSpacing: spacingBase,
              crossAxisSpacing: spacingBase,
              childAspectRatio: roomCardAspectRatio,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final room = state.rooms[index];
              return RoomCard(
                room: room,
                onTap: () => context.push(RoutePaths.roomDetailWithId(room.id)),
              );
            }, childCount: state.rooms.length),
          ),
        ),

        // 底部間距
        const SliverPadding(padding: EdgeInsets.only(bottom: spacing2xl)),
      ],
    );
  }
}

/// 桌面版首頁內容
class _DesktopHomeContent extends StatelessWidget {
  final HomeState state;

  const _DesktopHomeContent({required this.state});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // App Bar
        SliverAppBar(
          floating: true,
          title: const _WelcomeHeader(),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.account_circle),
              onPressed: () => context.push(RoutePaths.settings),
            ),
          ],
        ),

        // 內容
        SliverPadding(
          padding: const EdgeInsets.all(spacing2xl),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // 設備狀態摘要
              DeviceStatusSummary(
                totalCount: state.totalDeviceCount,
                onlineCount: state.onlineDeviceCount,
                activeCount: state.activeDeviceCount,
              ),
              const SizedBox(height: spacing2xl),

              // 房間標題
              _SectionTitle(
                title: AppLocalizations.of(context).homeRoomsTitle,
                count: state.rooms.length,
              ),
              const SizedBox(height: spacingBase),
            ]),
          ),
        ),

        // 房間網格
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: spacing2xl),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: tabletGridColumns,
              mainAxisSpacing: spacingBase,
              crossAxisSpacing: spacingBase,
              childAspectRatio: roomCardAspectRatio,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final room = state.rooms[index];
              return RoomCard(
                room: room,
                onTap: () => context.push(RoutePaths.roomDetailWithId(room.id)),
              );
            }, childCount: state.rooms.length),
          ),
        ),

        // 底部間距
        const SliverPadding(padding: EdgeInsets.only(bottom: spacing2xl)),
      ],
    );
  }
}

/// 歡迎標題
class _WelcomeHeader extends ConsumerWidget {
  const _WelcomeHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final greetingType = ref.watch(greetingProvider);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greetingType.localize(context),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: fontWeightBold,
          ),
        ),
        const SizedBox(height: spacingExtraSmall),
        Text(
          AppLocalizations.of(context).homeWelcomeMessage,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// 區段標題
class _SectionTitle extends StatelessWidget {
  final String title;
  final int? count;

  const _SectionTitle({required this.title, this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: fontWeightSemiBold,
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: spacingSmall),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: spacingSmall,
              vertical: spacingTiny,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(radiusLarge),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: fontWeightSemiBold,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// 手機版首頁骨架屏
class _HomeSkeletonContent extends StatelessWidget {
  const _HomeSkeletonContent();

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: CustomScrollView(
        slivers: [
          // App Bar 佔位
          const SliverAppBar(floating: true, title: SizedBox.shrink()),

          // 內容
          SliverPadding(
            padding: const EdgeInsets.all(spacingBase),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 歡迎標題骨架
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(
                      width: skeletonWidthExtraLarge,
                      height: skeletonTextLarge,
                    ),
                    const SizedBox(height: spacingSmall),
                    SkeletonLine(
                      width: skeletonSubtitleWidth,
                      height: skeletonTextExtraSmall,
                    ),
                  ],
                ),
                const SizedBox(height: spacingExtraLarge),

                // 狀態摘要骨架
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

                // 房間標題骨架
                SkeletonLine(
                  width: skeletonWidthLarge,
                  height: skeletonTextSmall,
                ),
                const SizedBox(height: spacingMedium),
              ]),
            ),
          ),

          // 房間列表骨架
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: spacingBase),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: spacingMedium),
                  child: ListItemSkeleton(
                    hasLeading: true,
                    hasTrailing: false,
                    hasSubtitle: true,
                  ),
                ),
                childCount: 5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 平板/桌面版首頁網格骨架屏
class _HomeGridSkeletonContent extends StatelessWidget {
  final int crossAxisCount;

  const _HomeGridSkeletonContent({required this.crossAxisCount});

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      child: CustomScrollView(
        slivers: [
          // App Bar 佔位
          const SliverAppBar(floating: true, title: SizedBox.shrink()),

          // 內容
          SliverPadding(
            padding: const EdgeInsets.all(spacingExtraLarge),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 歡迎標題骨架
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(
                      width: skeletonWidthExtraLarge,
                      height: skeletonTextLarge,
                    ),
                    const SizedBox(height: spacingSmall),
                    SkeletonLine(
                      width: skeletonSubtitleWidth,
                      height: skeletonTextExtraSmall,
                    ),
                  ],
                ),
                const SizedBox(height: spacing2xl),

                // 狀態摘要骨架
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

                // 房間標題骨架
                SkeletonLine(
                  width: skeletonWidthLarge,
                  height: skeletonTextSmall,
                ),
                const SizedBox(height: spacingBase),
              ]),
            ),
          ),

          // 房間網格骨架
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: spacingExtraLarge),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: spacingBase,
                crossAxisSpacing: spacingBase,
                childAspectRatio: roomCardAspectRatio,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => const CardSkeleton(),
                childCount: 6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
