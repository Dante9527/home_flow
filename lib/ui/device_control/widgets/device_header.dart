/// 設備標題區域
///
/// 顯示設備名稱、類型圖示和連線狀態的標題元件
library;

import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/device.dart';
import '../../../domain/models/enums.dart';
import '../../shared/extensions/enum_extensions.dart';

/// 設備標題
///
/// 顯示設備的基本資訊,包含:
/// - 設備類型圖示
/// - 設備名稱
/// - 連線狀態指示
/// - 開關狀態
///
/// 參數:
/// - [device] 設備資料
///
/// 範例:
/// ```dart
/// DeviceHeader(device: device)
/// ```
class DeviceHeader extends StatelessWidget {
  /// 設備資料
  final Device device;

  const DeviceHeader({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // 設備圖示
        _DeviceIcon(device: device),
        const SizedBox(height: spacingExtraLarge),

        // 設備名稱
        Text(
          device.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: fontWeightBold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: spacingSmall),

        // 連線狀態和類型
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ConnectionStatusBadge(status: device.connectionStatus),
            const SizedBox(width: spacingMedium),
            _DeviceTypeBadge(type: device.type),
          ],
        ),
      ],
    );
  }
}

/// 設備圖示
class _DeviceIcon extends StatelessWidget {
  final Device device;

  const _DeviceIcon({required this.device});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOn = device.isOn;
    final iconData = _getDeviceIcon(device.type);

    return Container(
      width: icon6xl,
      height: icon6xl,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isOn
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHighest,
        boxShadow: isOn
            ? [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(
                    alpha: opacityMedium,
                  ),
                  blurRadius: glowBlurRadiusLarge,
                  spreadRadius: glowSpreadRadiusLarge,
                ),
              ]
            : null,
      ),
      child: Icon(
        iconData,
        size: deviceHeaderIcon,
        color: isOn
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  IconData _getDeviceIcon(DeviceType type) {
    return switch (type) {
      DeviceType.light => Icons.lightbulb,
      DeviceType.thermostat => Icons.thermostat,
      DeviceType.sensor => Icons.sensors,
      DeviceType.camera => Icons.videocam,
      DeviceType.plug => Icons.power,
    };
  }
}

/// 連線狀態標籤
class _ConnectionStatusBadge extends StatelessWidget {
  final ConnectionStatus status;

  const _ConnectionStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = status.color(context);
    final label = status.localizedName(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: spacingSmall + spacingTiny,
        vertical: spacingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacityLight),
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: skeletonStatusIndicatorSize,
            height: skeletonStatusIndicatorSize,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: spacingMini),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: fontWeightSemiBold,
            ),
          ),
        ],
      ),
    );
  }
}

/// 設備類型標籤
class _DeviceTypeBadge extends StatelessWidget {
  final DeviceType type;

  const _DeviceTypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = type.localizedName(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: spacingSmall + spacingTiny,
        vertical: spacingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: fontWeightMedium,
        ),
      ),
    );
  }
}

/// 電量指示器
///
/// 顯示設備電池電量狀態。
class BatteryIndicator extends StatelessWidget {
  /// 電池電量 (0-100)
  final int level;

  const BatteryIndicator({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getBatteryColor();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(_getBatteryIcon(), size: iconBase, color: color),
        const SizedBox(width: spacingExtraSmall),
        Text(
          '$level%',
          style: theme.textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: fontWeightSemiBold,
          ),
        ),
      ],
    );
  }

  IconData _getBatteryIcon() {
    if (level >= 80) return Icons.battery_full;
    if (level >= 50) return Icons.battery_3_bar;
    if (level >= 20) return Icons.battery_2_bar;
    return Icons.battery_1_bar;
  }

  Color _getBatteryColor() {
    if (level >= batteryLevelHigh) return batteryHigh;
    if (level >= batteryLevelLow) return batteryMedium;
    return batteryLow;
  }
}
