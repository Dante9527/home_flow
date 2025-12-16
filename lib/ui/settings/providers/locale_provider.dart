import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'locale_provider.g.dart';

/// 應用程式語言設定 Notifier
///
/// 管理應用程式的本地化語言狀態，支援：
/// - 跟隨系統語言 (null)
/// - 繁體中文 (zh_TW)
/// - 英文 (en)
///
/// 語言設定會自動儲存到 SharedPreferences，
/// 下次啟動應用時會自動恢復上次的設定。
@riverpod
class LocaleNotifier extends _$LocaleNotifier {
  static const String _localeKey = 'app_locale';

  @override
  Future<Locale?> build() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLocale = prefs.getString(_localeKey);

      if (savedLocale == null) {
        return null; // 跟隨系統
      }

      if (savedLocale == 'system') {
        return null;
      }

      // 解析儲存的 locale 字串
      final parts = savedLocale.split('_');
      if (parts.length == 2) {
        return Locale(parts[0], parts[1]);
      } else if (parts.length == 1) {
        return Locale(parts[0]);
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// 設定應用程式語言
  ///
  /// 參數:
  /// - [locale] 新的語言設定，null 表示跟隨系統語言
  ///
  /// 範例:
  /// ```dart
  /// // 設定為繁體中文
  /// await ref.read(localeNotifierProvider.notifier).setLocale(
  ///   const Locale('zh', 'TW'),
  /// );
  ///
  /// // 跟隨系統語言
  /// await ref.read(localeNotifierProvider.notifier).setLocale(null);
  /// ```
  Future<void> setLocale(Locale? locale) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (locale == null) {
        await prefs.setString(_localeKey, 'system');
      } else {
        final localeString = locale.countryCode != null
            ? '${locale.languageCode}_${locale.countryCode}'
            : locale.languageCode;
        await prefs.setString(_localeKey, localeString);
      }

      state = AsyncData(locale);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }
}
