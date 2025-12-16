/// 房間卡片
///
/// 顯示房間資訊和設備狀態摘要的卡片元件
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/room.dart';
import '../../../l10n/app_localizations.dart';

/// 房間卡片
///
/// 顯示單一房間的資訊,包含:
/// - 房間名稱和圖示
/// - 設備數量
/// - 啟用和離線設備統計
/// - 點擊時的縮放和觸覺反饋動畫
///
/// 參數:
/// - [room] 房間資料
/// - [onTap] 點擊卡片的回調
///
/// 範例:
/// ```dart
/// RoomCard(
///   room: room,
///   onTap: () => context.push(RoutePaths.roomDetailWithId(room.id)),
/// )
/// ```
class RoomCard extends StatefulWidget {
  /// 房間資料
  final Room room;

  /// 點擊回調
  final VoidCallback? onTap;

  const RoomCard({super.key, required this.room, this.onTap});

  @override
  State<RoomCard> createState() => _RoomCardState();
}

class _RoomCardState extends State<RoomCard> {
  bool _isPressed = false;

  void _onTapDown() {
    setState(() => _isPressed = true);
    // 觸覺反饋
    HapticFeedback.mediumImpact();
  }

  void _onTapUp() {
    setState(() => _isPressed = false);
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTapDown: (_) => _onTapDown(),
      onTapUp: (_) => _onTapUp(),
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? cardPressScale : 1.0,
        duration: animationCardHover,
        curve: Curves.easeOut,
        child: Card(
          elevation: elevationLowest,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: EdgeInsets.all(cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 標題列
                Row(
                  children: [
                    _buildIcon(theme),
                    SizedBox(width: listItemSpacing),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.room.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: fontWeightSemiBold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: spacingTiny),
                          Text(
                            AppLocalizations.of(
                              context,
                            ).homeDeviceCount(widget.room.deviceIds.length),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.room.favorite)
                      Icon(
                        Icons.star,
                        size: iconBase,
                        color: theme.colorScheme.primary,
                      ),
                  ],
                ),

                const Spacer(),

                // 設備狀態摘要
                Row(
                  children: [
                    _StatusChip(
                      icon: Icons.power_settings_new,
                      label: '${widget.room.activeCount}',
                      color: theme.colorScheme.primary,
                      tooltip: AppLocalizations.of(context).homeDeviceActive,
                    ),
                    SizedBox(width: spacingSmall),
                    _StatusChip(
                      icon: Icons.cloud_off,
                      label: '${widget.room.offlineCount}',
                      color: theme.colorScheme.error,
                      tooltip: AppLocalizations.of(context).deviceOffline,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(ThemeData theme) {
    final iconData = _getIconData(widget.room.iconKey);

    return Container(
      width: roomIconContainer,
      height: roomIconContainer,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Icon(
        iconData,
        color: theme.colorScheme.onPrimaryContainer,
        size: iconLarge,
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

/// 狀態標籤
class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final String tooltip;

  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: tooltip,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: spacingSmall,
          vertical: spacingExtraSmall,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: opacityLight),
          borderRadius: BorderRadius.circular(chipRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: iconSmall, color: color),
            SizedBox(width: spacingExtraSmall),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: fontWeightSemiBold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 房間卡片列表項
///
/// 用於列表佈局的緊湊型房間卡片。
class RoomListTile extends StatelessWidget {
  /// 房間資料
  final Room room;

  /// 點擊回調
  final VoidCallback? onTap;

  const RoomListTile({super.key, required this.room, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconData = _getIconData(room.iconKey);

    return Card(
      elevation: elevationNone,
      color: theme.colorScheme.surfaceContainerLow,
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: roomIconContainerSmall,
          height: roomIconContainerSmall,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          child: Icon(
            iconData,
            color: theme.colorScheme.onPrimaryContainer,
            size: iconBase,
          ),
        ),
        title: Text(
          room.name,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: fontWeightSemiBold,
          ),
        ),
        subtitle: Text(
          '${AppLocalizations.of(context).homeDeviceCount(room.deviceIds.length)} · ${room.activeCount} ${AppLocalizations.of(context).homeDeviceActiveShort}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (room.favorite)
              Icon(
                Icons.star,
                size: iconMedium + spacingTiny,
                color: theme.colorScheme.primary,
              ),
            SizedBox(width: spacingSmall),
            Icon(
              Icons.chevron_right,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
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
