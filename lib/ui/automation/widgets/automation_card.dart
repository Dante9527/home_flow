/// 自動化卡片元件
///
/// 顯示單一自動化規則的卡片,包含名稱、觸發器描述和啟用狀態
library;

import 'package:flutter/material.dart';

import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/automation.dart';
import '../../../l10n/app_localizations.dart';
import '../utils/automation_formatter.dart';

/// 自動化卡片
///
/// 顯示自動化規則的摘要資訊,包含:
/// - 名稱
/// - 觸發器描述
/// - 動作數量
/// - 啟用/停用開關
///
/// 參數:
/// - [automation] 自動化規則
/// - [onTap] 點擊卡片時的回調
/// - [onToggleEnabled] 切換啟用狀態的回調
/// - [onDelete] 刪除的回調
class AutomationCard extends StatelessWidget {
  /// 自動化規則
  final Automation automation;

  /// 點擊卡片時的回調
  final VoidCallback? onTap;

  /// 切換啟用狀態的回調
  final VoidCallback? onToggleEnabled;

  /// 刪除的回調
  final VoidCallback? onDelete;

  const AutomationCard({
    super.key,
    required this.automation,
    this.onTap,
    this.onToggleEnabled,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isEnabled = automation.enabled;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(spacingBase),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 標題行
              Row(
                children: [
                  // 圖示
                  Container(
                    width: iconCard,
                    height: iconCard,
                    decoration: BoxDecoration(
                      color: isEnabled
                          ? theme.colorScheme.primaryContainer
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(radiusExtraLarge),
                    ),
                    child: Icon(
                      _getTriggerIcon(),
                      color: isEnabled
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: spacingSmall),

                  // 名稱和觸發器
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          automation.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: fontWeightSemiBold,
                            color: isEnabled
                                ? null
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: spacingTiny),
                        Text(
                          _getTriggerDescription(context),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // 啟用開關
                  Switch(
                    value: isEnabled,
                    onChanged: onToggleEnabled != null
                        ? (_) => onToggleEnabled!()
                        : null,
                  ),
                ],
              ),

              const SizedBox(height: spacingSmall),

              // 動作資訊
              Row(
                children: [
                  _buildInfoChip(
                    context,
                    icon: Icons.bolt,
                    label: l10n.automationActionsCount(
                      automation.actions.length,
                    ),
                  ),
                  const SizedBox(width: spacingSmall),
                  if (automation.conditions.isNotEmpty)
                    _buildInfoChip(
                      context,
                      icon: Icons.filter_alt,
                      label: l10n.automationConditionsCount(
                        automation.conditions.length,
                      ),
                    ),
                  const Spacer(),
                  if (onDelete != null)
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        color: theme.colorScheme.error,
                        size: iconBase,
                      ),
                      onPressed: onDelete,
                      tooltip: l10n.delete,
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: spacingSmall,
        vertical: spacingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: chipIcon, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: spacingExtraSmall),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTriggerIcon() {
    if (automation.triggers.isEmpty) return Icons.auto_awesome;

    final firstTrigger = automation.triggers.first;
    return firstTrigger.when(
      time: (timeOfDay, weekdays) => Icons.schedule,
      cron: (expression) => Icons.event_repeat,
      sensorThreshold: (sensorKey, op, value) => Icons.sensors,
    );
  }

  String _getTriggerDescription(BuildContext context) {
    if (automation.triggers.isEmpty) {
      return AppLocalizations.of(context).automationNoTrigger;
    }

    final descriptions = automation.triggers
        .map((trigger) => formatTriggerDescription(context, trigger))
        .toList();
    return descriptions.join(', ');
  }
}
