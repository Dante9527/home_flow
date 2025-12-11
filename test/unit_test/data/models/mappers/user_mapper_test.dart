/// UserMapper 測試
///
/// 驗證 UserDto 與 User 之間的雙向轉換。
///
/// ## 測試涵蓋範圍
/// - toDomain: UserDto → User 轉換與欄位驗證
/// - fromDomain: User → UserDto 轉換
/// - 雙向轉換的資料一致性
/// - 必填欄位驗證（id, email, name, emailVerified, createdAt）
/// - 可選欄位處理（avatarUrl, lastLoginAt）
/// - DateTime 欄位自動處理（Freezed + json_serializable）
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/data/models/dto/user_dto.dart';
import 'package:home_flow/data/models/mappers/user_mapper.dart';

void main() {
  group('UserMapper', () {
    group('toDomain', () {
      test('應該正確轉換完整的 UserDto 為 User', () {
        // Arrange
        final createdAt = DateTime.parse('2024-01-01T00:00:00Z');
        final lastLoginAt = DateTime.parse('2024-01-15T10:30:00Z');

        final dto = UserDto(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: true,
          createdAt: createdAt,
          lastLoginAt: lastLoginAt,
        );

        // Act
        final user = UserMapper.toDomain(dto);

        // Assert
        expect(user.id, 'user-123');
        expect(user.email, 'test@example.com');
        expect(user.name, 'Test User');
        expect(user.avatarUrl, 'https://example.com/avatar.jpg');
        expect(user.emailVerified, true);
        expect(user.createdAt, createdAt);
        expect(user.lastLoginAt, lastLoginAt);
      });

      test('應該處理可選欄位為 null', () {
        // Arrange
        final dto = UserDto(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          avatarUrl: null,
          emailVerified: false,
          createdAt: DateTime.parse('2024-01-01T00:00:00Z'),
          lastLoginAt: null,
        );

        // Act
        final user = UserMapper.toDomain(dto);

        // Assert
        expect(user.avatarUrl, isNull);
        expect(user.lastLoginAt, isNull);
      });

      test('應該在 id 為 null 時拋出 ValidationException', () {
        // Arrange
        final dto = UserDto(
          id: null,
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: true,
          createdAt: DateTime.now(),
        );

        // Act & Assert
        expect(
          () => UserMapper.toDomain(dto),
          throwsA(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              contains('UserDto.id 不可為 null'),
            ),
          ),
        );
      });

      test('應該在 id 為空字串時拋出 ValidationException', () {
        // Arrange
        final dto = UserDto(
          id: '',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: true,
          createdAt: DateTime.now(),
        );

        // Act & Assert
        expect(
          () => UserMapper.toDomain(dto),
          throwsA(isA<ValidationException>()),
        );
      });

      test('應該在 email 為 null 時拋出 ValidationException', () {
        // Arrange
        final dto = UserDto(
          id: 'user-123',
          email: null,
          name: 'Test User',
          emailVerified: true,
          createdAt: DateTime.now(),
        );

        // Act & Assert
        expect(
          () => UserMapper.toDomain(dto),
          throwsA(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              contains('UserDto.email 不可為 null'),
            ),
          ),
        );
      });

      test('應該在 name 為 null 時拋出 ValidationException', () {
        // Arrange
        final dto = UserDto(
          id: 'user-123',
          email: 'test@example.com',
          name: null,
          emailVerified: true,
          createdAt: DateTime.now(),
        );

        // Act & Assert
        expect(
          () => UserMapper.toDomain(dto),
          throwsA(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              contains('UserDto.name 不可為 null'),
            ),
          ),
        );
      });

      test('應該在 emailVerified 為 null 時拋出 ValidationException', () {
        // Arrange
        final dto = UserDto(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: null,
          createdAt: DateTime.now(),
        );

        // Act & Assert
        expect(
          () => UserMapper.toDomain(dto),
          throwsA(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              contains('UserDto.emailVerified 不可為 null'),
            ),
          ),
        );
      });

      test('應該在 createdAt 為 null 時拋出 ValidationException', () {
        // Arrange
        const dto = UserDto(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: true,
          createdAt: null,
        );

        // Act & Assert
        expect(
          () => UserMapper.toDomain(dto),
          throwsA(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              contains('UserDto.createdAt 不可為 null'),
            ),
          ),
        );
      });
    });

    group('fromDomain', () {
      test('應該正確轉換完整的 User 為 UserDto', () {
        // Arrange
        final createdAt = DateTime.parse('2024-01-01T00:00:00Z');
        final lastLoginAt = DateTime.parse('2024-01-15T10:30:00Z');

        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: true,
          createdAt: createdAt,
          lastLoginAt: lastLoginAt,
        );

        // Act
        final dto = UserMapper.fromDomain(user);

        // Assert
        expect(dto.id, 'user-123');
        expect(dto.email, 'test@example.com');
        expect(dto.name, 'Test User');
        expect(dto.avatarUrl, 'https://example.com/avatar.jpg');
        expect(dto.emailVerified, true);
        expect(dto.createdAt, createdAt);
        expect(dto.lastLoginAt, lastLoginAt);
      });

      test('應該處理可選欄位為 null', () {
        // Arrange
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.parse('2024-01-01T00:00:00Z'),
        );

        // Act
        final dto = UserMapper.fromDomain(user);

        // Assert
        expect(dto.avatarUrl, isNull);
        expect(dto.lastLoginAt, isNull);
      });

      test('應該保持 DateTime 對象', () {
        // Arrange
        final createdAt = DateTime.utc(2024, 1, 1, 12, 30, 45);
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: createdAt,
        );

        // Act
        final dto = UserMapper.fromDomain(user);

        // Assert
        expect(dto.createdAt, createdAt);
        expect(dto.createdAt, isA<DateTime>());
      });
    });

    group('批量轉換', () {
      test('toDomainList 應該轉換 UserDto 列表', () {
        // Arrange
        final dtos = [
          UserDto(
            id: 'user-1',
            email: 'user1@example.com',
            name: 'User 1',
            emailVerified: true,
            createdAt: DateTime.now(),
          ),
          UserDto(
            id: 'user-2',
            email: 'user2@example.com',
            name: 'User 2',
            emailVerified: false,
            createdAt: DateTime.now(),
          ),
        ];

        // Act
        final users = UserMapper.toDomainList(dtos);

        // Assert
        expect(users, hasLength(2));
        expect(users[0].id, 'user-1');
        expect(users[1].id, 'user-2');
      });

      test('fromDomainList 應該轉換 User 列表', () {
        // Arrange
        final users = [
          User(
            id: 'user-1',
            email: 'user1@example.com',
            name: 'User 1',
            emailVerified: true,
            createdAt: DateTime.now(),
          ),
          User(
            id: 'user-2',
            email: 'user2@example.com',
            name: 'User 2',
            emailVerified: false,
            createdAt: DateTime.now(),
          ),
        ];

        // Act
        final dtos = UserMapper.fromDomainList(users);

        // Assert
        expect(dtos, hasLength(2));
        expect(dtos[0].id, 'user-1');
        expect(dtos[1].id, 'user-2');
      });
    });

    group('雙向轉換', () {
      test('toDomain → fromDomain 應該保持資料一致性', () {
        // Arrange
        final createdAt = DateTime.parse('2024-01-01T00:00:00.000Z');
        final lastLoginAt = DateTime.parse('2024-01-15T10:30:00.000Z');

        final originalDto = UserDto(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: true,
          createdAt: createdAt,
          lastLoginAt: lastLoginAt,
        );

        // Act
        final user = UserMapper.toDomain(originalDto);
        final resultDto = UserMapper.fromDomain(user);

        // Assert
        expect(resultDto.id, originalDto.id);
        expect(resultDto.email, originalDto.email);
        expect(resultDto.name, originalDto.name);
        expect(resultDto.avatarUrl, originalDto.avatarUrl);
        expect(resultDto.emailVerified, originalDto.emailVerified);
        expect(resultDto.createdAt, originalDto.createdAt);
        expect(resultDto.lastLoginAt, originalDto.lastLoginAt);
      });

      test('fromDomain → toDomain 應該保持資料一致性', () {
        // Arrange
        final createdAt = DateTime.parse('2024-01-01T00:00:00Z');
        final lastLoginAt = DateTime.parse('2024-01-15T10:30:00Z');

        final originalUser = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: true,
          createdAt: createdAt,
          lastLoginAt: lastLoginAt,
        );

        // Act
        final dto = UserMapper.fromDomain(originalUser);
        final resultUser = UserMapper.toDomain(dto);

        // Assert
        expect(resultUser.id, originalUser.id);
        expect(resultUser.email, originalUser.email);
        expect(resultUser.name, originalUser.name);
        expect(resultUser.avatarUrl, originalUser.avatarUrl);
        expect(resultUser.emailVerified, originalUser.emailVerified);
        expect(resultUser.createdAt, originalUser.createdAt);
        expect(resultUser.lastLoginAt, originalUser.lastLoginAt);
      });
    });
  });
}
