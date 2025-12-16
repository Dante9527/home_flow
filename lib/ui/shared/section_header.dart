/// 區塊標題元件
///
/// 提供統一的區塊標題樣式，支援動作按鈕。
library;

import 'package:flutter/material.dart';

import '../../config/tokens/ui_tokens.dart';

/// 區塊標題
///
/// 顯示區塊標題和可選的動作按鈕，用於分隔不同的內容區塊
///
/// 參數:
/// - [title] 標題文字
/// - [subtitle] 副標題文字，可選
/// - [action] 動作元件，如「查看全部」按鈕，可選
/// - [padding] 內邊距，預設為水平 16
///
/// 範例:
/// ```dart
/// SectionHeader(
///   title: '我的場景',
///   subtitle: '快速執行常用設定',
///   action: TextButton(
///     onPressed: () => context.push('/scenes'),
///     child: Text('查看全部'),
///   ),
/// )
/// ```
class SectionHeader extends StatelessWidget {
  /// 標題文字
  final String title;

  /// 副標題文字
  final String? subtitle;

  /// 動作元件
  final Widget? action;

  /// 內邊距
  final EdgeInsetsGeometry padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.padding = const EdgeInsets.symmetric(horizontal: spacingBase),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: fontWeightBold,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: spacingTiny),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}
