/// 插座控制面板
///
/// 提供智慧插座設備的控制介面
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/tokens/color_tokens.dart' as app_colors;
import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/device.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';

/// 插座控制面板
///
/// 提供智慧插座設備的控制介面,包含:
/// - 開關按鈕
/// - 功率顯示 (如果可用)
///
/// 參數:
/// - [device] 插座設備資料
/// - [onToggle] 切換開關回調
///
/// 範例:
/// ```dart
/// PlugControl(
///   device: plugDevice,
///   onToggle: () async => await deviceNotifier.toggle(),
/// )
/// ```
class PlugControl extends StatelessWidget {
  /// 插座設備
  final Device device;

  /// 切換開關回調
  final Future<void> Function()? onToggle;

  const PlugControl({super.key, required this.device, this.onToggle});

  @override
  Widget build(BuildContext context) {
    final power = (device.properties['power'] as num?)?.toDouble();
    final energy = (device.properties['energy'] as num?)?.toDouble();

    return Column(
      children: [
        // 開關按鈕
        _PowerButton(isOn: device.isOn, onPressed: onToggle),
        const SizedBox(height: listItemHeightCompact),

        // 功率資訊 (如果可用)
        if (device.isOn && (power != null || energy != null))
          _PowerInfo(power: power, energy: energy),
      ],
    );
  }
}

/// 電源按鈕
class _PowerButton extends StatelessWidget {
  final bool isOn;
  final Future<void> Function()? onPressed;

  const _PowerButton({required this.isOn, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: animationPowerButton,
        width: plugPowerButtonSize,
        height: plugPowerButtonSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isOn
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          boxShadow: isOn
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(
                      alpha: opacity40,
                    ),
                    blurRadius: glowBlurRadiusLarge,
                    spreadRadius: glowSpreadRadiusLarge,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.power_settings_new,
              size: icon3xl,
              color: isOn
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: spacingExtraSmall),
            Text(
              isOn ? s.plugOn : s.plugOff,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: fontWeightBold,
                color: isOn
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 功率資訊
class _PowerInfo extends StatelessWidget {
  final double? power;
  final double? energy;

  const _PowerInfo({this.power, this.energy});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (power != null)
          _InfoCard(
            icon: Icons.bolt,
            label: s.plugCurrentPower,
            value: '${power!.toStringAsFixed(1)} W',
            color: app_colors.warning,
          ),
        if (energy != null)
          _InfoCard(
            icon: Icons.electric_meter,
            label: s.plugTotalEnergy,
            value: '${energy!.toStringAsFixed(2)} kWh',
            color: app_colors.success,
          ),
      ],
    );
  }
}

/// 資訊卡片
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: color.withValues(alpha: opacityLight),
      child: Padding(
        padding: const EdgeInsets.all(spacingBase),
        child: Column(
          children: [
            Icon(icon, size: iconLarge, color: color),
            const SizedBox(height: spacingSmall),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: spacingExtraSmall),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: fontWeightBold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 排程提示
///
/// 顯示插座的排程資訊。
///
/// 參數:
/// - [deviceId] 設備 ID，用於導航上下文
/// - [hasSchedule] 是否有排程
/// - [nextScheduleTime] 下次排程時間
class ScheduleInfo extends StatelessWidget {
  /// 設備 ID
  final String deviceId;

  /// 是否有排程
  final bool hasSchedule;

  /// 下次排程時間
  final String? nextScheduleTime;

  const ScheduleInfo({
    super.key,
    required this.deviceId,
    this.hasSchedule = false,
    this.nextScheduleTime,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    if (!hasSchedule) {
      return Card(
        elevation: 0,
        color: theme.colorScheme.surfaceContainerLow,
        child: ListTile(
          leading: Icon(
            Icons.schedule,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          title: Text(
            s.plugNoSchedule,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          trailing: TextButton(
            onPressed: () => context.push(RoutePaths.automationCreate),
            child: Text(s.plugScheduleSet),
          ),
        ),
      );
    }

    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer.withValues(alpha: opacityHeavy),
      child: ListTile(
        leading: Icon(Icons.schedule, color: theme.colorScheme.primary),
        title: Text(
          s.plugNextSchedule,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        subtitle: Text(
          nextScheduleTime ?? '',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: fontWeightSemiBold,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => context.push(RoutePaths.automations),
        ),
      ),
    );
  }
}
