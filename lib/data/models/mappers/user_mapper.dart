/// 使用者 DTO 與 Domain Model 轉換器
///
/// 提供 UserDto 與 User 之間的雙向轉換，包含欄位驗證和日期轉換。
library;

import 'package:home_flow/data/models/dto/user_dto.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/user.dart';

/// 使用者 DTO 與 Domain Model 轉換器
///
/// 提供 UserDto 與 User 之間的雙向轉換,包含:
/// - DTO → Domain Model (toDomain)
/// - Domain Model → DTO (fromDomain)
/// - 欄位驗證 (必填欄位檢查)
/// - 日期轉換 (ISO 8601 ↔ DateTime,由 json_serializable 自動處理)
class UserMapper {
  /// 將 UserDto 轉換為 User 領域模型
  ///
  /// 參數:
  /// - [dto] 使用者資料傳輸物件
  ///
  /// 返回:
  /// - User 領域模型
  ///
  /// 拋出:
  /// - [ValidationException] 當必填欄位缺失或為空時
  ///
  /// 範例:
  /// ```dart
  /// final dto = UserDto(
  ///   id: '123',
  ///   email: 'user@example.com',
  ///   name: 'User',
  ///   emailVerified: true,
  ///   createdAt: DateTime.now(),
  /// );
  /// final user = UserMapper.toDomain(dto);
  /// ```
  static User toDomain(UserDto dto) {
    // 驗證必填欄位
    if (dto.id == null || dto.id!.isEmpty) {
      throw const ValidationException('UserDto.id 不可為 null 或空字串');
    }
    if (dto.email == null || dto.email!.isEmpty) {
      throw const ValidationException('UserDto.email 不可為 null 或空字串');
    }
    if (dto.name == null || dto.name!.isEmpty) {
      throw const ValidationException('UserDto.name 不可為 null 或空字串');
    }
    if (dto.emailVerified == null) {
      throw const ValidationException('UserDto.emailVerified 不可為 null');
    }
    if (dto.createdAt == null) {
      throw const ValidationException('UserDto.createdAt 不可為 null');
    }

    return User(
      id: dto.id!,
      email: dto.email!,
      name: dto.name!,
      avatarUrl: dto.avatarUrl,
      emailVerified: dto.emailVerified!,
      createdAt: dto.createdAt!,
      lastLoginAt: dto.lastLoginAt,
    );
  }

  /// 將 User 領域模型轉換為 UserDto
  ///
  /// 參數:
  /// - [user] User 領域模型
  ///
  /// 返回:
  /// - UserDto 資料傳輸物件
  ///
  /// 範例:
  /// ```dart
  /// final user = User(
  ///   id: '123',
  ///   email: 'user@example.com',
  ///   name: 'User',
  ///   emailVerified: true,
  ///   createdAt: DateTime.now(),
  /// );
  /// final dto = UserMapper.fromDomain(user);
  /// final json = dto.toJson(); // 序列化為 JSON
  /// ```
  static UserDto fromDomain(User user) {
    return UserDto(
      id: user.id,
      email: user.email,
      name: user.name,
      avatarUrl: user.avatarUrl,
      emailVerified: user.emailVerified,
      createdAt: user.createdAt,
      lastLoginAt: user.lastLoginAt,
    );
  }

  /// 批量轉換 DTO 列表為 Domain Model 列表
  ///
  /// 參數:
  /// - [dtos] UserDto 列表
  ///
  /// 返回:
  /// - User 列表
  ///
  /// 拋出:
  /// - [ValidationException] 當任一 DTO 驗證失敗時
  static List<User> toDomainList(List<UserDto> dtos) {
    return dtos.map((dto) => toDomain(dto)).toList();
  }

  /// 批量轉換 Domain Model 列表為 DTO 列表
  ///
  /// 參數:
  /// - [users] User 列表
  ///
  /// 返回:
  /// - UserDto 列表
  static List<UserDto> fromDomainList(List<User> users) {
    return users.map((user) => fromDomain(user)).toList();
  }
}
