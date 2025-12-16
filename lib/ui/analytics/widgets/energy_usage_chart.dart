/// 能源使用趨勢圖表
///
/// 顯示能源使用的時間趨勢
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:home_flow/config/constants/chart_constants.dart';
import 'package:home_flow/config/tokens/ui_tokens.dart';

import '../../../l10n/app_localizations.dart';
import '../models/analytics_data.dart';

/// 能源使用趨勢圖表
///
/// 使用折線圖顯示能源使用趨勢。
///
/// 參數:
/// - [data] 能源使用資料點列表
/// - [height] 圖表高度
class EnergyUsageChart extends StatelessWidget {
  /// 能源使用資料
  final List<EnergyDataPoint> data;

  /// 圖表高度
  final double height;

  const EnergyUsageChart({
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

    final maxY = data.fold<double>(
      0,
      (max, point) => point.usage > max ? point.usage : max,
    );

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / LineChartConstants.yAxisInterval,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: theme.colorScheme.outlineVariant.withValues(
                  alpha: opacityHeavy,
                ),
                strokeWidth: LineChartConstants.gridLineWidth,
              );
            },
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: LineChartConstants.leftTitleReservedSize,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: LineChartConstants.bottomTitleReservedSize,
                interval: _calculateInterval(),
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  final date = data[index].date;
                  return Padding(
                    padding: EdgeInsets.only(
                      top: BarChartConstants.titlePadding,
                    ),
                    child: Text(
                      '${date.month}/${date.day}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: data.asMap().entries.map((entry) {
                return FlSpot(entry.key.toDouble(), entry.value.usage);
              }).toList(),
              isCurved: LineChartConstants.lineSmooth,
              color: theme.colorScheme.primary,
              barWidth: LineChartConstants.lineWidth,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    theme.colorScheme.primary.withValues(
                      alpha: LineChartConstants.lineGradientStartAlpha,
                    ),
                    theme.colorScheme.primary.withValues(
                      alpha: LineChartConstants.lineGradientEndAlpha,
                    ),
                  ],
                ),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (touchedSpot) =>
                  theme.colorScheme.inverseSurface,
              getTooltipItems: (touchedSpots) {
                // ignore: unnecessary_non_null_assertion
                final l10n = AppLocalizations.of(context)!;
                return touchedSpots.map((spot) {
                  final index = spot.x.toInt();
                  final date = data[index].date;
                  return LineTooltipItem(
                    l10n.analytics_tooltip_energyUsage(
                      date.month,
                      date.day,
                      spot.y,
                    ),
                    TextStyle(
                      color: theme.colorScheme.onInverseSurface,
                      fontWeight: fontWeightSemiBold,
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  double _calculateInterval() {
    if (data.length <= 7) return 1;
    if (data.length <= 14) return 2;
    if (data.length <= 30) return 5;
    return 10;
  }
}
