/// User 模型測試
///
/// 驗證 User 模型在資料驗證與 immutability 上的行為。
///
/// ## 測試涵蓋範圍
/// - 所有必填欄位建構正確、avatarUrl/lastLoginAt 可為 null
/// - @Assert 防呆 id/email/name 不能為空字串
/// - copyWith 可修改單一與多個欄位並保留未改欄位
/// - hashCode 與 == 比對所有欄位差異
/// - toString 包含主要識別欄位
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/models/user.dart';

void main() {
  group('User Domain Model', () {
    group('建構子驗證', () {
      test('應該成功建立有效的 User 實例', () {
        final createdAt = DateTime(2024, 1, 15);
        final lastLoginAt = DateTime(2024, 1, 20);

        final user = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: true,
          createdAt: createdAt,
          lastLoginAt: lastLoginAt,
        );

        expect(user.id, 'user-123');
        expect(user.email, 'john@example.com');
        expect(user.name, 'John Doe');
        expect(user.avatarUrl, 'https://example.com/avatar.jpg');
        expect(user.emailVerified, true);
        expect(user.createdAt, createdAt);
        expect(user.lastLoginAt, lastLoginAt);
      });

      test('應該支援 null 的 avatarUrl', () {
        final user = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          avatarUrl: null,
          emailVerified: false,
          createdAt: DateTime(2024, 1, 15),
        );

        expect(user.avatarUrl, isNull);
      });

      test('應該支援 null 的 lastLoginAt', () {
        final user = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          emailVerified: false,
          createdAt: DateTime(2024, 1, 15),
          lastLoginAt: null,
        );

        expect(user.lastLoginAt, isNull);
      });

      test('應該拋出 AssertionError 當 id 為空字串', () {
        expect(
          () => User(
            id: '',
            email: 'john@example.com',
            name: 'John Doe',
            emailVerified: false,
            createdAt: DateTime(2024, 1, 15),
          ),
          throwsAssertionError,
        );
      });

      test('應該拋出 AssertionError 當 email 為空字串', () {
        expect(
          () => User(
            id: 'user-123',
            email: '',
            name: 'John Doe',
            emailVerified: false,
            createdAt: DateTime(2024, 1, 15),
          ),
          throwsAssertionError,
        );
      });

      test('應該拋出 AssertionError 當 name 為空字串', () {
        expect(
          () => User(
            id: 'user-123',
            email: 'john@example.com',
            name: '',
            emailVerified: false,
            createdAt: DateTime(2024, 1, 15),
          ),
          throwsAssertionError,
        );
      });
    });

    group('copyWith', () {
      late User originalUser;

      setUp(() {
        originalUser = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: true,
          createdAt: DateTime(2024, 1, 15),
          lastLoginAt: DateTime(2024, 1, 20),
        );
      });

      test('應該複製並修改單個欄位', () {
        final updatedUser = originalUser.copyWith(name: 'John Smith');

        expect(updatedUser.name, 'John Smith');
        expect(updatedUser.id, originalUser.id);
        expect(updatedUser.email, originalUser.email);
        expect(updatedUser.avatarUrl, originalUser.avatarUrl);
        expect(updatedUser.emailVerified, originalUser.emailVerified);
        expect(updatedUser.createdAt, originalUser.createdAt);
        expect(updatedUser.lastLoginAt, originalUser.lastLoginAt);
      });

      test('應該複製並修改多個欄位', () {
        final updatedUser = originalUser.copyWith(
          name: 'Jane Smith',
          email: 'jane@example.com',
          emailVerified: false,
        );

        expect(updatedUser.name, 'Jane Smith');
        expect(updatedUser.email, 'jane@example.com');
        expect(updatedUser.emailVerified, false);
        expect(updatedUser.id, originalUser.id);
        expect(updatedUser.avatarUrl, originalUser.avatarUrl);
      });

      test('應該更新 lastLoginAt', () {
        final newLastLogin = DateTime(2024, 1, 25);

        final updatedUser = originalUser.copyWith(lastLoginAt: newLastLogin);

        expect(updatedUser.lastLoginAt, newLastLogin);
        expect(updatedUser.id, originalUser.id);
      });

      test('當未提供任何參數時應該返回相同內容的新實例', () {
        final copiedUser = originalUser.copyWith();

        expect(copiedUser.id, originalUser.id);
        expect(copiedUser.email, originalUser.email);
        expect(copiedUser.name, originalUser.name);
        expect(copiedUser.avatarUrl, originalUser.avatarUrl);
        expect(copiedUser.emailVerified, originalUser.emailVerified);
        expect(copiedUser.createdAt, originalUser.createdAt);
        expect(copiedUser.lastLoginAt, originalUser.lastLoginAt);
      });
    });

    group('Equatable 相等性比較', () {
      test('相同欄位的 User 實例應該相等', () {
        final createdAt = DateTime(2024, 1, 15);
        final lastLoginAt = DateTime(2024, 1, 20);

        final user1 = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: true,
          createdAt: createdAt,
          lastLoginAt: lastLoginAt,
        );

        final user2 = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: true,
          createdAt: createdAt,
          lastLoginAt: lastLoginAt,
        );

        expect(user1, equals(user2));
        expect(user1.hashCode, equals(user2.hashCode));
      });

      test('不同 id 的 User 應該不相等', () {
        final user1 = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          emailVerified: false,
          createdAt: DateTime(2024, 1, 15),
        );

        final user2 = User(
          id: 'user-456',
          email: 'john@example.com',
          name: 'John Doe',
          emailVerified: false,
          createdAt: DateTime(2024, 1, 15),
        );

        expect(user1, isNot(equals(user2)));
      });

      test('不同 name 的 User 應該不相等', () {
        final user1 = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          emailVerified: false,
          createdAt: DateTime(2024, 1, 15),
        );

        final user2 = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'Jane Doe',
          emailVerified: false,
          createdAt: DateTime(2024, 1, 15),
        );

        expect(user1, isNot(equals(user2)));
      });

      test('不同 emailVerified 的 User 應該不相等', () {
        final user1 = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          emailVerified: true,
          createdAt: DateTime(2024, 1, 15),
        );

        final user2 = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          emailVerified: false,
          createdAt: DateTime(2024, 1, 15),
        );

        expect(user1, isNot(equals(user2)));
      });

      test('avatarUrl 為 null 與非 null 應該不相等', () {
        final user1 = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          avatarUrl: null,
          emailVerified: false,
          createdAt: DateTime(2024, 1, 15),
        );

        final user2 = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: false,
          createdAt: DateTime(2024, 1, 15),
        );

        expect(user1, isNot(equals(user2)));
      });
    });

    group('toString', () {
      test('應該返回包含關鍵欄位的字串表示', () {
        final user = User(
          id: 'user-123',
          email: 'john@example.com',
          name: 'John Doe',
          emailVerified: false,
          createdAt: DateTime(2024, 1, 15),
        );

        final result = user.toString();

        expect(result, contains('User'));
        expect(result, contains('user-123'));
        expect(result, contains('john@example.com'));
        expect(result, contains('John Doe'));
      });
    });
  });
}
