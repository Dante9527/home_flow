/// 認證資料傳輸物件與領域模型轉換器
///
/// 將 TokensDto 與 AuthTokens 之間的轉換，處理 ISO 8601 字串與 DateTime 的對應。
library;

import 'package:home_flow/data/models/dto/auth_dtos.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';

/// 認證資料傳輸物件與領域模型轉換器
///
/// 將 `TokensDto` 與 `AuthTokens` 保持同步，處理 JSON 與 `DateTime` 的對應
class AuthMapper {
  /// 將 `TokensDto` 轉換為 `AuthTokens`
  ///
  /// 參數:
  /// - [dto] 從 API 回傳的 Token DTO
  ///
  /// 返回:
  /// - 對應的 `AuthTokens`，包含 `DateTime` 格式的 `expiresAt`
  ///
  /// 拋出:
  /// - [ValidationException] 當 `expiresAt` 無法解析為 ISO 8601 字串
  static AuthTokens tokensToDomain(TokensDto dto) {
    final expiresAt = DateTime.tryParse(dto.expiresAt);
    if (expiresAt == null) {
      throw ValidationException('無效的過期時間格式: ${dto.expiresAt}');
    }

    return AuthTokens(
      accessToken: dto.accessToken,
      refreshToken: dto.refreshToken,
      expiresAt: expiresAt,
      tokenType: dto.tokenType,
    );
  }

  /// 將 `AuthTokens` 轉換為 `TokensDto`
  ///
  /// 參數:
  /// - [tokens] Domain 層的 Token 實例
  ///
  /// 返回:
  /// - 供 API 使用的 `TokensDto`
  static TokensDto tokensFromDomain(AuthTokens tokens) {
    return TokensDto(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      expiresAt: tokens.expiresAt.toIso8601String(),
      tokenType: tokens.tokenType,
    );
  }
}
