/// 認證 Repository 實作
///
/// 提供認證相關資料存取功能,包含登入、註冊、Token 刷新與本地儲存管理
library;

import 'package:home_flow/config/constants/api_endpoints.dart' as api_endpoints;
import 'package:home_flow/data/models/dto/auth_dtos.dart';
import 'package:home_flow/data/models/dto/user_dto.dart';
import 'package:home_flow/data/models/mappers/auth_mapper.dart';
import 'package:home_flow/data/models/mappers/user_mapper.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/auth/token_refresh_service.dart';
import 'package:home_flow/data/services/local/hive_service.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
import 'package:home_flow/data/services/local/token_storage_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/domain/repositories/auth_repository.dart';
import 'package:home_flow/utils/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_repository_impl.g.dart';

/// AuthRepository Provider
///
/// 提供 AuthRepository 實作實例
///
/// 此 Provider 為異步,因為依賴 HiveService、SqliteService 和 TokenStorage 的異步初始化
@riverpod
Future<AuthRepository> authRepository(Ref ref) async {
  // 所有 ref.watch 調用在 await 之前（同步執行），避免 async gap 中存取 ref
  final tokenStorageFuture = ref.watch(tokenStorageServiceProvider.future);
  final hiveServiceFuture = ref.watch(hiveServiceProvider.future);
  final sqliteServiceFuture = ref.watch(sqliteServiceProvider.future);
  final tokenRefreshFuture = ref.watch(tokenRefreshServiceProvider.future);
  final apiService = ref.watch(apiServiceProvider);

  // 等待異步依賴完成
  final results = await Future.wait([
    tokenStorageFuture,
    hiveServiceFuture,
    sqliteServiceFuture,
    tokenRefreshFuture,
  ]);

  return AuthRepositoryImpl(
    apiService,
    results[0] as TokenStorageService,
    results[1] as HiveService,
    results[2] as SqliteService,
    results[3] as TokenRefreshService,
  );
}

/// 認證 Repository 實作
///
/// 整合 5 個服務提供完整的認證功能:
/// - ApiService: REST API 認證請求
/// - TokenStorageService: Token 安全儲存 (SharedPreferences)
/// - HiveService: 使用者資料快取層
/// - SqliteService: 使用者資料離線持久化
/// - TokenRefreshService: Token 自動刷新
class AuthRepositoryImpl implements AuthRepository {
  final ApiService _api;
  final TokenStorageService _tokenStorage;
  final HiveService _hive;
  final SqliteService _sqlite;
  final TokenRefreshService _tokenRefreshService;

  AuthRepositoryImpl(
    this._api,
    this._tokenStorage,
    this._hive,
    this._sqlite,
    this._tokenRefreshService,
  );

  @override
  Future<Result<({User user, AuthTokens tokens})>> login({
    required String email,
    required String password,
  }) async {
    // 1. 驗證輸入
    if (email.trim().isEmpty) {
      return const Result.error(ValidationException('Email 不可為空'));
    }
    if (password.isEmpty) {
      return const Result.error(ValidationException('密碼不可為空'));
    }

    // 2. 呼叫 API
    final request = LoginRequestDto(email: email, password: password);
    final responseResult = await _api.post<Map<String, dynamic>>(
      api_endpoints.login,
      data: request.toJson(),
    );

    return responseResult.foldAsync(
      onOk: (response) async {
        // 3. 解析回應
        final authResponse = AuthResponseDto.fromJson(response.data!);
        final user = UserMapper.toDomain(authResponse.user);
        final tokens = AuthMapper.tokensToDomain(authResponse.tokens);

        // 4. 儲存認證資料
        final saveResult = await saveAuthData(user: user, tokens: tokens);
        if (saveResult case Error(:final error)) {
          return Result<({User user, AuthTokens tokens})>.error(error);
        }

        return Result.ok((user: user, tokens: tokens));
      },
      onError: (error) async => Result.error(error),
    );
  }

  @override
  Future<Result<({User user, AuthTokens tokens})>> register({
    required String email,
    required String name,
    required String password,
  }) async {
    // 1. 驗證輸入
    if (email.trim().isEmpty) {
      return const Result.error(ValidationException('Email 不可為空'));
    }
    if (name.trim().isEmpty) {
      return const Result.error(ValidationException('名稱不可為空'));
    }
    if (password.length < 8) {
      return const Result.error(ValidationException('密碼長度至少 8 個字元'));
    }

    // 2. 呼叫 API
    final request = RegisterRequestDto(
      email: email,
      name: name,
      password: password,
    );
    final responseResult = await _api.post<Map<String, dynamic>>(
      api_endpoints.register,
      data: request.toJson(),
    );

    return responseResult.foldAsync(
      onOk: (response) async {
        // 3. 解析回應
        final authResponse = AuthResponseDto.fromJson(response.data!);
        final user = UserMapper.toDomain(authResponse.user);
        final tokens = AuthMapper.tokensToDomain(authResponse.tokens);

        // 4. 儲存認證資料
        final saveResult = await saveAuthData(user: user, tokens: tokens);
        if (saveResult case Error(:final error)) {
          return Result<({User user, AuthTokens tokens})>.error(error);
        }

        return Result.ok((user: user, tokens: tokens));
      },
      onError: (error) async => Result.error(error),
    );
  }

  @override
  Future<Result<void>> logout() async {
    return clearAuthData();
  }

  @override
  Future<Result<AuthTokens>> refreshTokens() async {
    // 委派給 TokenRefreshService (已返回 Result)
    return _tokenRefreshService.refreshTokens();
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

    // 3. 檢查 Token 存在
    final tokensResult = await _tokenStorage.getTokens();
    if (tokensResult.isError) {
      return null;
    }

    // 4. 呼叫 API 取得最新使用者資料
    final responseResult = await _api.get<Map<String, dynamic>>(
      api_endpoints.userProfile,
    );

    return responseResult.fold(
      onOk: (response) {
        final userDto = UserDto.fromJson(response.data!);
        final user = UserMapper.toDomain(userDto);

        // 5. 同時更新 Hive 和 SQLite (忽略儲存結果)
        Future.wait([
          _hive.saveUser(user),
          _sqlite.saveUser(user),
        ]);

        return user;
      },
      onError: (error) {
        if (error is AuthenticationException) {
          // Token 無效,清除資料
          clearAuthData();
        }
        return null;
      },
    );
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

    // 檢查是否有任何錯誤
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

    // 檢查是否有任何錯誤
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
