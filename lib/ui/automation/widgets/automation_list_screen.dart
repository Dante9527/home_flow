/// 自動化列表畫面
///
/// 顯示所有自動化規則的列表
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/tokens/ui_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';
import '../../shared/adaptive_scaffold.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/error_view.dart';
import '../../shared/skeletons/list_skeleton.dart';
import '../view_models/automation_list_view_model.dart';
import 'automation_card.dart';

/// 自動化列表畫面
///
/// 顯示所有自動化規則,支援:
/// - 檢視自動化列表
/// - 切換啟用/停用狀態
/// - 新增自動化
/// - 刪除自動化
class AutomationListScreen extends ConsumerWidget {
  const AutomationListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final automationsAsync = ref.watch(automationListViewModelProvider);
    final s = AppLocalizations.of(context);

    return AdaptiveScaffold(
      currentPath: RoutePaths.automations,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.automationTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => context.push(RoutePaths.automationCreate),
              tooltip: s.automationCreate,
            ),
          ],
        ),
        body: automationsAsync.when(
          data: (automations) {
            if (automations.isEmpty) {
              return _EmptyAutomationView(
                onCreatePressed: () =>
                    context.push(RoutePaths.automationCreate),
              );
            }

            return RefreshIndicator(
              onRefresh: () =>
                  ref.read(automationListViewModelProvider.notifier).refresh(),
              child: ListView.builder(
                padding: const EdgeInsets.all(spacingBase),
                itemCount: automations.length,
                itemBuilder: (context, index) {
                  final automation = automations[index];
                  return AutomationCard(
                    automation: automation,
                    onTap: () => context.push(
                      RoutePaths.automationDetailWithId(automation.id),
                    ),
                    onToggleEnabled: () =>
                        _handleToggleEnabled(ref, automation.id),
                    onDelete: () => _handleDelete(
                      context,
                      ref,
                      automation.id,
                      automation.name,
                    ),
                  );
                },
              ),
            );
          },
          loading: () => const ListSkeleton(
            itemCount: 5,
            hasLeading: true,
            hasTrailing: true,
            hasSubtitle: true,
          ),
          error: (error, stackTrace) => ErrorView(
            message: error.toString(),
            onRetry: () =>
                ref.read(automationListViewModelProvider.notifier).refresh(),
          ),
        ),
      ),
    );
  }

  Future<void> _handleToggleEnabled(WidgetRef ref, String automationId) async {
    await ref
        .read(automationListViewModelProvider.notifier)
        .toggleEnabled(automationId);
  }

  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    String automationId,
    String automationName,
  ) async {
    final s = AppLocalizations.of(context);

    final confirmed = await showConfirmDialog(
      context,
      title: s.automationDelete,
      message: s.automationDeleteConfirmMessage(automationName),
      confirmText: s.delete,
      isDangerous: true,
    );

    if (confirmed == true && context.mounted) {
      final success = await ref
          .read(automationListViewModelProvider.notifier)
          .deleteAutomation(automationId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? s.automationCreated : s.sceneDeleteFailed),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

/// 空狀態視圖
class _EmptyAutomationView extends StatelessWidget {
  final VoidCallback onCreatePressed;

  const _EmptyAutomationView({required this.onCreatePressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(spacingExtraLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_awesome_outlined,
              size: iconCard,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: spacingExtraLarge),
            Text(
              s.automationEmptyTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: spacingSmall),
            Text(
              s.automationEmptyDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: spacingExtraLarge),
            FilledButton.icon(
              onPressed: onCreatePressed,
              icon: const Icon(Icons.add),
              label: Text(s.automationCreate),
            ),
          ],
        ),
      ),
    );
  }
}
