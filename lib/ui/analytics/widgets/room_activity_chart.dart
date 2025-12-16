/// 房間活動統計圖表
///
/// 顯示房間活動的統計資料
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:home_flow/config/constants/chart_constants.dart';
import 'package:home_flow/config/tokens/ui_tokens.dart';

import '../../../l10n/app_localizations.dart';
import '../../shared/extensions/enum_extensions.dart';
import '../models/analytics_data.dart';

/// 房間活動統計圖表
///
/// 使用圓餅圖顯示房間活動比例。
///
/// 參數:
/// - [data] 房間活動資料列表
/// - [size] 圖表尺寸
class RoomActivityChart extends StatefulWidget {
  /// 房間活動資料
  final List<RoomActivityData> data;

  /// 圖表尺寸
  final double size;

  const RoomActivityChart({super.key, required this.data, this.size = 200});

  @override
  State<RoomActivityChart> createState() => _RoomActivityChartState();
}

class _RoomActivityChartState extends State<RoomActivityChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.data.isEmpty) {
      return SizedBox(
        height: widget.size,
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

    return Row(
      children: [
        // 圓餅圖
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        response == null ||
                        response.touchedSection == null) {
                      touchedIndex = -1;
                      return;
                    }
                    touchedIndex = response.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: PieChartConstants.sectionSpacing,
              centerSpaceRadius:
                  widget.size * PieChartConstants.centerRadiusRatio,
              sections: _buildSections(theme),
            ),
          ),
        ),

        const SizedBox(width: spacingExtraLarge),

        // 圖例
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: widget.data.asMap().entries.map((entry) {
              final item = entry.value;
              final color = _getColor(theme, entry.key);
              return Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: spacingExtraSmall,
                ),
                child: Row(
                  children: [
                    Container(
                      width: PieChartConstants.legendColorBoxSize,
                      height: PieChartConstants.legendColorBoxSize,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(legendColorRadius),
                      ),
                    ),
                    const SizedBox(width: spacingSmall),
                    Expanded(
                      child: Text(
                        item.roomType.localizedName(context),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    Text(
                      '${item.percentage.toStringAsFixed(1)}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: fontWeightSemiBold,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  List<PieChartSectionData> _buildSections(ThemeData theme) {
    return widget.data.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      final isTouched = index == touchedIndex;
      final radius = isTouched ? widget.size * 0.25 : widget.size * 0.2;

      return PieChartSectionData(
        color: _getColor(theme, index),
        value: item.percentage,
        title: isTouched ? '${item.percentage.toStringAsFixed(1)}%' : '',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: PieChartConstants.pieLabelFontSize,
          fontWeight: fontWeightBold,
          color: theme.colorScheme.onPrimary,
        ),
      );
    }).toList();
  }

  Color _getColor(ThemeData theme, int index) {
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
