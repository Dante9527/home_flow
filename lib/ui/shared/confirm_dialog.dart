/// 確認對話框
///
/// 提供統一的確認對話框元件，支援危險操作樣式
library;

import 'package:flutter/material.dart';

/// 顯示確認對話框
///
/// 顯示一個帶有確認和取消按鈕的對話框，用於確認用戶操作。
///
/// 參數:
/// - [context] BuildContext
/// - [title] 對話框標題
/// - [message] 對話框訊息
/// - [confirmText] 確認按鈕文字，預設為「確認」
/// - [cancelText] 取消按鈕文字，預設為「取消」
/// - [isDangerous] 是否為危險操作，會將確認按鈕顯示為紅色
///
/// 返回:
/// - `true` 如果用戶點擊確認
/// - `false` 如果用戶點擊取消
/// - `null` 如果用戶關閉對話框
///
/// 範例:
/// ```dart
/// final confirmed = await showConfirmDialog(
///   context,
///   title: '刪除場景',
///   message: '確定要刪除此場景嗎？此操作無法復原。',
///   confirmText: '刪除',
///   isDangerous: true,
/// );
///
/// if (confirmed == true) {
///   // 執行刪除操作
/// }
/// ```
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = '確認',
  String cancelText = '取消',
  bool isDangerous = false,
}) async {
  return showDialog<bool>(
    context: context,
    builder: (context) => ConfirmDialog(
      title: title,
      message: message,
      confirmText: confirmText,
      cancelText: cancelText,
      isDangerous: isDangerous,
    ),
  );
}

/// 確認對話框元件
///
/// 顯示標題、訊息和確認/取消按鈕的對話框。
class ConfirmDialog extends StatelessWidget {
  /// 對話框標題
  final String title;

  /// 對話框訊息
  final String message;

  /// 確認按鈕文字
  final String confirmText;

  /// 取消按鈕文字
  final String cancelText;

  /// 是否為危險操作
  final bool isDangerous;

  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = '確認',
    this.cancelText = '取消',
    this.isDangerous = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(title),
      content: Text(
        message,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelText),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: isDangerous
              ? FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                )
              : null,
          child: Text(confirmText),
        ),
      ],
    );
  }
}
