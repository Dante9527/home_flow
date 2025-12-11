/// 使用者資料傳輸物件 (DTO)
///
/// 將 API 回應或本地快取的 JSON 資料序列化為應用層可用的格式
/// 使用 Freezed 進行不可變資料結構和 JSON 序列化
library;

// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_dto.freezed.dart';
part 'user_dto.g.dart';

/// 使用者資料傳輸物件 (DTO)
///
/// 將 API 回應或本地快取的 JSON 資料序列化為應用層可用的格式
///
/// JSON 結構範例:
/// ```dart
/// {
///   'id': 'user-123',
///   'email': 'john@example.com',
///   'name': 'John Doe',
///   'avatar_url': 'https://example.com/avatar.jpg',
///   'email_verified': true,
///   'created_at': '2024-01-15T10:30:00Z',
///   'last_login_at': '2024-01-20T08:15:00Z',
/// }
/// ```
@freezed
abstract class UserDto with _$UserDto {
  /// Freezed 私有建構子。
  const UserDto._();

  /// 建立 UserDto 實例
  ///
  /// 所有參數皆為可選，以處理部分資料回應或快取場景。
  ///
  /// 參數:
  /// - [id] 使用者唯一識別碼
  /// - [email] 電子郵件地址
  /// - [name] 使用者顯示名稱
  /// - [avatarUrl] 使用者頭像 URL，對應 API 的 avatar_url 欄位
  /// - [emailVerified] 電子郵件是否已驗證，對應 API 的 email_verified 欄位
  /// - [createdAt] 帳號建立時間，對應 API 的 created_at 欄位 (ISO 8601 格式自動轉換為 DateTime)
  /// - [lastLoginAt] 最後登入時間，對應 API 的 last_login_at 欄位 (ISO 8601 格式自動轉換為 DateTime)
  const factory UserDto({
    String? id,
    String? email,
    String? name,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    @JsonKey(name: 'email_verified') bool? emailVerified,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'last_login_at') DateTime? lastLoginAt,
  }) = _UserDto;

  /// 從 JSON 建立 UserDto 實例
  ///
  /// json_serializable 會自動處理 snake_case ↔ camelCase 以及 ISO 8601 ↔ DateTime。
  ///
  /// 參數:
  /// - [json] API 回應或快取資料所提供的 Map。
  ///
  /// 返回:
  /// - 對應的 [UserDto] 實例。
  ///
  /// 範例:
  /// ```dart
  /// final json = {
  ///   'id': '123',
  ///   'email': 'user@example.com',
  ///   'name': 'User',
  ///   'created_at': '2024-01-15T10:30:00Z',
  /// };
  /// final userDto = UserDto.fromJson(json);
  /// print(userDto.createdAt); // DateTime object
  /// ```
  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);
}
