/// 房間標題元件
///
/// 顯示房間資訊和統計資料的標題區塊
library;

import 'package:flutter/material.dart';

import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/room.dart';
import '../../../l10n/app_localizations.dart';

/// 房間標題
///
/// 顯示房間的標題區域,包含:
/// - 房間圖示
/// - 房間名稱
/// - 設備數量統計
/// - 常用標記
///
/// 參數:
/// - [room] 房間資料
/// - [activeCount] 啟用中的設備數量
/// - [offlineCount] 離線的設備數量
///
/// 範例:
/// ```dart
/// RoomHeader(
///   room: room,
///   activeCount: 3,
///   offlineCount: 1,
/// )
/// ```
class RoomHeader extends StatelessWidget {
  /// 房間資料
  final Room room;

  /// 啟用中的設備數量
  final int activeCount;

  /// 離線的設備數量
  final int offlineCount;

  const RoomHeader({
    super.key,
    required this.room,
    required this.activeCount,
    required this.offlineCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(spacingLarge),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primaryContainer,
            theme.colorScheme.primaryContainer.withValues(
              alpha: opacityVeryHeavy,
            ),
          ],
        ),
        borderRadius: BorderRadius.circular(dialogRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 標題列
          Row(
            children: [
              _buildIcon(theme),
              const SizedBox(width: spacingBase),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            room.name,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: fontWeightBold,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (room.favorite)
                          Icon(
                            Icons.star,
                            size: iconLarge,
                            color: theme.colorScheme.primary,
                          ),
                      ],
                    ),
                    const SizedBox(height: spacingExtraSmall),
                    Text(
                      AppLocalizations.of(
                        context,
                      ).roomDeviceCountPlural(room.deviceIds.length),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer.withValues(
                          alpha: opacity80,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: spacingLarge),

          // 設備統計
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.power_settings_new,
                  label: AppLocalizations.of(context).roomActiveDevices,
                  value: '$activeCount',
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: spacingMedium),
              Expanded(
                child: _StatCard(
                  icon: Icons.cloud_off,
                  label: AppLocalizations.of(context).roomOfflineDevices,
                  value: '$offlineCount',
                  color: offlineCount > 0
                      ? theme.colorScheme.error
                      : theme.colorScheme.outline,
                ),
              ),
              const SizedBox(width: spacingMedium),
              Expanded(
                child: _StatCard(
                  icon: Icons.devices,
                  label: AppLocalizations.of(context).roomTotalDevices,
                  value: '${room.deviceIds.length}',
                  color: theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIcon(ThemeData theme) {
    final iconData = _getIconData(room.iconKey);

    return Container(
      width: icon4xl,
      height: icon4xl,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(dialogRadius),
      ),
      child: Icon(
        iconData,
        color: theme.colorScheme.onPrimary,
        size: iconExtraLarge,
      ),
    );
  }

  IconData _getIconData(String? iconKey) {
    return switch (iconKey) {
      'living_room' => Icons.weekend,
      'bedroom' => Icons.bed,
      'kitchen' => Icons.kitchen,
      'bathroom' => Icons.bathroom,
      'office' => Icons.computer,
      'garage' => Icons.garage,
      'garden' => Icons.yard,
      _ => Icons.home,
    };
  }
}

/// 統計卡片
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: spacingMedium,
        vertical: spacingSmall + spacingTiny,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: opacity80),
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Column(
        children: [
          Icon(icon, size: iconBase, color: color),
          const SizedBox(height: spacingExtraSmall),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: fontWeightBold,
              color: color,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
