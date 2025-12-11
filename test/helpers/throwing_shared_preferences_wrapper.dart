/// 測試用 SharedPreferencesWrapper - 可拋出異常
///
/// 用於測試 CacheService 和 TokenStorageService 的異常處理路徑。
library;

import 'package:home_flow/data/services/local/shared_preferences_wrapper.dart';

/// 可配置拋出異常的 SharedPreferencesWrapper
///
/// 用於測試 CacheService 和 TokenStorageService 中的 catch 塊。
///
/// 使用範例:
/// ```dart
/// // 測試寫入失敗
/// final wrapper = ThrowingSharedPreferencesWrapper(throwOnWrite: true);
/// final service = CacheService(wrapper: wrapper);
/// final result = await service.saveDevices([]);
/// expect(result.isError, isTrue);
///
/// // 測試讀取失敗
/// final wrapper2 = ThrowingSharedPreferencesWrapper(throwOnRead: true);
/// ```
class ThrowingSharedPreferencesWrapper implements SharedPreferencesWrapper {
  /// 建構可拋出異常的包裝器
  ///
  /// 參數:
  /// - [throwOnRead] 讀取時拋出異常
  /// - [throwOnWrite] 寫入時拋出異常
  /// - [throwOnRemove] 刪除時拋出異常
  /// - [throwOnSpecificKey] 僅在操作特定 key 時拋出異常
  /// - [storage] 內部儲存 (用於部分成功的場景)
  ThrowingSharedPreferencesWrapper({
    this.throwOnRead = false,
    this.throwOnWrite = false,
    this.throwOnRemove = false,
    this.throwOnSpecificKey,
    Map<String, dynamic>? storage,
  }) : _storage = storage ?? {};

  /// 讀取時拋出異常
  final bool throwOnRead;

  /// 寫入時拋出異常
  final bool throwOnWrite;

  /// 刪除時拋出異常
  final bool throwOnRemove;

  /// 僅在操作特定 key 時拋出異常
  final String? throwOnSpecificKey;

  /// 內部儲存
  final Map<String, dynamic> _storage;

  bool _shouldThrow(String key, bool throwFlag) {
    if (!throwFlag) return false;
    if (throwOnSpecificKey == null) return true;
    return key == throwOnSpecificKey;
  }

  @override
  String? getString(String key) {
    if (_shouldThrow(key, throwOnRead)) {
      throw Exception('Mock read failure for key: $key');
    }
    return _storage[key] as String?;
  }

  @override
  Future<bool> setString(String key, String value) async {
    if (_shouldThrow(key, throwOnWrite)) {
      throw Exception('Mock write failure for key: $key');
    }
    _storage[key] = value;
    return true;
  }

  @override
  int? getInt(String key) {
    if (_shouldThrow(key, throwOnRead)) {
      throw Exception('Mock read failure for key: $key');
    }
    return _storage[key] as int?;
  }

  @override
  Future<bool> setInt(String key, int value) async {
    if (_shouldThrow(key, throwOnWrite)) {
      throw Exception('Mock write failure for key: $key');
    }
    _storage[key] = value;
    return true;
  }

  @override
  Future<bool> remove(String key) async {
    if (_shouldThrow(key, throwOnRemove)) {
      throw Exception('Mock remove failure for key: $key');
    }
    _storage.remove(key);
    return true;
  }

  /// 設置初始值 (用於測試特定場景)
  void setInitialValues(Map<String, dynamic> values) {
    _storage.addAll(values);
  }

  /// 清除所有儲存值
  void clear() {
    _storage.clear();
  }
}
