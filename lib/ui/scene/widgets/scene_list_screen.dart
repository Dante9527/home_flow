/// 場景列表畫面
///
/// 顯示所有場景的列表頁面
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/responsive/breakpoints.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';
import '../../shared/adaptive_scaffold.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/error_view.dart';
import '../../shared/responsive_builder.dart';
import '../../shared/section_header.dart';
import '../../shared/skeletons/card_skeleton.dart';
import '../../shared/skeletons/list_skeleton.dart';
import '../view_models/scene_list_view_model.dart';
import 'scene_card.dart';

/// 場景列表畫面
///
/// 顯示所有場景的列表,支援:
/// - 執行場景
/// - 新增場景
/// - 刪除場景
///
/// 支援響應式佈局:
/// - 手機: 單欄列表
/// - 平板: 雙欄網格
/// - 桌面: 三欄網格
///
/// 範例:
/// ```dart
/// GoRoute(
///   path: RoutePaths.scenes,
///   builder: (context, state) => const SceneListScreen(),
/// )
/// ```
class SceneListScreen extends ConsumerStatefulWidget {
  const SceneListScreen({super.key});

  @override
  ConsumerState<SceneListScreen> createState() => _SceneListScreenState();
}

class _SceneListScreenState extends ConsumerState<SceneListScreen> {
  final Set<String> _executingScenes = {};

