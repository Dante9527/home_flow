/// 認證相關資料傳輸物件 (DTO)
///
/// 包含登入、註冊、Token 刷新等認證流程所需的所有 DTO
/// 所有 DTO 都遵循後端 API 的 snake_case 命名規範
library;

import 'package:home_flow/data/models/dto/user_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_dtos.g.dart';

/// 登入請求資料傳輸物件 (DTO)
///
/// 用於登入 API 時封裝 email 與 password，並轉換為與後端一致的 snake_case
/// 僅包含授權所需欄位，不進行任何敏感資料處理
///
/// 範例:
/// ```json
/// {
///   "email": "user@example.com",
///   "password": "very-secret"
/// }
/// ```
@JsonSerializable(createFactory: false)
class LoginRequestDto {
  final String email;
  final String password;

  /// 建立登入請求 DTO 實例
  ///
  /// 參數:
  /// - [email] 使用者電子郵件
  /// - [password] 未加密的密碼（會直接傳給 API）
  const LoginRequestDto({required this.email, required this.password});

  /// 轉換為 JSON
  ///
  /// 返回包含 email 與 password 的 Map，適用於 API 請求
  Map<String, dynamic> toJson() => _$LoginRequestDtoToJson(this);
}

/// 註冊請求資料傳輸物件 (DTO)
///
/// 包含建立新帳號所需的欄位，與登入 DTO 類似但支援顯示名稱
/// 此 DTO 主要用於註冊 API，並保證欄位完整性
///
/// 範例:
/// ```json
/// {
///   "email": "new@example.com",
///   "name": "New User",
///   "password": "signup-secret"
/// }
/// ```
@JsonSerializable(createFactory: false)
class RegisterRequestDto {
  final String email;
  final String name;
  final String password;

  /// 建立註冊請求 DTO 實例
  ///
  /// 參數:
  /// - [email] 電子郵件作為帳號識別
  /// - [name] 顯示名稱，用於 UI 呈現
  /// - [password] 使用者密碼
  const RegisterRequestDto({
    required this.email,
    required this.name,
    required this.password,
  });

  /// 轉換為 JSON
  ///
  /// 返回註冊 API 可接受的 JSON Map
  Map<String, dynamic> toJson() => _$RegisterRequestDtoToJson(this);
}

/// Token 刷新請求資料傳輸物件 (DTO)
///
/// 透過 refresh_token 取得新的 access_token，避免重新登入
/// 依據後端約定, 欄位名稱需為 snake_case
///
/// 範例:
/// ```json
/// {
///   "refresh_token": "refresh-secret"
/// }
/// ```
@JsonSerializable(createFactory: false)
class RefreshTokenRequestDto {
  @JsonKey(name: 'refresh_token')
  final String refreshToken;

  /// 建立 Token 刷新請求 DTO
  ///
  /// 參數:
  /// - [refreshToken] 後端提供的 refresh token
  const RefreshTokenRequestDto({required this.refreshToken});

  /// 轉換為 JSON
  ///
  /// 返回包含 refresh_token 的 Map，用於刷新 access_token。
  Map<String, dynamic> toJson() => _$RefreshTokenRequestDtoToJson(this);
}

/// 認證回應資料傳輸物件 (DTO)
///
/// 表示登入或註冊成功後，後端回傳的 User 與 Token 資訊
/// 使用 `user` 與 `tokens` 進行後續的本地快取或狀態更新
///
/// 範例:
/// ```json
/// {
///   "user": { ... },
///   "tokens": {
///     "access_token": "...",
///     "refresh_token": "...",
///     "expires_at": "...",
///     "token_type": "Bearer"
///   }
/// }
/// ```
@JsonSerializable(createToJson: false)
class AuthResponseDto {
  final UserDto user;
  final TokensDto tokens;

  /// 建立認證回應 DTO 實例
  ///
  /// 參數:
  /// - [user] 使用者 DTO，來源為 API
  /// - [tokens] Token DTO，包含 access/refresh
  const AuthResponseDto({required this.user, required this.tokens});

  /// 從 JSON 建立 DTO
  ///
  /// 參數:
  /// - [json] API 回傳的 JSON Map
  ///
  /// 返回對應的 AuthResponseDto
  factory AuthResponseDto.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseDtoFromJson(json);
}

/// Token 資料傳輸物件 (DTO)
///
/// 包含 access_token、refresh_token、到期時間與類型，用於 API 呼叫
/// 所有欄位皆為 string 方便序列化與儲存
///
/// 範例:
/// ```json
/// {
///   "access_token": "...",
///   "refresh_token": "...",
///   "expires_at": "2025-01-01T00:00:00Z",
///   "token_type": "Bearer"
/// }
/// ```
@JsonSerializable(createToJson: false)
class TokensDto {
  @JsonKey(name: 'access_token')
  final String accessToken;

  @JsonKey(name: 'refresh_token')
  final String refreshToken;

  @JsonKey(name: 'expires_at')
  final String expiresAt;

  @JsonKey(name: 'token_type')
  final String tokenType;

  /// 建立 Token DTO
  ///
  /// 參數:
  /// - [accessToken] 用於 API 欄位 access_token
  /// - [refreshToken] 用於刷新權杖
  /// - [expiresAt] 到期時間 (ISO 8601)
  /// - [tokenType] 預設為 Bearer
  const TokensDto({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    this.tokenType = 'Bearer',
  });

  /// 從 JSON 建立 Token DTO
  ///
  /// 參數:
  /// - [json] API 回傳的 Map
  ///
  /// 返回:
  /// - 對應的 TokensDto
  factory TokensDto.fromJson(Map<String, dynamic> json) =>
      _$TokensDtoFromJson(json);
}
