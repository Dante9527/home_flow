/// 場景卡片
///
/// 顯示場景資訊和快速操作的卡片元件
library;

import 'package:flutter/material.dart';

import '../../../config/tokens/ui_tokens.dart';
import '../../../domain/models/scene.dart';
import '../../../l10n/app_localizations.dart';

/// 場景卡片
///
/// 顯示單一場景的資訊,包含:
/// - 場景名稱和描述
/// - 動作數量
/// - 執行按鈕
///
/// 參數:
/// - [scene] 場景資料
/// - [onTap] 點擊卡片的回調
/// - [onExecute] 執行場景的回調
/// - [isExecuting] 是否正在執行中
///
/// 範例:
/// ```dart
/// SceneCard(
///   scene: scene,
///   onTap: () => context.push(RoutePaths.sceneDetailWithId(scene.id)),
///   onExecute: () => viewModel.executeScene(scene.id),
/// )
/// ```
class SceneCard extends StatelessWidget {
  /// 場景資料
  final Scene scene;

  /// 點擊回調
  final VoidCallback? onTap;

  /// 執行場景回調
  final VoidCallback? onExecute;

  /// 是否正在執行中
  final bool isExecuting;

  const SceneCard({
    super.key,
    required this.scene,
    this.onTap,
    this.onExecute,
    this.isExecuting = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Card(
      elevation: elevationLowest,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(spacingBase),
          child: Row(
            children: [
              // 場景圖示
              Container(
                width: icon3_5xl,
                height: icon3_5xl,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(cardRadius),
                ),
                child: Icon(
                  Icons.play_circle_outline,
                  color: theme.colorScheme.onPrimaryContainer,
                  size: iconExtraLarge,
                ),
              ),
              const SizedBox(width: spacingBase),

              // 場景資訊
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scene.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: fontWeightSemiBold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: spacingExtraSmall),
                    if (scene.description != null) ...[
                      Text(
                        scene.description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: spacingExtraSmall),
                    ],
                    Row(
                      children: [
                        Icon(
                          Icons.auto_fix_high,
                          size: iconSmall,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(width: spacingExtraSmall),
                        Text(
                          s.sceneActionsCount(scene.actions.length),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 執行按鈕
              const SizedBox(width: spacingSmall),
              _ExecuteButton(onExecute: onExecute, isExecuting: isExecuting),
            ],
          ),
        ),
      ),
    );
  }
}

/// 執行按鈕
class _ExecuteButton extends StatelessWidget {
  final VoidCallback? onExecute;
  final bool isExecuting;

  const _ExecuteButton({required this.onExecute, required this.isExecuting});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return IconButton.filled(
      onPressed: isExecuting ? null : onExecute,
      icon: isExecuting
          ? SizedBox(
              width: iconBase,
              height: iconBase,
              child: CircularProgressIndicator(
                strokeWidth: progressIndicatorStrokeWidth,
                color: theme.colorScheme.onPrimary,
              ),
            )
          : const Icon(Icons.play_arrow),
      tooltip: s.sceneExecute,
    );
  }
}

/// 場景列表項
///
/// 用於列表佈局的緊湊型場景卡片。
class SceneListTile extends StatelessWidget {
  /// 場景資料
  final Scene scene;

  /// 點擊回調
  final VoidCallback? onTap;

  /// 執行場景回調
  final VoidCallback? onExecute;

  /// 是否正在執行中
  final bool isExecuting;

  const SceneListTile({
    super.key,
    required this.scene,
    this.onTap,
    this.onExecute,
    this.isExecuting = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Card(
      elevation: elevationNone,
      color: theme.colorScheme.surfaceContainerLow,
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: icon2xl,
          height: icon2xl,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(chipRadius),
          ),
          child: Icon(
            Icons.play_circle_outline,
            color: theme.colorScheme.onPrimaryContainer,
            size: iconBase,
          ),
        ),
        title: Text(
          scene.name,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: fontWeightSemiBold,
          ),
        ),
        subtitle: Text(
          scene.description ?? s.sceneActionsCount(scene.actions.length),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: isExecuting
            ? SizedBox(
                width: iconLarge,
                height: iconLarge,
                child: CircularProgressIndicator(
                  strokeWidth: progressIndicatorStrokeWidth,
                ),
              )
            : IconButton(
                icon: const Icon(Icons.play_arrow),
                onPressed: onExecute,
                tooltip: s.sceneExecute,
              ),
      ),
    );
  }
}
