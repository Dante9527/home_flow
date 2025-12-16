/// 時間格式化工具
///
/// 提供相對時間的本地化格式化功能
library;

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

/// 格式化相對時間為本地化字串
///
/// 根據時間差異，返回相應的相對時間表示:
/// - 小於 1 分鐘: "剛剛"
/// - 小於 1 小時: "X 分鐘前"
/// - 小於 1 天: "X 小時前"
/// - 小於 1 個月: "X 天前"
/// - 小於 1 年: "X 個月前"
/// - 其他: "X 年前"
///
/// 參數:
/// - [context] BuildContext,用於取得 AppLocalizations
/// - [dateTime] 要格式化的時間
///
/// 返回:
/// - 本地化的相對時間字串
///
/// 範例:
/// ```dart
/// final text = formatRelativeTime(
///   context,
///   DateTime.now().subtract(Duration(minutes: 5))
/// );
/// // 中文: "5 分鐘前"
/// // 英文: "5 minutes ago"
/// ```
String formatRelativeTime(BuildContext context, DateTime dateTime) {
  final l10n = AppLocalizations.of(context);
  final now = DateTime.now();
  final difference = now.difference(dateTime);

  if (difference.inSeconds < 60) {
    return l10n.dateJustNow;
  } else if (difference.inMinutes < 60) {
    return l10n.dateMinutesAgo(difference.inMinutes);
  } else if (difference.inHours < 24) {
    return l10n.dateHoursAgo(difference.inHours);
  } else if (difference.inDays < 30) {
    return l10n.dateDaysAgo(difference.inDays);
  } else if (difference.inDays < 365) {
    return l10n.dateMonthsAgo((difference.inDays / 30).floor());
  } else {
    return l10n.dateYearsAgo((difference.inDays / 365).floor());
  }
}
