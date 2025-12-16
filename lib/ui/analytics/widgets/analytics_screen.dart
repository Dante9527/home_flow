/// 資料分析畫面
///
/// 顯示智慧家庭的使用統計和分析圖表
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/config/tokens/ui_tokens.dart';

import '../../../config/tokens/color_tokens.dart' as app_colors;
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';
import '../../shared/adaptive_scaffold.dart';
import '../../shared/error_view.dart';
import '../../shared/extensions/enum_extensions.dart';
import '../../shared/section_header.dart';
import '../../shared/skeletons/chart_skeleton.dart';
import '../../shared/skeletons/skeleton_container.dart';
import '../../shared/skeletons/skeleton_loader.dart';
import '../models/analytics_data.dart';
import '../view_models/analytics_view_model.dart';
import 'device_usage_chart.dart';
import 'energy_usage_chart.dart';
import 'room_activity_chart.dart';

/// 資料分析畫面
///
/// 顯示智慧家庭的使用統計,包含:
/// - 能源使用趨勢
/// - 設備使用統計
/// - 房間活動統計
/// - 關鍵指標摘要
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsViewModelProvider);

    return AdaptiveScaffold(
      currentPath: RoutePaths.analytics,
      child: analyticsAsync.when(
        data: (state) => _AnalyticsContent(state: state),
        loading: () => const _AnalyticsSkeletonContent(),
        error: (error, stackTrace) => Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context).analyticsTitle),
          ),
          body: ErrorView(
            message: error.toString(),
            onRetry: () =>
                ref.read(analyticsViewModelProvider.notifier).refresh(),
          ),
        ),
      ),
    );
  }
}

/// 分析內容
class _AnalyticsContent extends ConsumerWidget {
  final AnalyticsState state;

  const _AnalyticsContent({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.analyticsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () =>
                ref.read(analyticsViewModelProvider.notifier).refresh(),
            tooltip: s.analyticsRefresh,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(analyticsViewModelProvider.notifier).refresh(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(pagePaddingMobile),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 日期範圍選擇器
              _DateRangeSelector(
                selectedRange: state.dateRange,
                onChanged: (range) => ref
                    .read(analyticsViewModelProvider.notifier)
                    .setDateRange(range),
              ),
              const SizedBox(height: chartCardSpacing),

              // 統計摘要卡片
              _StatsSummary(state: state),
              const SizedBox(height: chartCardSpacing),

              // 能源使用趨勢
              SectionHeader(
                title: s.analyticsEnergyTrendTitle,
                subtitle: s.analyticsEnergyUnit,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: listItemSpacing),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(pagePaddingMobile),
                  child: EnergyUsageChart(data: state.energyUsage),
                ),
              ),
              const SizedBox(height: chartCardSpacing),

              // 設備使用統計
              SectionHeader(
                title: s.analyticsDeviceUsageTitle,
                subtitle: s.analyticsDeviceUsageSubtitle,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: listItemSpacing),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(pagePaddingMobile),
                  child: DeviceUsageChart(data: state.deviceUsage),
                ),
              ),
              const SizedBox(height: chartCardSpacing),

              // 房間活動統計
              SectionHeader(
                title: s.analyticsRoomActivityTitle,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: listItemSpacing),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(pagePaddingMobile),
                  child: RoomActivityChart(data: state.roomActivity),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 日期範圍選擇器
class _DateRangeSelector extends StatelessWidget {
  final DateRange selectedRange;
  final ValueChanged<DateRange> onChanged;