  @override
  Widget build(BuildContext context) {
    final scenesAsync = ref.watch(sceneListViewModelProvider);
    final s = AppLocalizations.of(context);

    return AdaptiveScaffold(
      currentPath: RoutePaths.scenes,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.sceneTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => context.push(RoutePaths.sceneCreate),
              tooltip: s.sceneCreate,
            ),
          ],
        ),
        body: scenesAsync.when(
          data: (scenes) => scenes.isEmpty
              ? const _EmptySceneList()
              : _SceneListContent(
                  scenes: scenes,
                  executingScenes: _executingScenes,
                  onExecute: _handleExecute,
                  onDelete: _handleDelete,
                  onRefresh: () =>
                      ref.read(sceneListViewModelProvider.notifier).refresh(),
                ),
          loading: () => ResponsiveBuilder(
            mobile: (context) => const ListSkeleton(
              itemCount: 5,
              hasLeading: true,
              hasTrailing: true,
              hasSubtitle: true,
            ),
            tablet: (context) => GridSkeleton(
              crossAxisCount: mobileGridColumns,
              itemCount: 6,
              childAspectRatio: sceneCardAspectRatio,
              padding: const EdgeInsets.all(spacingExtraLarge),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (_, _) => const CardSkeleton(),
            ),
            desktop: (context) => GridSkeleton(
              crossAxisCount: tabletGridColumns,
              itemCount: 6,
              childAspectRatio: sceneCardAspectRatio,
              padding: const EdgeInsets.all(spacingExtraLarge),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (_, _) => const CardSkeleton(),
            ),
          ),
          error: (error, stack) => ErrorView(
            message: error.toString(),
            onRetry: () => ref.invalidate(sceneListViewModelProvider),
          ),
        ),
      ),
    );
  }

  Future<void> _handleExecute(String sceneId) async {
    setState(() => _executingScenes.add(sceneId));

    final success = await ref
        .read(sceneListViewModelProvider.notifier)
        .executeScene(sceneId);

    if (mounted) {
      setState(() => _executingScenes.remove(sceneId));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? AppLocalizations.of(context).sceneExecuted
                : AppLocalizations.of(context).sceneExecuteFailed,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleDelete(String sceneId, String sceneName) async {
    final s = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: s.sceneDelete,
      message: s.sceneDeleteConfirmMessage(sceneName),
      confirmText: s.delete,
      isDangerous: true,
    );

    if (confirmed == true && mounted) {
      final success = await ref
          .read(sceneListViewModelProvider.notifier)
          .deleteScene(sceneId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? s.sceneDeleteSuccess : s.sceneDeleteFailed),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

/// 場景列表內容
class _SceneListContent extends StatelessWidget {
  final List<dynamic> scenes;
  final Set<String> executingScenes;
  final Future<void> Function(String sceneId) onExecute;
  final Future<void> Function(String sceneId, String sceneName) onDelete;
  final Future<void> Function() onRefresh;

  const _SceneListContent({
    required this.scenes,
    required this.executingScenes,
    required this.onExecute,
    required this.onDelete,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobile: (context) => _MobileSceneList(
        scenes: scenes,
        executingScenes: executingScenes,
        onExecute: onExecute,
        onDelete: onDelete,
        onRefresh: onRefresh,
      ),
      tablet: (context) => _TabletSceneGrid(
        scenes: scenes,
        executingScenes: executingScenes,
        onExecute: onExecute,
        onDelete: onDelete,
        onRefresh: onRefresh,
        crossAxisCount: mobileGridColumns,
      ),
      desktop: (context) => _TabletSceneGrid(
        scenes: scenes,
        executingScenes: executingScenes,
        onExecute: onExecute,
        onDelete: onDelete,
        onRefresh: onRefresh,
        crossAxisCount: tabletGridColumns,
      ),
    );
  }
}

/// 手機版場景列表
class _MobileSceneList extends StatelessWidget {
  final List<dynamic> scenes;
  final Set<String> executingScenes;
  final Future<void> Function(String sceneId) onExecute;
  final Future<void> Function(String sceneId, String sceneName) onDelete;
  final Future<void> Function() onRefresh;

  const _MobileSceneList({
    required this.scenes,
    required this.executingScenes,
    required this.onExecute,
    required this.onDelete,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(spacingBase),
        itemCount: scenes.length,
        itemBuilder: (context, index) {
          final scene = scenes[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: spacingMedium),
            child: Dismissible(
              key: Key(scene.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: spacingBase),
                color: Theme.of(context).colorScheme.error,
                child: Icon(
                  Icons.delete,
                  color: Theme.of(context).colorScheme.onError,
                ),
              ),
              confirmDismiss: (_) async {
                await onDelete(scene.id, scene.name);
                return false; // 由 onDelete 處理刪除
              },
              child: SceneCard(
                scene: scene,
                onTap: () =>
                    context.push(RoutePaths.sceneDetailWithId(scene.id)),
                onExecute: () => onExecute(scene.id),
                isExecuting: executingScenes.contains(scene.id),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 平板/桌面版場景網格
class _TabletSceneGrid extends StatelessWidget {
  final List<dynamic> scenes;
  final Set<String> executingScenes;
  final Future<void> Function(String sceneId) onExecute;
  final Future<void> Function(String sceneId, String sceneName) onDelete;
  final Future<void> Function() onRefresh;
  final int crossAxisCount;

  const _TabletSceneGrid({
    required this.scenes,
    required this.executingScenes,
    required this.onExecute,
    required this.onDelete,
    required this.onRefresh,
    required this.crossAxisCount,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(spacingExtraLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: '所有場景',
              subtitle: '${scenes.length} 個場景',
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: spacingBase),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: spacingBase,
                crossAxisSpacing: spacingBase,
                childAspectRatio: sceneCardAspectRatio,
              ),
              itemCount: scenes.length,
              itemBuilder: (context, index) {
                final scene = scenes[index];
                return SceneCard(
                  scene: scene,
                  onTap: () =>
                      context.push(RoutePaths.sceneDetailWithId(scene.id)),
                  onExecute: () => onExecute(scene.id),
                  isExecuting: executingScenes.contains(scene.id),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 空場景列表
class _EmptySceneList extends StatelessWidget {
  const _EmptySceneList();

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
              Icons.play_circle_outline,
              size: icon5xl,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: spacingBase),
            Text(
              s.sceneEmptyTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: spacingSmall),
            Text(
              s.sceneEmptyDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: spacingExtraLarge),
            FilledButton.icon(
              onPressed: () => context.push(RoutePaths.sceneCreate),
              icon: const Icon(Icons.add),
              label: Text(s.sceneCreate),
            ),
          ],
        ),
      ),
    );
  }
}
