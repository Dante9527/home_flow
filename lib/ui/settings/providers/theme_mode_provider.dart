/// 主題模式提供者
///
/// 管理應用程式的主題模式設定 (淺色/深色/系統)
library;

import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_mode_provider.g.dart';

/// 主題模式偏好設定鍵
const _themeModeKey = 'theme_mode';

/// 主題模式提供者
///
/// 從 SharedPreferences 讀取和儲存主題模式設定。
///
/// 範例:
/// ```dart
/// final themeMode = ref.watch(themeModeProvider);
/// ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
/// ```
@riverpod
class ThemeModeNotifier extends _$ThemeModeNotifier {
  @override
  ThemeMode build() {
    // 從 SharedPreferences 載入儲存的主題模式
    _loadThemeMode();
    return ThemeMode.system;
  }

  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeIndex = prefs.getInt(_themeModeKey);
      if (modeIndex != null && modeIndex < ThemeMode.values.length) {
        state = ThemeMode.values[modeIndex];
      }
    } catch (e) {
      // 載入失敗時使用預設值
    }
  }

  /// 設定主題模式
  ///
  /// 參數:
  /// - [mode] 新的主題模式
  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeModeKey, mode.index);
    } catch (e) {
      // 儲存失敗時靜默處理
    }
  }
}
