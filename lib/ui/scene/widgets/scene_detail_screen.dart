/// 場景詳情畫面
///
/// 顯示單一場景的詳細資訊和動作列表
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/tokens/ui_tokens.dart';
import '../../../data/repositories/scene_repository_impl.dart';
import '../../../domain/models/enums.dart';
import '../../../domain/models/scene.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/error_view.dart';
import '../../shared/section_header.dart';
import '../../shared/skeletons/skeleton_container.dart';
import '../../shared/skeletons/skeleton_loader.dart';
import '../view_models/scene_list_view_model.dart';

/// 場景詳情畫面
///
/// 顯示單一場景的詳細資訊,包含:
/// - 場景名稱和描述
/// - 動作列表
/// - 編輯和刪除功能
///
/// 參數:
/// - [sceneId] 場景 ID
class SceneDetailScreen extends ConsumerStatefulWidget {
  /// 場景 ID
  final String sceneId;

  const SceneDetailScreen({super.key, required this.sceneId});

  @override
  ConsumerState<SceneDetailScreen> createState() => _SceneDetailScreenState();
}

class _SceneDetailScreenState extends ConsumerState<SceneDetailScreen> {
  bool _isExecuting = false;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    return FutureBuilder<Scene?>(
      future: _loadScene(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _SceneDetailSkeleton(title: s.sceneDetail);
        }

        if (snapshot.hasError || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: Text(s.sceneDetail)),
            body: ErrorView(
              message: snapshot.error?.toString() ?? s.sceneNotFound,
              onRetry: () => setState(() {}),
            ),
          );
        }

        return _SceneDetailContent(
          scene: snapshot.data!,
          isExecuting: _isExecuting,
          onExecute: _handleExecute,
          onEdit: _handleEdit,
          onDelete: _handleDelete,
        );
      },
    );
  }

  Future<Scene?> _loadScene() async {
    final repository = await ref.read(sceneRepositoryProvider.future);
    final result = await repository.getScene(widget.sceneId);
    return result.fold(onOk: (scene) => scene, onError: (error) => throw error);
  }

  Future<void> _handleExecute(String sceneId) async {
    final s = AppLocalizations.of(context);

    setState(() => _isExecuting = true);

    final success = await ref
        .read(sceneListViewModelProvider.notifier)
        .executeScene(sceneId);

    if (mounted) {
      setState(() => _isExecuting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? s.sceneExecuteSuccess : s.sceneExecuteFailed),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleEdit(String sceneId) {
    context.push(RoutePaths.sceneEditWithId(sceneId));
  }

  Future<void> _handleDelete(String sceneId, String sceneName) async {
    final s = AppLocalizations.of(context);

    final confirmed = await showConfirmDialog(
      context,
      title: s.sceneDelete,
      message: '確定要刪除「$sceneName」嗎？此操作無法復原。',
      confirmText: s.delete,
      isDangerous: true,
    );

    if (confirmed == true && mounted) {
      final success = await ref
          .read(sceneListViewModelProvider.notifier)
          .deleteScene(sceneId);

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
}

/// 場景詳情內容
class _SceneDetailContent extends StatelessWidget {
  final Scene scene;
  final bool isExecuting;
  final Future<void> Function(String sceneId) onExecute;
  final void Function(String sceneId) onEdit;
  final Future<void> Function(String sceneId, String sceneName) onDelete;

  const _SceneDetailContent({
    required this.scene,
    required this.isExecuting,
    required this.onExecute,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.sceneDetail),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => onEdit(scene.id),
            tooltip: s.sceneEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => onDelete(scene.id, scene.name),
            tooltip: s.sceneDelete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(spacingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 場景標題
            _SceneHeader(scene: scene),
            const SizedBox(height: spacingExtraLarge),

            // 動作列表
            SectionHeader(
              title: s.sceneActions,
              subtitle: s.sceneActionsCount(scene.actions.length),
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: spacingMedium),
            Card(
              margin: EdgeInsets.zero,
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: scene.actions.length,
                separatorBuilder: (context, index) =>
                    const Divider(height: dividerHeightThin),
                itemBuilder: (context, index) {
                  final action = scene.actions[index];
                  return _ActionListTile(action: action, order: index + 1);
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(spacingBase),
          child: FilledButton.icon(
            onPressed: isExecuting ? null : () => onExecute(scene.id),
            icon: isExecuting
                ? SizedBox(
                    width: iconBase,
                    height: iconBase,
                    child: CircularProgressIndicator(
                      strokeWidth: borderWidthMedium,
                      color: theme.colorScheme.onPrimary,
                    ),
                  )
                : const Icon(Icons.play_arrow),
            label: Text(isExecuting ? s.sceneExecuting : s.sceneExecute),
          ),
        ),
      ),
    );
  }
}

/// 場景標題
class _SceneHeader extends StatelessWidget {
  final Scene scene;

  const _SceneHeader({required this.scene});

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
        borderRadius: BorderRadius.circular(radiusExtraLarge),
      ),
      child: Row(
        children: [
          Container(
            width: icon4xl,
            height: icon4xl,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(radiusExtraLarge),
            ),
            child: Icon(
              Icons.play_circle_outline,
              color: theme.colorScheme.onPrimary,
              size: iconExtraLarge,
            ),
          ),
          const SizedBox(width: spacingBase),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scene.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: fontWeightBold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                if (scene.description != null) ...[
                  const SizedBox(height: spacingExtraSmall),
                  Text(
                    scene.description!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer.withValues(
                        alpha: opacity80,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 動作列表項
class _ActionListTile extends StatelessWidget {
  final SceneAction action;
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
        _getCommandDescription(action),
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

  String _getCommandDescription(SceneAction action) {
    // Note: This method doesn't have access to BuildContext in this static context
    // The command descriptions should be shown using the same pattern as in the UI layer
    return switch (action.command) {
      CommandType.toggle => 'Toggle',
      CommandType.setLevel =>
        'Set brightness: ${action.payload['level'] ?? 0}%',
      CommandType.setMode => 'Set mode: ${action.payload['mode'] ?? 'N/A'}',
    };
  }
}

/// 場景詳情骨架屏
class _SceneDetailSkeleton extends StatelessWidget {
  final String title;

  const _SceneDetailSkeleton({required this.title});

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
                            width: skeletonSettingWidthExtraLarge,
                            height: iconMedium,
                            borderRadius: radiusSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: spacingExtraLarge),

              // 動作列表骨架
              SkeletonContainer(
                width: skeletonWidthLarge,
                height: iconBase,
                borderRadius: radiusSmall,
              ),
              const SizedBox(height: spacingMedium),
              ...List.generate(
                3,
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
                                width: skeletonLabelWidth,
                                height: iconMedium,
                                borderRadius: radiusSmall,
                              ),
                              const SizedBox(height: spacingSmall),
                              SkeletonContainer(
                                width: skeletonSettingWidthSmall,
                                height: iconExtraSmall,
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
