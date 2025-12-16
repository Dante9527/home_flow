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
import 'package:home_flow/data/services/local/cache_service.dart';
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
@riverpod
Future<AuthRepository> authRepository(Ref ref) async {
  final tokenStorage = await ref.watch(tokenStorageServiceProvider.future);
  final cache = await ref.watch(cacheServiceProvider.future);
  final tokenRefresh = await ref.watch(tokenRefreshServiceProvider.future);
  return AuthRepositoryImpl(
    ref.watch(apiServiceProvider),
    tokenStorage,
    cache,
    tokenRefresh,
  );
}

/// 認證 Repository 實作
///
/// 整合 API、TokenStorage、CacheService、TokenRefreshService 提供完整的認證功能
class AuthRepositoryImpl implements AuthRepository {
  final ApiService _api;
  final TokenStorageService _tokenStorage;
  final CacheService _cache;
  final TokenRefreshService _tokenRefreshService;

  AuthRepositoryImpl(
    this._api,
    this._tokenStorage,
    this._cache,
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
    // 1. 快取優先
    final cachedUserResult = await _cache.getUser();
    if (cachedUserResult case Ok(:final value)) {
      return value;
    }

    // 2. 檢查 Token 存在
    final tokensResult = await _tokenStorage.getTokens();
    if (tokensResult.isError) {
      return null;
    }

    // 3. 呼叫 API 取得最新使用者資料
    final responseResult = await _api.get<Map<String, dynamic>>(
      api_endpoints.userProfile,
    );

    return responseResult.fold(
      onOk: (response) {
        final userDto = UserDto.fromJson(response.data!);
        final user = UserMapper.toDomain(userDto);

        // 4. 更新快取 (忽略儲存結果)
        _cache.saveUser(user);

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
      _cache.saveUser(user),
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
      _cache.clearUser(),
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
