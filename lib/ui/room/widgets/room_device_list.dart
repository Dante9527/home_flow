/// 房間設備列表
///
/// 顯示房間內所有設備的列表元件。
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/constants/lighting_constants.dart';
import '../../../config/constants/temperature_constants.dart';
import '../../../config/tokens/color_tokens.dart' as app_colors;
import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/device.dart';
import '../../../domain/models/enums.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';

/// 房間設備列表
///
/// 顯示房間內的設備列表,包含:
/// - 設備圖示和名稱
/// - 設備狀態 (開/關、連線狀態)
/// - 快速開關切換
///
/// 參數:
/// - [devices] 設備列表
/// - [onToggleDevice] 切換設備開關的回調
/// - [shrinkWrap] 是否收縮包裝,預設為 false
/// - [physics] 滾動物理特性
///
/// 範例:
/// ```dart
/// RoomDeviceList(
///   devices: state.devices,
///   onToggleDevice: (deviceId) => viewModel.toggleDevice(deviceId),
/// )
/// ```
class RoomDeviceList extends StatelessWidget {
  /// 設備列表
  final List<Device> devices;

  /// 切換設備開關的回調
  final Future<bool> Function(String deviceId) onToggleDevice;

  /// 是否收縮包裝
  final bool shrinkWrap;

  /// 滾動物理特性
  final ScrollPhysics? physics;

  const RoomDeviceList({
    super.key,
    required this.devices,
    required this.onToggleDevice,
    this.shrinkWrap = false,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    if (devices.isEmpty) {
      return const _EmptyDeviceList();
    }

    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: devices.length,
      separatorBuilder: (context, index) =>
          const Divider(height: dividerHeightThin),
      itemBuilder: (context, index) {
        final device = devices[index];
        return DeviceListTile(
          device: device,
          onToggle: () => onToggleDevice(device.id),
          onTap: () => context.push(RoutePaths.deviceControlWithId(device.id)),
        );
      },
    );
  }
}

/// 設備列表項
///
/// 顯示單一設備的資訊和控制元件。
class DeviceListTile extends StatelessWidget {
  /// 設備資料
  final Device device;

  /// 切換開關的回調
  final VoidCallback onToggle;

  /// 點擊的回調
  final VoidCallback? onTap;

  const DeviceListTile({
    super.key,
    required this.device,
    required this.onToggle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOnline = device.connectionStatus == ConnectionStatus.online;
    final canToggle = isOnline && _isToggleable(device.type);

    return ListTile(
      onTap: onTap,
      leading: _DeviceIcon(device: device),
      title: Text(
        device.name,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: fontWeightSemiBold,
        ),
      ),
      subtitle: Row(
        children: [
          _ConnectionStatusBadge(status: device.connectionStatus),
          const SizedBox(width: spacingSmall),
          Text(
            _getDeviceStatusText(context, device),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      trailing: canToggle
          ? Switch(value: device.isOn, onChanged: (_) => onToggle())
          : Icon(
              Icons.chevron_right,
              color: theme.colorScheme.onSurfaceVariant,
            ),
    );
  }

  bool _isToggleable(DeviceType type) {
    return switch (type) {
      DeviceType.light => true,
      DeviceType.plug => true,
      DeviceType.thermostat => true,
      DeviceType.sensor => false,
      DeviceType.camera => true,
    };
  }

  String _getDeviceStatusText(BuildContext context, Device device) {
    final s = AppLocalizations.of(context);
    if (device.connectionStatus == ConnectionStatus.offline) {
      return s.roomDeviceStatusOffline;
    }

    return switch (device.type) {
      DeviceType.light =>
        device.isOn
            ? s.roomDeviceStatusBrightnessOn(
                (device.properties['brightness'] as num?)?.toInt() ??
                    defaultBrightness,
              )
            : s.roomDeviceStatusOff,
      DeviceType.thermostat =>
        device.isOn
            ? s.roomDeviceStatusTemperature(
                (device.properties['temperature'] as num?)?.toInt() ??
                    acDefaultTemperature.toInt(),
              )
            : s.roomDeviceStatusOff,
      DeviceType.sensor => _getSensorValue(context, device),
      DeviceType.plug => device.isOn ? s.deviceOn : s.roomDeviceStatusOff,
      DeviceType.camera =>
        device.isOn ? s.roomDeviceStatusRecording : s.roomDeviceStatusStandby,
    };
  }

  String _getSensorValue(BuildContext context, Device device) {
    final s = AppLocalizations.of(context);
    final temp = device.properties['temperature'];
    final humidity = device.properties['humidity'];

    if (temp != null && humidity != null) {
      return '$temp°C · $humidity%';
    } else if (temp != null) {
      return '$temp°C';
    } else if (humidity != null) {
      return '$humidity%';
    }
    return s.roomDeviceStatusReading;
  }
}

/// 設備圖示
class _DeviceIcon extends StatelessWidget {
  final Device device;

  const _DeviceIcon({required this.device});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOnline = device.connectionStatus == ConnectionStatus.online;
    final isOn = device.isOn && isOnline;

    final backgroundColor = isOn
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.surfaceContainerHighest;
    final iconColor = isOn
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      width: icon3xl,
      height: icon3xl,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Icon(_getIconData(device.type), color: iconColor, size: iconLarge),
    );
  }

  IconData _getIconData(DeviceType type) {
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
    final s = AppLocalizations.of(context);

    final (color, text) = switch (status) {
      ConnectionStatus.online => (
        app_colors.deviceOnline,
        s.roomDeviceStatusOnline,
      ),
      ConnectionStatus.offline => (
        theme.colorScheme.error,
        s.roomDeviceStatusOffline,
      ),
      ConnectionStatus.error => (
        theme.colorScheme.error,
        s.roomDeviceStatusError,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: spacingMini,
        vertical: spacingTiny,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacityLight),
        borderRadius: BorderRadius.circular(radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: skeletonStatusIndicatorSize - 2,
            height: skeletonStatusIndicatorSize - 2,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: spacingExtraSmall),
          Text(
            text,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: fontWeightMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// 空設備列表
class _EmptyDeviceList extends StatelessWidget {
  const _EmptyDeviceList();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(spacing2xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.devices_other,
              size: icon4xl,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: spacingBase),
            Text(
              s.roomEmptyTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: spacingSmall),
            Text(
              s.roomEmptyDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
