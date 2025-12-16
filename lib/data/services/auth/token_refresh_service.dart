/// Token 刷新服務
///
/// 處理 Access Token 過期時的自動刷新邏輯,包含併發請求的佇列管理與錯誤處理
library;

import 'package:dio/dio.dart';
import 'package:home_flow/config/constants/api_endpoints.dart' as api_endpoints;
import 'package:home_flow/data/models/dto/auth_dtos.dart';
import 'package:home_flow/data/models/mappers/auth_mapper.dart';
import 'package:home_flow/data/services/local/token_storage_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/utils/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'token_refresh_service.g.dart';

/// TokenRefreshService Provider
///
/// 提供 TokenRefreshService 實作實例
@riverpod
Future<TokenRefreshService> tokenRefreshService(Ref ref) async {
  final tokenStorage = await ref.watch(tokenStorageServiceProvider.future);
  return TokenRefreshService(tokenStorage);
}

/// Token 刷新服務
///
/// 獨立的 Token 刷新邏輯,避免循環依賴
/// 直接使用 Dio 實例呼叫 API,不經過 ApiService
class TokenRefreshService {
  final TokenStorageService _tokenStorage;
  late final Dio _dio;

  TokenRefreshService(this._tokenStorage, {Dio? dio}) {
    // 創建獨立的 Dio 實例,不使用 ApiService 的攔截器
    _dio =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: api_endpoints.fullBaseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            sendTimeout: const Duration(seconds: 10),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );
  }

  /// 刷新 Token
  ///
  /// 使用 Refresh Token 獲取新的 Access Token
  ///
  /// 返回:
  /// - [Result.ok] 包含新的 [AuthTokens] 當刷新成功時
  /// - [Result.error] 包含 [AuthenticationException] 當 Refresh Token 無效時
  /// - [Result.error] 包含 [ConnectivityException] 當網路錯誤時
  Future<Result<AuthTokens>> refreshTokens() async {
    // 1. 取得 Refresh Token
    final currentTokensResult = await _tokenStorage.getTokens();

    return currentTokensResult.foldAsync(
      onOk: (currentTokens) async {
        try {
          // 2. 呼叫刷新 API
          final request = RefreshTokenRequestDto(
            refreshToken: currentTokens.refreshToken,
          );

          final response = await _dio.post<Map<String, dynamic>>(
            api_endpoints.refreshToken,
            data: request.toJson(),
          );

          // 3. 解析新 Token
          final tokensDto = TokensDto.fromJson(response.data!);
          final newTokens = AuthMapper.tokensToDomain(tokensDto);

          // 4. 儲存新 Token
          final saveResult = await _tokenStorage.saveTokens(newTokens);
          if (saveResult case Error(:final error)) {
            return Result<AuthTokens>.error(error);
          }

          return Result.ok(newTokens);
        } on DioException catch (e) {
          // 轉換 Dio 錯誤為 Domain 錯誤
          if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
            return const Result.error(
              AuthenticationException('Refresh Token 無效'),
            );
          }
          return Result.error(ConnectivityException('Token 刷新失敗: $e'));
        } on Exception catch (e) {
          return Result.error(ConnectivityException('Token 刷新失敗: $e'));
        }
      },
      onError: (error) async {
        return Result.error(const AuthenticationException('未登入,無法刷新 Token'));
      },
    );
  }

  /// 取得當前 Token
  ///
  /// 直接從 TokenStorage 讀取儲存的 Token,不涉及任何 API 呼叫
  ///
  /// 返回:
  /// - [Result.ok] 包含 [AuthTokens] 當 Token 存在時
  /// - [Result.error] 包含 [NotFoundException] 當 Token 不存在時
  Future<Result<AuthTokens>> getTokens() async {
    return _tokenStorage.getTokens();
  }

  /// 清除所有儲存的 Token
  ///
  /// 從 TokenStorage 清除所有 Token,用於登出或刷新失敗時的清理
  ///
  /// 返回:
  /// - [Result.ok] 當清除成功時
  /// - [Result.error] 當清除失敗時
  Future<Result<void>> clearTokens() async {
    return _tokenStorage.clearTokens();
  }
}
