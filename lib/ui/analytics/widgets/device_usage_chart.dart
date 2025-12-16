/// 設備使用統計圖表
///
/// 顯示設備類型的使用統計
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:home_flow/config/constants/chart_constants.dart';
import 'package:home_flow/config/tokens/ui_tokens.dart';

import '../../../l10n/app_localizations.dart';
import '../../shared/extensions/enum_extensions.dart';
import '../models/analytics_data.dart';

/// 設備使用統計圖表
///
/// 使用橫條圖顯示設備使用統計
///
/// 參數:
/// - [data] 設備使用資料列表
/// - [height] 圖表高度
class DeviceUsageChart extends StatelessWidget {
  /// 設備使用資料
  final List<DeviceUsageData> data;

  /// 圖表高度
  final double height;

  const DeviceUsageChart({
    super.key,
    required this.data,
    this.height = ChartConstants.chartHeightMobile,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (data.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            AppLocalizations.of(context).chartNoData,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final maxValue = data.fold<int>(
      0,
      (max, item) => item.usageCount > max ? item.usageCount : max,
    );

    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxValue.toDouble() * BarChartConstants.yAxisPaddingMultiplier,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => theme.colorScheme.inverseSurface,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final item = data[group.x];
                // ignore: unnecessary_non_null_assertion
                final l10n = AppLocalizations.of(context)!;
                return BarTooltipItem(
                  l10n.analytics_tooltip_deviceUsage(
                    item.deviceType.localizedName(context),
                    item.usageCount,
                    item.percentage,
                  ),
                  TextStyle(
                    color: theme.colorScheme.onInverseSurface,
                    fontWeight: fontWeightSemiBold,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: BarChartConstants.bottomTitleReservedSize,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: EdgeInsets.only(
                      top: BarChartConstants.titlePadding,
                    ),
                    child: Text(
                      data[index].deviceType.localizedName(context),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: data.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value.usageCount.toDouble(),
                  color: _getBarColor(theme, entry.key),
                  width: BarChartConstants.barWidth,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(barRadius),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Color _getBarColor(ThemeData theme, int index) {
    final colors = [
      theme.colorScheme.primary,
      theme.colorScheme.secondary,
      theme.colorScheme.tertiary,
      theme.colorScheme.primaryContainer,
      theme.colorScheme.secondaryContainer,
    ];
    return colors[index % colors.length];
  }
}
