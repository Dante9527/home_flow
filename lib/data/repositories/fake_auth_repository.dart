/// 假認證 Repository (開發用)
///
/// 提供模擬的認證功能，用於開發和測試環境
///
/// 不需要後端 API，直接在本地驗證
library;

import 'package:home_flow/data/services/local/hive_service.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
import 'package:home_flow/data/services/local/token_storage_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/domain/repositories/auth_repository.dart';
import 'package:home_flow/utils/result.dart';

/// 測試帳號常數
abstract final class TestCredentials {
  /// 測試 Email
  static const String email = 'test@example.com';

  /// 測試密碼
  static const String password = 'password123';

  /// 測試使用者名稱
  static const String name = 'Test User';
}

/// 假認證 Repository 實作
///
/// 開發環境使用，提供以下功能：
/// - 使用 [TestCredentials] 登入
/// - 模擬登入狀態
/// - 不需要後端 API
/// - 使用 [TokenStorageService]、[HiveService] 和 [SqliteService] 持久化登入狀態
///
/// 測試帳號：
/// - Email: test@example.com
/// - 密碼: password123
class FakeAuthRepository implements AuthRepository {
  final TokenStorageService _tokenStorage;
  final HiveService _hive;
  final SqliteService _sqlite;

  /// 建構 FakeAuthRepository
  ///
  /// 參數:
  /// - [tokenStorage] Token 儲存服務
  /// - [hive] Hive 快取服務
  /// - [sqlite] SQLite 離線持久化服務
  FakeAuthRepository(this._tokenStorage, this._hive, this._sqlite);

  @override
  Future<Result<({User user, AuthTokens tokens})>> login({
    required String email,
    required String password,
  }) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 500));

    // 驗證輸入
    if (email.trim().isEmpty) {
      return const Result.error(ValidationException('Email 不可為空'));
    }
    if (password.isEmpty) {
      return const Result.error(ValidationException('密碼不可為空'));
    }

    // 驗證測試帳號
    if (email != TestCredentials.email ||
        password != TestCredentials.password) {
      return const Result.error(AuthenticationException('Email 或密碼錯誤'));
    }

    // 建立模擬使用者
    final user = User(
      id: 'fake-user-001',
      email: TestCredentials.email,
      name: TestCredentials.name,
      avatarUrl: null,
      emailVerified: true,
      createdAt: DateTime(2024, 1, 1),
      lastLoginAt: DateTime.now(),
    );

    // 建立模擬 Token
    final tokens = AuthTokens(
      accessToken: 'fake-access-token-${DateTime.now().millisecondsSinceEpoch}',
      refreshToken:
          'fake-refresh-token-${DateTime.now().millisecondsSinceEpoch}',
      expiresAt: DateTime.now().add(const Duration(hours: 24)).toUtc(),
    );

    // 持久化 Token 和 User
    await Future.wait([
      _tokenStorage.saveTokens(tokens),
      _hive.saveUser(user),
      _sqlite.saveUser(user),
    ]);

    return Result.ok((user: user, tokens: tokens));
  }

  @override
  Future<Result<({User user, AuthTokens tokens})>> register({
    required String email,
    required String name,
    required String password,
  }) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 500));

    // 驗證輸入
    if (email.trim().isEmpty) {
      return const Result.error(ValidationException('Email 不可為空'));
    }
    if (name.trim().isEmpty) {
      return const Result.error(ValidationException('名稱不可為空'));
    }
    if (password.length < 8) {
      return const Result.error(ValidationException('密碼長度至少 8 個字元'));
    }

    // 建立模擬使用者
    final user = User(
      id: 'fake-user-${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      name: name,
      avatarUrl: null,
      emailVerified: false,
      createdAt: DateTime.now(),
      lastLoginAt: DateTime.now(),
    );

    // 建立模擬 Token
    final tokens = AuthTokens(
      accessToken: 'fake-access-token-${DateTime.now().millisecondsSinceEpoch}',
      refreshToken:
          'fake-refresh-token-${DateTime.now().millisecondsSinceEpoch}',
      expiresAt: DateTime.now().add(const Duration(hours: 24)).toUtc(),
    );

    // 持久化 Token 和 User
    await Future.wait([
      _tokenStorage.saveTokens(tokens),
      _hive.saveUser(user),
      _sqlite.saveUser(user),
    ]);

    return Result.ok((user: user, tokens: tokens));
  }

  @override
  Future<Result<void>> logout() async {
    return clearAuthData();
  }

  @override
  Future<Result<AuthTokens>> refreshTokens() async {
    await Future.delayed(const Duration(milliseconds: 200));

    // 從儲存讀取現有 Token
    final tokensResult = await _tokenStorage.getTokens();
    if (tokensResult.isError) {
      return const Result.error(AuthenticationException('無有效的 Token'));
    }

    // 建立新 Token
    final newTokens = AuthTokens(
      accessToken: 'fake-access-token-${DateTime.now().millisecondsSinceEpoch}',
      refreshToken:
          'fake-refresh-token-${DateTime.now().millisecondsSinceEpoch}',
      expiresAt: DateTime.now().add(const Duration(hours: 24)).toUtc(),
    );

    // 持久化新 Token
    await _tokenStorage.saveTokens(newTokens);
    return Result.ok(newTokens);
  }

  @override
  Future<User?> getCurrentUser() async {
    // 1. Hive 快取優先
    final hiveResult = await _hive.getUser();
    if (hiveResult case Ok(:final value)) {
      return value;
    }

    // 2. 嘗試 SQLite 離線資料
    final sqliteResult = await _sqlite.getUser();
    if (sqliteResult case Ok(:final value)) {
      // 同步到 Hive
      await _hive.saveUser(value);
      return value;
    }

    return null;
  }

  @override
  Future<Result<void>> saveAuthData({
    required User user,
    required AuthTokens tokens,
  }) async {
    final results = await Future.wait([
      _tokenStorage.saveTokens(tokens),
      _hive.saveUser(user),
      _sqlite.saveUser(user),
    ]);

    for (final result in results) {
      if (result case Error(:final error)) {
        return Result.error(error);
      }
    }

    return const Result.ok(null);
  }

  @override
  Future<Result<void>> clearAuthData() async {
    final results = await Future.wait([
      _tokenStorage.clearTokens(),
      _hive.clearUser(),
      _sqlite.clearUser(),
    ]);

    for (final result in results) {
      if (result case Error(:final error)) {
        return Result.error(error);
      }
    }

    return const Result.ok(null);
  }

  @override
  Future<bool> isLoggedIn() async {
    final tokensResult = await _tokenStorage.getTokens();
    return tokensResult.fold(
      onOk: (tokens) => !tokens.isExpired,
      onError: (_) => false,
    );
  }
}
