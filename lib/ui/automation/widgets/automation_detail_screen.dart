/// 自動化詳情畫面
///
/// 顯示單一自動化規則的詳細資訊,包含觸發器、條件和動作列表
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/tokens/ui_tokens.dart';
import '../../../data/repositories/automation_repository_impl.dart';
import '../../../domain/models/automation.dart';
import '../../../domain/models/enums.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/error_view.dart';
import '../../shared/section_header.dart';
import '../../shared/skeletons/skeleton_container.dart';
import '../../shared/skeletons/skeleton_loader.dart';
import '../view_models/automation_list_view_model.dart';

/// 自動化詳情畫面
///
/// 顯示單一自動化的詳細資訊,包含:
/// - 自動化名稱和狀態
/// - 觸發器列表
/// - 條件列表
/// - 動作列表
/// - 編輯和刪除功能
///
/// 參數:
/// - [automationId] 自動化 ID
class AutomationDetailScreen extends ConsumerStatefulWidget {
  /// 自動化 ID
  final String automationId;

  const AutomationDetailScreen({super.key, required this.automationId});

  @override
  ConsumerState<AutomationDetailScreen> createState() =>
      _AutomationDetailScreenState();
}

class _AutomationDetailScreenState
    extends ConsumerState<AutomationDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    return FutureBuilder<Automation?>(
      future: _loadAutomation(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _AutomationDetailSkeleton(title: s.automationDetail);
        }

        if (snapshot.hasError || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: Text(s.automationDetail)),
            body: ErrorView(
              message: snapshot.error?.toString() ?? s.errorAutomationNotFound,
              onRetry: () => setState(() {}),
            ),
          );
        }

        return _AutomationDetailContent(
          automation: snapshot.data!,
          onEdit: _handleEdit,
          onDelete: _handleDelete,
          onToggleEnabled: _handleToggleEnabled,
        );
      },
    );
  }

  Future<Automation?> _loadAutomation() async {
    final repository = await ref.read(automationRepositoryProvider.future);
    final result = await repository.getAutomation(widget.automationId);
    return result.fold(
      onOk: (automation) => automation,
      onError: (error) => throw error,
    );
  }

  void _handleEdit(String automationId) {
    context.push(RoutePaths.automationEditWithId(automationId));
  }

  Future<void> _handleDelete(String automationId, String automationName) async {
    final s = AppLocalizations.of(context);

    final confirmed = await showConfirmDialog(
      context,
      title: s.automationDelete,
      message: s.automationDeleteConfirmMessage(automationName),
      confirmText: s.delete,
      isDangerous: true,
    );

    if (confirmed == true && mounted) {
      final success = await ref
          .read(automationListViewModelProvider.notifier)
          .deleteAutomation(automationId);

      if (mounted) {
        if (success) {
          context.pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(s.sceneDeleteFailed),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleToggleEnabled(String automationId) async {
    final success = await ref
        .read(automationListViewModelProvider.notifier)
        .toggleEnabled(automationId);

    if (mounted && success) {
      setState(() {}); // 重新載入
    }
  }
}

/// 自動化詳情內容
class _AutomationDetailContent extends StatelessWidget {
  final Automation automation;
  final void Function(String automationId) onEdit;
  final Future<void> Function(String automationId, String automationName)
  onDelete;
  final Future<void> Function(String automationId) onToggleEnabled;

  const _AutomationDetailContent({
    required this.automation,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.automationDetailTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => onEdit(automation.id),
            tooltip: s.automationDetailEditTooltip,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => onDelete(automation.id, automation.name),
            tooltip: s.automationDetailDeleteTooltip,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 自動化標題
            _AutomationHeader(
              automation: automation,
              onToggleEnabled: () => onToggleEnabled(automation.id),
            ),
            const SizedBox(height: spacingExtraLarge),

            // 觸發器列表
            SectionHeader(
              title: AppLocalizations.of(
                context,
              ).automationDetailTriggersHeader,
              subtitle: AppLocalizations.of(
                context,
              ).automationTriggersCount(automation.triggers.length),
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: spacingMedium),
            Card(
              margin: EdgeInsets.zero,
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: automation.triggers.length,
                separatorBuilder: (context, index) =>
                    const Divider(height: dividerHeightThin),
                itemBuilder: (context, index) {
                  final trigger = automation.triggers[index];
                  return _TriggerListTile(trigger: trigger, order: index + 1);
                },
              ),
            ),

            // 條件列表 (若有)
            if (automation.conditions.isNotEmpty) ...[
              const SizedBox(height: spacingExtraLarge),
              SectionHeader(
                title: AppLocalizations.of(
                  context,
                ).automationDetailConditionsHeader,
                subtitle: AppLocalizations.of(
                  context,
                ).automationConditionsCount(automation.conditions.length),
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: spacingMedium),
              Card(
                margin: EdgeInsets.zero,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: automation.conditions.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: dividerHeightThin),
                  itemBuilder: (context, index) {
                    final condition = automation.conditions[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.tertiaryContainer,
                        child: Icon(
                          Icons.filter_alt,
                          color: theme.colorScheme.onTertiaryContainer,
                          size: iconBase,
                        ),
                      ),
                      title: Text(condition.key),
                      subtitle: Text(
                        AppLocalizations.of(
                          context,
                        ).automationDetailConditionExpected(
                          condition.expected.toString(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],

            // 動作列表
            const SizedBox(height: spacingExtraLarge),
            SectionHeader(
              title: AppLocalizations.of(context).automationDetailActionsHeader,
              subtitle: AppLocalizations.of(
                context,
              ).automationActionsCount(automation.actions.length),
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: spacingMedium),
            Card(
              margin: EdgeInsets.zero,
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: automation.actions.length,
                separatorBuilder: (context, index) =>
                    const Divider(height: dividerHeightThin),
                itemBuilder: (context, index) {
                  final action = automation.actions[index];
                  return _ActionListTile(action: action, order: index + 1);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 自動化標題
class _AutomationHeader extends StatelessWidget {
  final Automation automation;
  final VoidCallback onToggleEnabled;

  const _AutomationHeader({
    required this.automation,
    required this.onToggleEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = automation.enabled;

    final s = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(spacingLarge),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            isEnabled
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surfaceContainerHighest,
            isEnabled
                ? theme.colorScheme.primaryContainer.withValues(
                    alpha: opacityVeryHeavy,
                  )
                : theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: opacityVeryHeavy,
                  ),
          ],
        ),
        borderRadius: BorderRadius.circular(dialogRadius),
      ),
      child: Row(
        children: [
          Container(
            width: automationHeaderIcon,
            height: automationHeaderIcon,
            decoration: BoxDecoration(
              color: isEnabled
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
              borderRadius: BorderRadius.circular(radiusExtraLarge),
            ),
            child: Icon(
              Icons.auto_awesome,
              color: isEnabled
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.surface,
              size: circleAvatarIcon,
            ),
          ),
          const SizedBox(width: spacingBase),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  automation.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: fontWeightBold,
                    color: isEnabled
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: spacingExtraSmall),
                Text(
                  isEnabled
                      ? s.automationDetailStatusEnabled
                      : s.automationDetailStatusDisabled,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isEnabled
                        ? theme.colorScheme.onPrimaryContainer.withValues(
                            alpha: opacity80,
                          )
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: isEnabled, onChanged: (_) => onToggleEnabled()),
        ],
      ),
    );
  }
}

/// 觸發器列表項
class _TriggerListTile extends StatelessWidget {
  final Trigger trigger;
  final int order;

  const _TriggerListTile({required this.trigger, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.secondaryContainer,
        child: Icon(
          _getTriggerIcon(),
          color: theme.colorScheme.onSecondaryContainer,
          size: iconBase,
        ),
      ),
      title: Text(
        _getTriggerTitle(context),
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: fontWeightSemiBold,
        ),
      ),
      subtitle: Text(
        _getTriggerDescription(context),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  IconData _getTriggerIcon() {
    return trigger.when(
      time: (timeOfDay, weekdays) => Icons.schedule,
      cron: (expression) => Icons.event_repeat,
      sensorThreshold: (sensorKey, op, value) => Icons.sensors,
    );
  }

  String _getTriggerTitle(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return trigger.when(
      time: (timeOfDay, weekdays) => l10n.automationTriggerTypeTime,
      cron: (expression) => l10n.automationTriggerTypeCron,
      sensorThreshold: (sensorKey, op, value) =>
          l10n.automationTriggerTypeSensor,
    );
  }

  String _getTriggerDescription(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return trigger.when(
      time: (timeOfDay, weekdays) {
        if (weekdays.isEmpty) {
          return '${l10n.automationWeekdayEveryDay} $timeOfDay';
        }
        final weekdayStr = _formatWeekdays(weekdays, context);
        return '$weekdayStr $timeOfDay';
      },
      cron: (expression) => expression,
      sensorThreshold: (sensorKey, operator, value) =>
          '$sensorKey $operator $value',
    );
  }

  String _formatWeekdays(List<int> weekdays, BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (weekdays.length == 7) return l10n.automationWeekdayEveryDay;
    if (weekdays.length == 5 && weekdays.every((d) => d >= 1 && d <= 5)) {
      return l10n.automationWeekdayWorkdays;
    }
    if (weekdays.length == 2 && weekdays.contains(6) && weekdays.contains(7)) {
      return l10n.automationWeekdayWeekend;
    }

    // 使用 l10n 星期名稱
    return weekdays
        .map((d) {
          return switch (d) {
            1 => l10n.triggerWeekdayMon,
            2 => l10n.triggerWeekdayTue,
            3 => l10n.triggerWeekdayWed,
            4 => l10n.triggerWeekdayThu,
            5 => l10n.triggerWeekdayFri,
            6 => l10n.triggerWeekdaySat,
            7 => l10n.triggerWeekdaySun,
            _ => '',
          };
        })
        .where((s) => s.isNotEmpty)
        .join(', ');
  }
}

/// 動作列表項
class _ActionListTile extends StatelessWidget {
  final AutomationAction action;
  final int order;

  const _ActionListTile({required this.action, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Text(
          '$order',
          style: TextStyle(
            color: theme.colorScheme.onPrimaryContainer,
            fontWeight: fontWeightBold,
          ),
        ),
      ),
      title: Text(
        action.deviceId,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: fontWeightSemiBold,
        ),
      ),
      subtitle: Text(
        _getCommandDescription(action, context),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: action.delayMs > 0
          ? Chip(
              label: Text('${action.delayMs}ms'),
              labelStyle: theme.textTheme.labelSmall,
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            )
          : null,
    );
  }

  String _getCommandDescription(AutomationAction action, BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (action.command) {
      CommandType.toggle => l10n.automationCommandToggle,
      CommandType.setLevel => l10n.automationCommandSetBrightness(
        (action.payload['level'] as int?) ?? 0,
      ),
      CommandType.setMode => l10n.automationCommandSetMode(
        (action.payload['mode'] as String?) ??
            l10n.automationCommandDefaultValue,
      ),
    };
  }
}

/// 自動化詳情骨架屏
class _AutomationDetailSkeleton extends StatelessWidget {
  final String title;

  const _AutomationDetailSkeleton({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SkeletonLoader(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(spacingBase),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 標題骨架
              Container(
                padding: const EdgeInsets.all(spacingLarge),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(radiusExtraLarge),
                ),
                child: Row(
                  children: [
                    SkeletonContainer(
                      width: icon4xl,
                      height: icon4xl,
                      borderRadius: radiusExtraLarge,
                    ),
                    const SizedBox(width: spacingBase),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonContainer(
                            width: skeletonWidthExtraLarge,
                            height: iconLarge,
                            borderRadius: radiusSmall,
                          ),
                          const SizedBox(height: spacingSmall),
                          SkeletonContainer(
                            width: skeletonChipWidth,
                            height: spacingBase,
                            borderRadius: radiusSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: spacingExtraLarge),

              // 觸發器骨架
              SkeletonContainer(
                width: skeletonWidthLarge,
                height: iconBase,
                borderRadius: radiusSmall,
              ),
              const SizedBox(height: spacingMedium),
              ...List.generate(
                2,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: spacingSmall),
                  child: Container(
                    padding: const EdgeInsets.all(spacingBase),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(radiusMedium),
                    ),
                    child: Row(
                      children: [
                        SkeletonContainer(
                          width: icon2xl,
                          height: icon2xl,
                          borderRadius: iconBase,
                        ),
                        const SizedBox(width: spacingBase),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonContainer(
                                width: skeletonWidthLarge,
                                height: spacingBase,
                                borderRadius: radiusSmall,
                              ),
                              const SizedBox(height: spacingSmall),
                              SkeletonContainer(
                                width: skeletonWidthExtraLarge,
                                height: spacingMedium,
                                borderRadius: radiusSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: spacingExtraLarge),

              // 動作骨架
              SkeletonContainer(
                width: skeletonChipWidth,
                height: iconBase,
                borderRadius: radiusSmall,
              ),
              const SizedBox(height: spacingMedium),
              ...List.generate(
                2,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: spacingSmall),
                  child: Container(
                    padding: const EdgeInsets.all(spacingBase),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(radiusMedium),
                    ),
                    child: Row(
                      children: [
                        SkeletonContainer(
                          width: icon2xl,
                          height: icon2xl,
                          borderRadius: iconBase,
                        ),
                        const SizedBox(width: spacingBase),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonContainer(
                                width: skeletonTitleWidth,
                                height: spacingBase,
                                borderRadius: radiusSmall,
                              ),
                              const SizedBox(height: spacingSmall),
                              SkeletonContainer(
                                width: skeletonChipWidth,
                                height: spacingMedium,
                                borderRadius: radiusSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
