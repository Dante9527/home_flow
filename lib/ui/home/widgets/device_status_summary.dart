/// 設備狀態摘要
///
/// 顯示設備總覽統計資訊的元件
library;

import 'package:flutter/material.dart';

import '../../../config/tokens/color_tokens.dart' as app_colors;
import '../../../config/tokens/ui_tokens.dart';
import '../../../l10n/app_localizations.dart';

/// 設備狀態摘要
///
/// 顯示設備的整體統計資訊,包含:
/// - 總設備數量
/// - 線上設備數量
/// - 啟用中設備數量
///
/// 參數:
/// - [totalCount] 總設備數量
/// - [onlineCount] 線上設備數量
/// - [activeCount] 啟用中設備數量
///
/// 範例:
/// ```dart
/// DeviceStatusSummary(
///   totalCount: state.totalDeviceCount,
///   onlineCount: state.onlineDeviceCount,
///   activeCount: state.activeDeviceCount,
/// )
/// ```
class DeviceStatusSummary extends StatelessWidget {
  /// 總設備數量
  final int totalCount;

  /// 線上設備數量
  final int onlineCount;

  /// 啟用中設備數量
  final int activeCount;

  const DeviceStatusSummary({
    super.key,
    required this.totalCount,
    required this.onlineCount,
    required this.activeCount,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _StatusCard(
            icon: Icons.devices,
            label: s.homeDeviceTotal,
            value: totalCount,
            color: app_colors.primary,
          ),
        ),
        const SizedBox(width: spacingMedium),
        Expanded(
          child: _StatusCard(
            icon: Icons.cloud_done,
            label: s.homeDeviceOnline,
            value: onlineCount,
            color: app_colors.success,
          ),
        ),
        const SizedBox(width: spacingMedium),
        Expanded(
          child: _StatusCard(
            icon: Icons.power_settings_new,
            label: s.homeDeviceActive,
            value: activeCount,
            color: app_colors.warning,
          ),
        ),
      ],
    );
  }
}

/// 狀態卡片
class _StatusCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color color;

  const _StatusCard({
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: iconMedium, color: color),
                const SizedBox(width: spacingMini),
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: spacingSmall),
            Text(
              '$value',
              style: theme.textTheme.headlineMedium?.copyWith(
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

/// 緊湊型設備狀態摘要
///
/// 用於空間有限時的簡化版狀態摘要。
class CompactDeviceStatusSummary extends StatelessWidget {
  /// 總設備數量
  final int totalCount;

  /// 線上設備數量
  final int onlineCount;

  /// 啟用中設備數量
  final int activeCount;

  const CompactDeviceStatusSummary({
    super.key,
    required this.totalCount,
    required this.onlineCount,
    required this.activeCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: spacingBase,
        vertical: spacingMedium,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _CompactStatusItem(
            icon: Icons.devices,
            value: totalCount,
            label: s.homeDeviceShort,
            color: app_colors.primary,
          ),
          _VerticalDivider(),
          _CompactStatusItem(
            icon: Icons.cloud_done,
            value: onlineCount,
            label: s.homeDeviceOnlineShort,
            color: app_colors.success,
          ),
          _VerticalDivider(),
          _CompactStatusItem(
            icon: Icons.power_settings_new,
            value: activeCount,
            label: s.homeDeviceActiveShort,
            color: app_colors.warning,
          ),
        ],
      ),
    );
  }
}

/// 緊湊狀態項目
class _CompactStatusItem extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;
  final Color color;

  const _CompactStatusItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: iconMedium, color: color),
            const SizedBox(width: spacingExtraSmall),
            Text(
              '$value',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: fontWeightBold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: spacingTiny),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    );
  }
}

/// 垂直分隔線
class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: borderWidthThin,
      height: spacing2xl,
      color: Theme.of(
        context,
      ).colorScheme.outline.withValues(alpha: opacityMedium),
    );
  }
}
