/// SharedPreferences 包裝器
///
/// 提供可測試的 SharedPreferences 抽象層，允許在測試中注入 mock 實現來測試異常處理路徑
library;

import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences 包裝器介面
///
/// 抽象 SharedPreferences 的核心操作，使其可被測試替身替換
///
/// 功能:
/// - 字串讀寫 (getString/setString)
/// - 整數讀寫 (getInt/setInt)
/// - 鍵值刪除 (remove)
///
/// 使用範例:
/// ```dart
/// // 生產環境使用預設實現
/// final wrapper = DefaultSharedPreferencesWrapper(prefs);
///
/// // 測試環境使用 mock
/// final mockWrapper = ThrowingSharedPreferencesWrapper(throwOnWrite: true);
/// ```
abstract class SharedPreferencesWrapper {
  /// 讀取字串值
  ///
  /// 參數:
  /// - [key] 鍵名
  ///
  /// 返回:
  /// - 儲存的字串值，若不存在則返回 null
  ///
  /// 拋出:
  /// - [Exception] 當讀取失敗時
  String? getString(String key);

  /// 寫入字串值
  ///
  /// 參數:
  /// - [key] 鍵名
  /// - [value] 要寫入的值
  ///
  /// 返回:
  /// - true 當寫入成功
  ///
  /// 拋出:
  /// - [Exception] 當寫入失敗時
  Future<bool> setString(String key, String value);

  /// 讀取整數值
  ///
  /// 參數:
  /// - [key] 鍵名
  ///
  /// 返回:
  /// - 儲存的整數值，若不存在則返回 null
  ///
  /// 拋出:
  /// - [Exception] 當讀取失敗時
  int? getInt(String key);

  /// 寫入整數值
  ///
  /// 參數:
  /// - [key] 鍵名
  /// - [value] 要寫入的值
  ///
  /// 返回:
  /// - true 當寫入成功
  ///
  /// 拋出:
  /// - [Exception] 當寫入失敗時
  Future<bool> setInt(String key, int value);

  /// 刪除指定鍵值
  ///
  /// 參數:
  /// - [key] 要刪除的鍵名
  ///
  /// 返回:
  /// - true 當刪除成功
  ///
  /// 拋出:
  /// - [Exception] 當刪除失敗時
  Future<bool> remove(String key);
}

/// 預設 SharedPreferences 包裝器實現
///
/// 直接委派給真實的 SharedPreferences 實例
///
/// 使用範例:
/// ```dart
/// final prefs = await SharedPreferences.getInstance();
/// final wrapper = DefaultSharedPreferencesWrapper(prefs);
/// ```
class DefaultSharedPreferencesWrapper implements SharedPreferencesWrapper {
  /// 建構預設包裝器
  ///
  /// 參數:
  /// - [_prefs] SharedPreferences 實例
  const DefaultSharedPreferencesWrapper(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  int? getInt(String key) => _prefs.getInt(key);

  @override
  Future<bool> setInt(String key, int value) => _prefs.setInt(key, value);

  @override
  Future<bool> remove(String key) => _prefs.remove(key);
}
