/// 自動化格式化工具
///
/// 提供自動化相關的格式化功能,包含星期、觸發器描述等
library;

import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart';
import '../../../domain/models/automation.dart';
import '../../../l10n/app_localizations.dart';

/// 格式化星期列表為本地化字串
///
/// 根據星期索引列表返回相應的描述:
/// - 空列表或全週: "每天"/"Every Day"
/// - 工作日 (1-5): "工作日"/"Workdays"
/// - 週末 (6-7): "週末"/"Weekend"
/// - 其他: "週一, 週二..." 逗號分隔
///
/// 參數:
/// - [context] BuildContext,用於取得本地化資源
/// - [weekdays] 星期索引列表 (1-7 對應週一到週日)
///
/// 返回:
/// - 格式化後的星期描述字串
String formatWeekdays(BuildContext context, List<int> weekdays) {
  final l10n = AppLocalizations.of(context);

  if (weekdays.isEmpty || weekdays.length == fullWeekIndexes.length) {
    return l10n.automationWeekdayEveryDay;
  }

  if (_isWorkdays(weekdays)) {
    return l10n.automationWeekdayWorkdays;
  }

  if (_isWeekend(weekdays)) {
    return l10n.automationWeekdayWeekend;
  }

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

/// 格式化觸發器描述
///
/// 參數:
/// - [context] BuildContext,用於取得本地化資源
/// - [trigger] 觸發器對象
///
/// 返回:
/// - 格式化後的觸發器描述字串
String formatTriggerDescription(BuildContext context, Trigger trigger) {
  final l10n = AppLocalizations.of(context);

  return trigger.when(
    time: (timeOfDay, weekdays) {
      if (weekdays.isEmpty) {
        return '${l10n.automationWeekdayEveryDay} $timeOfDay';
      }
      final weekdayStr = formatWeekdays(context, weekdays);
      return '$weekdayStr $timeOfDay';
    },
    cron: (expression) => expression,
    sensorThreshold: (sensorKey, operator, value) =>
        '$sensorKey $operator $value',
  );
}

/// 格式化觸發器標題
///
/// 參數:
/// - [context] BuildContext,用於取得本地化資源
/// - [trigger] 觸發器對象
///
/// 返回:
/// - 格式化後的觸發器標題字串
String formatTriggerTitle(BuildContext context, Trigger trigger) {
  final l10n = AppLocalizations.of(context);

  return trigger.when(
    time: (_, _) => l10n.automationTriggerTypeTime,
    cron: (_) => l10n.automationTriggerTypeCron,
    sensorThreshold: (_, _, _) => l10n.automationTriggerTypeSensor,
  );
}

/// 獲取觸發器圖標
///
/// 參數:
/// - [trigger] 觸發器對象
///
/// 返回:
/// - 對應的圖標資料
IconData getTriggerIcon(Trigger trigger) {
  return trigger.when(
    time: (_, _) => Icons.schedule,
    cron: (_) => Icons.event_repeat,
    sensorThreshold: (_, _, _) => Icons.sensors,
  );
}

// ============================================
// 私有輔助方法
// ============================================

bool _isWorkdays(List<int> weekdays) {
  if (weekdays.length != workdayIndexes.length) return false;
  return weekdays.every((d) => workdayIndexes.contains(d));
}

bool _isWeekend(List<int> weekdays) {
  if (weekdays.length != weekendIndexes.length) return false;
  return weekdays.every((d) => weekendIndexes.contains(d));
}