  const _DateRangeSelector({
    required this.selectedRange,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: DateRange.values.map((range) {
          final isSelected = range == selectedRange;
          return Padding(
            padding: const EdgeInsets.only(right: spacingSmall),
            child: ChoiceChip(
              label: Text(range.getLabel(AppLocalizations.of(context))),
              selected: isSelected,
              onSelected: (_) => onChanged(range),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// 統計摘要
class _StatsSummary extends StatelessWidget {
  final AnalyticsState state;

  const _StatsSummary({required this.state});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: s.analyticsTotalEnergyUsage,
                value: '${state.totalEnergyUsage.toStringAsFixed(1)} kWh',
                change: state.changePercentage,
                icon: Icons.bolt,
              ),
            ),
            const SizedBox(width: spacingMedium),
            Expanded(
              child: _StatCard(
                title: s.analyticsDailyAverageUsage,
                value: '${state.averageDailyUsage.toStringAsFixed(1)} kWh',
                icon: Icons.calendar_today,
              ),
            ),
          ],
        ),
        const SizedBox(height: spacingMedium),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: s.analyticsMostActiveDevice,
                value: state.mostActiveDeviceType.localizedName(context),
                icon: Icons.devices,
              ),
            ),
            const SizedBox(width: spacingMedium),
            Expanded(
              child: _StatCard(
                title: s.analyticsMostActiveRoom,
                value: state.mostActiveRoomType.localizedName(context),
                icon: Icons.room,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 統計卡片
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final double? change;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    this.change,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(pagePaddingMobile),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: iconMedium, color: theme.colorScheme.primary),
                const SizedBox(width: spacingSmall),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: spacingSmall),
            Text(
              value.isEmpty ? AppLocalizations.of(context).noData : value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: fontWeightBold,
              ),
            ),
            if (change != null) ...[
              const SizedBox(height: spacingExtraSmall),
              Row(
                children: [
                  Icon(
                    change! >= 0 ? Icons.trending_up : Icons.trending_down,
                    size: iconSmall,
                    color: change! >= 0
                        ? app_colors.error
                        : app_colors.success, // 能源消耗增加是紅色
                  ),
                  const SizedBox(width: spacingExtraSmall),
                  Text(
                    '${change! >= 0 ? '+' : ''}${change!.toStringAsFixed(1)}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: change! >= 0
                          ? app_colors.error
                          : app_colors.success,
                      fontWeight: fontWeightSemiBold,
                    ),
                  ),
                  const SizedBox(width: spacingExtraSmall),
                  Flexible(
                    child: Text(
                      AppLocalizations.of(
                        context,
                      ).analyticsComparedToPreviousPeriod,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 分析頁面骨架屏
class _AnalyticsSkeletonContent extends StatelessWidget {
  const _AnalyticsSkeletonContent();

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.analyticsTitle)),
      body: SkeletonLoader(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(pagePaddingMobile),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 日期範圍選擇器骨架
              Row(
                children: List.generate(
                  3,
                  (index) => Padding(
                    padding: const EdgeInsets.only(right: spacingSmall),
                    child: SkeletonContainer(
                      width: skeletonChipWidth,
                      height: skeletonChipHeight,
                      borderRadius: radiusLarge,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: chartCardSpacing),

              // 統計卡片骨架 (2x2 網格)
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SkeletonContainer(
                          height: skeletonStatsCardHeight,
                          borderRadius: radiusLarge,
                        ),
                      ),
                      const SizedBox(width: spacingMedium),
                      Expanded(
                        child: SkeletonContainer(
                          height: skeletonStatsCardHeight,
                          borderRadius: radiusLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: spacingMedium),
                  Row(
                    children: [
                      Expanded(
                        child: SkeletonContainer(
                          height: skeletonStatsCardHeight,
                          borderRadius: radiusLarge,
                        ),
                      ),
                      const SizedBox(width: spacingMedium),
                      Expanded(
                        child: SkeletonContainer(
                          height: skeletonStatsCardHeight,
                          borderRadius: radiusLarge,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: chartCardSpacing),

              // 能源使用趨勢骨架
              SkeletonLine(
                width: skeletonTitleWidth,
                height: skeletonTextSmall,
              ),
              const SizedBox(height: listItemSpacing),
              const LineChartSkeleton(),
              const SizedBox(height: chartCardSpacing),

              // 設備使用統計骨架
              SkeletonLine(
                width: skeletonTitleWidth,
                height: skeletonTextSmall,
              ),
              const SizedBox(height: listItemSpacing),
              const BarChartSkeleton(),
              const SizedBox(height: chartCardSpacing),

              // 房間活動統計骨架
              SkeletonLine(
                width: skeletonTitleWidth,
                height: skeletonTextSmall,
              ),
              const SizedBox(height: listItemSpacing),
              const PieChartSkeleton(),
            ],
          ),
        ),
      ),
    );
  }
}
