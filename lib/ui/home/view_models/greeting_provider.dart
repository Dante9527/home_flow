import 'dart:async';

import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../config/constants/app_constants.dart';
import '../../../l10n/app_localizations.dart';

part 'greeting_provider.g.dart';

/// 問候語類型
enum GreetingType {
  /// 早上 (00:00 - 11:59)
  morning,

  /// 下午 (12:00 - 17:59)
  afternoon,

  /// 晚上 (18:00 - 23:59)
  evening,
}

/// 取得當前問候語類型
///
/// 每分鐘自動更新一次問候語,避免每次 build 都呼叫 DateTime.now()。
///
/// 支援的問候語:
/// - morning (00:00 - 11:59)
/// - afternoon (12:00 - 17:59)
/// - evening (18:00 - 23:59)
///
/// 範例:
/// ```dart
/// final greetingType = ref.watch(greetingProvider);
/// Text(greetingType.localize(context));  // 顯示本地化問候語
/// ```
@riverpod
class GreetingNotifier extends _$GreetingNotifier {
  Timer? _timer;

  @override
  GreetingType build() {
    // 初始化時立即設定問候語類型
    final greetingType = _getGreetingType();

    // 設定定時器,每分鐘更新一次
    // 這樣可以確保問候語在時段變更時自動更新
    _timer = Timer.periodic(greetingUpdateInterval, (_) {
      state = _getGreetingType();
    });

    // 清理時取消定時器
    ref.onDispose(() {
      _timer?.cancel();
    });

    return greetingType;
  }

  /// 根據當前時間取得問候語類型
  GreetingType _getGreetingType() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return GreetingType.morning;
    } else if (hour < 18) {
      return GreetingType.afternoon;
    } else {
      return GreetingType.evening;
    }
  }
}

/// 問候語類型本地化擴展
extension GreetingTypeL10n on GreetingType {
  /// 取得本地化的問候語文字
  String localize(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (this) {
      GreetingType.morning => l10n.greetingMorning,
      GreetingType.afternoon => l10n.greetingNoon,
      GreetingType.evening => l10n.greetingEvening,
    };
  }
}
