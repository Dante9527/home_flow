/// 感測器控制面板
///
/// 提供感測器設備的詳細資料顯示，包含即時資料和歷史趨勢圖表
library;

import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/constants/chart_constants.dart';
import '../../../config/constants/sensor_thresholds.dart';
import '../../../config/constants/temperature_constants.dart';
import '../../../config/tokens/color_tokens.dart' as app_colors;
import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/device.dart';
import '../../../l10n/app_localizations.dart';

/// 感測器控制面板
///
/// 顯示感測器的即時資料和歷史趨勢圖表:
/// - 溫度、濕度、動態偵測等即時資料
/// - 24 小時歷史趨勢折線圖
///
/// 參數:
/// - [device] 感測器設備資料
///
/// 範例:
/// ```dart
/// SensorControl(device: sensorDevice)
/// ```
class SensorControl extends StatelessWidget {
  /// 感測器設備
  final Device device;

  const SensorControl({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 即時資料卡片
        _SensorDataCard(device: device),
        const SizedBox(height: spacingExtraLarge),

        // 歷史趨勢圖表
        _SensorHistoryChart(device: device),
      ],
    );
  }
}

/// 感測器即時資料卡片
class _SensorDataCard extends StatelessWidget {
  final Device device;

  const _SensorDataCard({required this.device});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);
    final properties = device.properties;

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(deviceControlPadding),
        child: Column(
          children: [
            // 標題
            Row(
              children: [
                Icon(
                  Icons.sensors,
                  size: iconExtraLarge,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: spacingMedium),
                Text(
                  s.sensorDataTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: fontWeightSemiBold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: spacingExtraLarge),

            // 資料網格
            _buildSensorGrid(context, theme, properties),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorGrid(
    BuildContext context,
    ThemeData theme,
    Map<String, Object?> properties,
  ) {
    final s = AppLocalizations.of(context);
    final items = <Widget>[];

    if (properties['temperature'] != null) {
      items.add(
        _SensorDataItem(
          icon: Icons.thermostat,
          label: s.sensorTemperature,
          value: '${(properties['temperature'] as num).toStringAsFixed(1)}°C',
          color: _getTemperatureColor(properties['temperature'] as num),
          trend: _getTrend(properties['temperature_trend']),
        ),
      );
    }

    if (properties['humidity'] != null) {
      items.add(
        _SensorDataItem(
          icon: Icons.water_drop,
          label: s.sensorHumidity,
          value: '${(properties['humidity'] as num).toStringAsFixed(0)}%',
          color: app_colors.blue,
          trend: _getTrend(properties['humidity_trend']),
        ),
      );
    }

    if (properties['pressure'] != null) {
      items.add(
        _SensorDataItem(
          icon: Icons.compress,
          label: s.sensorPressure,
          value: '${(properties['pressure'] as num).toStringAsFixed(0)} hPa',
          color: app_colors.tertiary,
        ),
      );
    }

    if (properties['motion'] != null) {
      items.add(
        _SensorDataItem(
          icon: Icons.directions_walk,
          label: s.sensorMotion,
          value: properties['motion'] == true ? s.sensorDetected : s.sensorNone,
          color: properties['motion'] == true
              ? app_colors.success
              : app_colors.deviceOffline,
        ),
      );
    }

    if (properties['light'] != null) {
      items.add(
        _SensorDataItem(
          icon: Icons.light_mode,
          label: s.sensorLight,
          value: '${properties['light']} lux',
          color: app_colors.yellow,
        ),
      );
    }

    if (properties['co2'] != null) {
      items.add(
        _SensorDataItem(
          icon: Icons.air,
          label: s.sensorCO2,
          value: '${properties['co2']} ppm',
          color: _getCO2Color(properties['co2'] as num),
        ),
      );
    }

    if (items.isEmpty) {
      return Center(child: Text(s.sensorNoData));
    }

    return Wrap(spacing: spacingBase, runSpacing: spacingBase, children: items);
  }

  Color _getTemperatureColor(num temp) {
    if (temp >= sensorThresholdHot) return app_colors.temperatureHot;
    if (temp >= sensorThresholdComfortable) {
      return app_colors.temperatureWarm;
    }
    if (temp >= sensorThresholdCold) {
      return app_colors.temperatureComfortable;
    }
    return app_colors.temperatureCold;
  }

  Color _getCO2Color(num co2) {
    if (co2 >= co2ThresholdWarning) return app_colors.error;
    if (co2 >= co2ThresholdGood) return app_colors.warning;
    return app_colors.success;
  }

  _TrendDirection? _getTrend(Object? trend) {
    if (trend == 'up') return _TrendDirection.up;
    if (trend == 'down') return _TrendDirection.down;
    return null;
  }
}

/// 趨勢方向
enum _TrendDirection { up, down }

/// 感測器資料項目
class _SensorDataItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final _TrendDirection? trend;

  const _SensorDataItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.trend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: sensorDataItemWidth,
      child: Card(
        elevation: 0,
        color: color.withValues(alpha: opacityLight),
        child: Padding(
          padding: const EdgeInsets.all(spacingBase),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: iconLarge, color: color),
                  if (trend != null) ...[
                    const SizedBox(width: spacingExtraSmall),
                    Icon(
                      trend == _TrendDirection.up
                          ? Icons.trending_up
                          : Icons.trending_down,
                      size: iconMedium,
                      color: trend == _TrendDirection.up
                          ? app_colors.temperatureHot
                          : app_colors.temperatureCold,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: spacingSmall),
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: fontWeightBold,
                  color: color,
                ),
              ),
              const SizedBox(height: spacingExtraSmall),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 感測器歷史趨勢圖表
class _SensorHistoryChart extends StatefulWidget {
  final Device device;

  const _SensorHistoryChart({required this.device});

  @override
  State<_SensorHistoryChart> createState() => _SensorHistoryChartState();
}

class _SensorHistoryChartState extends State<_SensorHistoryChart> {
  _ChartDataType _selectedDataType = _ChartDataType.temperature;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);
    final properties = widget.device.properties;

    // 確定可用的資料類型
    final availableTypes = <_ChartDataType>[];
    if (properties['temperature'] != null) {
      availableTypes.add(_ChartDataType.temperature);
    }
    if (properties['humidity'] != null) {
      availableTypes.add(_ChartDataType.humidity);
    }

    if (availableTypes.isEmpty) {
      return const SizedBox.shrink();
    }

    // 確保選中的類型可用
    if (!availableTypes.contains(_selectedDataType)) {
      _selectedDataType = availableTypes.first;
    }

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(deviceControlPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 標題和切換按鈕
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.sensorChartTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: fontWeightSemiBold,
                  ),
                ),
                if (availableTypes.length > 1)
                  SegmentedButton<_ChartDataType>(
                    segments: availableTypes
                        .map(
                          (type) => ButtonSegment(
                            value: type,
                            label: Text(_getChartTypeLabel(context, type)),
                            icon: Icon(type.icon, size: iconMedium),
                          ),
                        )
                        .toList(),
                    selected: {_selectedDataType},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _selectedDataType = selection.first;
                      });
                    },
                    showSelectedIcon: false,
                  ),
              ],
            ),
            const SizedBox(height: spacingExtraLarge),

            // 圖表
            SizedBox(height: skeletonChartHeight, child: _buildChart(theme)),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(ThemeData theme) {
    final data = _generateMockHistoryData();
    final color = _selectedDataType.color;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: _selectedDataType == _ChartDataType.temperature
              ? SensorChartConstants.temperatureChartInterval
              : SensorChartConstants.humidityChartInterval,
          getDrawingHorizontalLine: (value) => FlLine(
            color: theme.colorScheme.outlineVariant.withValues(
              alpha: opacityMedium,
            ),
            strokeWidth: borderWidthThin,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: SensorChartConstants.leftTitleReservedSize,
              interval: _selectedDataType == _ChartDataType.temperature
                  ? SensorChartConstants.temperatureChartInterval
                  : SensorChartConstants.humidityChartInterval,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}${_selectedDataType.unit}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: SensorChartConstants.bottomTitleReservedSize,
              interval: SensorChartConstants.xAxisHourInterval,
              getTitlesWidget: (value, meta) {
                final hour =
                    (DateTime.now().hour - hoursPerDay + value.toInt()) %
                    hoursPerDay;
                return Padding(
                  padding: const EdgeInsets.only(top: spacingSmall),
                  child: Text(
                    '${hour.toString().padLeft(2, '0')}:00',
                    style: theme.textTheme.bodySmall?.copyWith(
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
        minY: _selectedDataType == _ChartDataType.temperature
            ? SensorChartConstants.sensorChartMinTemp
            : SensorChartConstants.sensorChartMinHumidity,
        maxY: _selectedDataType == _ChartDataType.temperature
            ? SensorChartConstants.sensorChartMaxTemp
            : SensorChartConstants.sensorChartMaxHumidity,
        lineBarsData: [
          LineChartBarData(
            spots: data,
            isCurved: true,
            curveSmoothness: SensorChartConstants.curveSmoothness,
            color: color,
            barWidth: SensorChartConstants.sensorLineWidth,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: opacityLightMedium),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) => touchedSpots
                .map(
                  (spot) => LineTooltipItem(
                    '${spot.y.toStringAsFixed(1)}${_selectedDataType.unit}',
                    TextStyle(
                      color: theme.colorScheme.onInverseSurface,
                      fontWeight: fontWeightBold,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  String _getChartTypeLabel(BuildContext context, _ChartDataType type) {
    final s = AppLocalizations.of(context);
    return switch (type) {
      _ChartDataType.temperature => s.sensorTemperature,
      _ChartDataType.humidity => s.sensorHumidity,
    };
  }

  List<FlSpot> _generateMockHistoryData() {
    final random = Random(42);
    final properties = widget.device.properties;

    final currentValue = _selectedDataType == _ChartDataType.temperature
        ? (properties['temperature'] as num?)?.toDouble() ??
              SensorChartConstants.defaultTemperature
        : (properties['humidity'] as num?)?.toDouble() ??
              SensorChartConstants.defaultHumidity;

    final spots = <FlSpot>[];
    var value = currentValue;

    for (var i = 0; i <= historicalDataPointCount; i++) {
      // 模擬資料波動
      final change =
          (random.nextDouble() - sensorRandomFactor) *
          (_selectedDataType == _ChartDataType.temperature
              ? SensorChartConstants.temperatureVariance
              : SensorChartConstants.humidityVariance);
      value = (value + change).clamp(
        _selectedDataType == _ChartDataType.temperature
            ? SensorChartConstants.sensorChartMinTemp
            : SensorChartConstants.sensorChartMinHumidity,
        _selectedDataType == _ChartDataType.temperature
            ? SensorChartConstants.sensorChartMaxTemp
            : SensorChartConstants.sensorChartMaxHumidity,
      );

      // 最後一個點使用實際值
      if (i == historicalDataPointCount) {
        value = currentValue;
      }

      spots.add(FlSpot(i.toDouble(), value));
    }

    return spots;
  }
}

/// 圖表資料類型
enum _ChartDataType {
  temperature(
    icon: Icons.thermostat,
    unit: '°',
    color: app_colors.temperatureWarm,
  ),
  humidity(icon: Icons.water_drop, unit: '%', color: app_colors.primary);

  final IconData icon;
  final String unit;
  final Color color;

  const _ChartDataType({
    required this.icon,
    required this.unit,
    required this.color,
  });
}
