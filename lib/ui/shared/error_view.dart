/// 錯誤視圖
///
/// 提供統一的錯誤顯示元件,支援重試功能
library;

import 'package:flutter/material.dart';

import '../../config/tokens/ui_tokens.dart';

/// 錯誤視圖
///
/// 顯示錯誤訊息和重試按鈕的統一元件。
/// 適用於 AsyncValue.error 狀態的顯示。
///
/// 參數:
/// - [message] 錯誤訊息
/// - [icon] 錯誤圖示,預設為 error_outline
/// - [onRetry] 重試回調函數,可選
///
/// 範例:
/// ```dart
/// asyncValue.when(
///   data: (data) => ContentWidget(data: data),
///   loading: () => LoadingWidget(),
///   error: (error, stack) => ErrorView(
///     message: error.toString(),
///     onRetry: () => ref.invalidate(provider),
///   ),
/// )
/// ```
class ErrorView extends StatelessWidget {
  /// 錯誤訊息
  final String message;

  /// 錯誤圖示
  final IconData icon;

  /// 重試回調函數
  final VoidCallback? onRetry;

  const ErrorView({
    super.key,
    required this.message,
    this.icon = Icons.error_outline,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(spacingExtraLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: icon4xl, color: theme.colorScheme.error),
              const SizedBox(height: spacingBase),
              Text(
                '發生錯誤',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: fontWeightBold,
                ),
              ),
              const SizedBox(height: spacingSmall),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: spacingExtraLarge),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('重試'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 空狀態視圖
///
/// 顯示空資料狀態的統一元件。
///
/// 參數:
/// - [message] 空狀態訊息
/// - [icon] 空狀態圖示,預設為 inbox_outlined
/// - [action] 動作按鈕,可選
///
/// 範例:
/// ```dart
/// if (items.isEmpty) {
///   return EmptyStateView(
///     message: '目前沒有設備',
///     action: FilledButton(
///       onPressed: () => context.push('/add-device'),
///       child: Text('新增設備'),
///     ),
///   );
/// }
/// ```
class EmptyStateView extends StatelessWidget {
  /// 空狀態訊息
  final String message;

  /// 空狀態圖示
  final IconData icon;

  /// 動作按鈕
  final Widget? action;

  const EmptyStateView({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(spacingExtraLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: icon4xl, color: theme.colorScheme.outline),
            const SizedBox(height: spacingBase),
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: spacingExtraLarge),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
