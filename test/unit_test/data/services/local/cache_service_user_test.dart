/// Cache Service User 快取測試
///
/// 驗證 CacheService 的 User 快取功能,包含:
/// - User 資料儲存與讀取
/// - TTL (Time To Live) 快取失效機制
/// - User 快取清除
/// - JSON 序列化與反序列化
/// - 時間戳管理
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/services/local/cache_service.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/utils/result.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('CacheService - User 快取', () {
    late CacheService service;

    setUp(() async {
      // 清空 SharedPreferences
      SharedPreferences.setMockInitialValues({});
      service = CacheService();
      await service.init();
    });

    group('saveUser', () {
      test('應該成功儲存使用者資料', () async {
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 1, 15, 10, 30, 0),
          lastLoginAt: DateTime.utc(2024, 7, 15, 15, 45, 0),
        );

        await service.saveUser(user);

        final result = await service.getUser();
        expect(result.isOk, isTrue);
        final savedUser = (result as Ok<User>).value;
        expect(savedUser.id, 'user-123');
        expect(savedUser.email, 'test@example.com');
        expect(savedUser.name, 'Test User');
        expect(savedUser.avatarUrl, 'https://example.com/avatar.jpg');
        expect(savedUser.emailVerified, true);
        expect(savedUser.createdAt, DateTime.utc(2024, 1, 15, 10, 30, 0));
        expect(savedUser.lastLoginAt, DateTime.utc(2024, 7, 15, 15, 45, 0));
      });

      test('應該儲存時間戳', () async {
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );

        final beforeSave = DateTime.now().millisecondsSinceEpoch;

        await service.saveUser(user);

        // 驗證時間戳已儲存
        final prefs = await SharedPreferences.getInstance();
        final timestamp = prefs.getInt('user_timestamp');
        expect(timestamp, isNotNull);
        expect(timestamp, greaterThanOrEqualTo(beforeSave));
      });

      test('應該正確序列化 null 的 avatarUrl', () async {
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          avatarUrl: null, // null 值
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );

        await service.saveUser(user);

        final result = await service.getUser();
        expect(result.isOk, isTrue);
        final savedUser = (result as Ok<User>).value;
        expect(savedUser.avatarUrl, isNull);
      });

      test('應該正確序列化 null 的 lastLoginAt', () async {
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
          lastLoginAt: null, // null 值
        );

        await service.saveUser(user);

        final result = await service.getUser();
        expect(result.isOk, isTrue);
        final savedUser = (result as Ok<User>).value;
        expect(savedUser.lastLoginAt, isNull);
      });

      test('應該覆蓋先前儲存的使用者資料', () async {
        final oldUser = User(
          id: 'user-old',
          email: 'old@example.com',
          name: 'Old User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 1),
        );

        final newUser = User(
          id: 'user-new',
          email: 'new@example.com',
          name: 'New User',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 7, 15),
        );

        await service.saveUser(oldUser);
        await service.saveUser(newUser);

        // 應該只有新使用者
        final result = await service.getUser();
        expect(result.isOk, isTrue);
        final savedUser = (result as Ok<User>).value;
        expect(savedUser.id, 'user-new');
        expect(savedUser.email, 'new@example.com');
        expect(savedUser.name, 'New User');
      });

      test('應該正確序列化 DateTime 為 ISO 8601 格式', () async {
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 1, 15, 10, 30, 45),
          lastLoginAt: DateTime.utc(2024, 7, 15, 15, 45, 30),
        );

        await service.saveUser(user);

        // 驗證 JSON 格式
        final prefs = await SharedPreferences.getInstance();
        final jsonString = prefs.getString('user');
        expect(jsonString, contains('2024-01-15T10:30:45.000Z'));
        expect(jsonString, contains('2024-07-15T15:45:30.000Z'));
      });
    });

    group('getUser', () {
      test('未儲存時應該返回 Error', () async {
        final result = await service.getUser();

        expect(result.isError, isTrue);
      });

      test('應該正確讀取儲存的使用者資料', () async {
        final expectedUser = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 1, 15, 10, 30, 0),
          lastLoginAt: DateTime.utc(2024, 7, 15, 15, 45, 0),
        );
        await service.saveUser(expectedUser);

        final result = await service.getUser();

        expect(result.isOk, isTrue);
        final user = (result as Ok<User>).value;
        expect(user.id, expectedUser.id);
        expect(user.email, expectedUser.email);
        expect(user.name, expectedUser.name);
        expect(user.avatarUrl, expectedUser.avatarUrl);
        expect(user.emailVerified, expectedUser.emailVerified);
        expect(user.createdAt, expectedUser.createdAt);
        expect(user.lastLoginAt, expectedUser.lastLoginAt);
      });

      test('快取未過期時應該返回使用者資料', () async {
        // 儲存使用者 (快取 TTL 為 24 小時)
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );
        await service.saveUser(user);

        // 立即讀取 (未過期)
        final result = await service.getUser();

        expect(result.isOk, isTrue);
        final cachedUser = (result as Ok<User>).value;
        expect(cachedUser.id, 'user-123');
      });

      test('快取過期時應該返回 Error', () async {
        // 手動設置過期的快取
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );
        await service.saveUser(user);

        // 手動修改時間戳為 25 小時前 (超過 24 小時 TTL)
        final prefs = await SharedPreferences.getInstance();
        final expiredTimestamp =
            DateTime.now().millisecondsSinceEpoch - (25 * 60 * 60 * 1000);
        await prefs.setInt('user_timestamp', expiredTimestamp);

        final result = await service.getUser();

        expect(result.isError, isTrue);
      });

      test('快取剛好在 TTL 邊界時應該返回 Error', () async {
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );
        await service.saveUser(user);

        // 設置時間戳剛好為 24 小時前 + 1 毫秒
        final prefs = await SharedPreferences.getInstance();
        final boundaryTimestamp =
            DateTime.now().millisecondsSinceEpoch - (24 * 60 * 60 * 1000 + 1);
        await prefs.setInt('user_timestamp', boundaryTimestamp);

        final result = await service.getUser();

        expect(result.isError, isTrue);
      });

      test('JSON 解析錯誤時應該返回 Error', () async {
        // 手動設置無效的 JSON
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', 'invalid json {{{');
        await prefs.setInt(
          'user_timestamp',
          DateTime.now().millisecondsSinceEpoch,
        );

        final result = await service.getUser();

        expect(result.isError, isTrue);
      });

      test('缺少必要欄位時應該返回 Error', () async {
        // 手動設置不完整的 JSON (缺少 email)
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', '{"id": "user-123", "name": "Test"}');
        await prefs.setInt(
          'user_timestamp',
          DateTime.now().millisecondsSinceEpoch,
        );

        final result = await service.getUser();

        expect(result.isError, isTrue);
      });

      test('應該正確反序列化所有欄位類型', () async {
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          avatarUrl: 'https://example.com/avatar.jpg',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 1, 15, 10, 30, 45),
          lastLoginAt: DateTime.utc(2024, 7, 15, 15, 45, 30),
        );
        await service.saveUser(user);

        final result = await service.getUser();

        // 驗證所有欄位類型
        expect(result.isOk, isTrue);
        final savedUser = (result as Ok<User>).value;
        expect(savedUser.id, isA<String>());
        expect(savedUser.email, isA<String>());
        expect(savedUser.name, isA<String>());
        expect(savedUser.avatarUrl, isA<String?>());
        expect(savedUser.emailVerified, isA<bool>());
        expect(savedUser.createdAt, isA<DateTime>());
        expect(savedUser.lastLoginAt, isA<DateTime?>());
      });
    });

    group('clearUser', () {
      test('應該清除使用者資料', () async {
        // 先儲存使用者
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );
        await service.saveUser(user);

        await service.clearUser();

        final result = await service.getUser();
        expect(result.isError, isTrue);
      });

      test('應該清除使用者時間戳', () async {
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );
        await service.saveUser(user);

        await service.clearUser();

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('user'), isNull);
        expect(prefs.getInt('user_timestamp'), isNull);
      });

      test('多次呼叫 clearUser 不應拋出例外', () async {
        // Act & Assert
        await service.clearUser();
        await service.clearUser();
        await service.clearUser();

        final result = await service.getUser();
        expect(result.isError, isTrue);
      });

      test('清除後應該能重新儲存使用者', () async {
        final oldUser = User(
          id: 'user-old',
          email: 'old@example.com',
          name: 'Old User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 1),
        );
        await service.saveUser(oldUser);
        await service.clearUser();

        final newUser = User(
          id: 'user-new',
          email: 'new@example.com',
          name: 'New User',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 7, 15),
        );

        await service.saveUser(newUser);

        final result = await service.getUser();
        expect(result.isOk, isTrue);
        final savedUser = (result as Ok<User>).value;
        expect(savedUser.id, 'user-new');
        expect(savedUser.email, 'new@example.com');
      });
    });

    group('clearAll', () {
      test('應該清除使用者快取與設備快取', () async {
        // 儲存使用者資料
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );
        await service.saveUser(user);

        await service.clearAll();

        final result = await service.getUser();
        expect(result.isError, isTrue);

        // 驗證所有相關鍵值都被清除
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('user'), isNull);
        expect(prefs.getInt('user_timestamp'), isNull);
        expect(prefs.getString('devices'), isNull);
        expect(prefs.getInt('devices_timestamp'), isNull);
      });
    });

    group('整合場景測試', () {
      test('完整使用者生命週期: 儲存 → 讀取 → 更新 → 清除', () async {
        // 1. 首次登入儲存使用者
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
          lastLoginAt: DateTime.utc(2024, 1, 15),
        );
        await service.saveUser(user);

        // 2. 驗證儲存成功
        var result = await service.getUser();
        expect(result.isOk, isTrue);
        var cachedUser = (result as Ok<User>).value;
        expect(cachedUser.id, 'user-123');
        expect(cachedUser.emailVerified, false);

        // 3. 使用者驗證信箱後更新
        final updatedUser = user.copyWith(
          emailVerified: true,
          lastLoginAt: DateTime.utc(2024, 7, 15),
        );
        await service.saveUser(updatedUser);

        // 4. 驗證更新成功
        result = await service.getUser();
        expect(result.isOk, isTrue);
        cachedUser = (result as Ok<User>).value;
        expect(cachedUser.emailVerified, true);
        expect(cachedUser.lastLoginAt, DateTime.utc(2024, 7, 15));

        // 5. 登出時清除
        await service.clearUser();

        // 6. 驗證清除成功
        result = await service.getUser();
        expect(result.isError, isTrue);
      });

      test('TTL 過期後重新登入場景', () async {
        // 儲存使用者並手動設置為過期
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );
        await service.saveUser(user);

        final prefs = await SharedPreferences.getInstance();
        final expiredTimestamp =
            DateTime.now().millisecondsSinceEpoch - (25 * 60 * 60 * 1000);
        await prefs.setInt('user_timestamp', expiredTimestamp);

        // 快取過期,重新登入
        var result = await service.getUser();
        expect(result.isError, isTrue); // 快取已過期

        // 重新儲存使用者
        await service.saveUser(user);

        result = await service.getUser();
        expect(result.isOk, isTrue);
        final cachedUser = (result as Ok<User>).value;
        expect(cachedUser.id, 'user-123');
      });

      test('多次更新使用者資料場景', () async {
        var user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'User V1',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );

        // 多次更新
        await service.saveUser(user);

        user = user.copyWith(name: 'User V2');
        await service.saveUser(user);

        user = user.copyWith(name: 'User V3', emailVerified: true);
        await service.saveUser(user);

        user = user.copyWith(
          name: 'User V4',
          avatarUrl: 'https://example.com/avatar.jpg',
        );
        await service.saveUser(user);

        // 應該只保留最新版本
        final result = await service.getUser();
        expect(result.isOk, isTrue);
        final cachedUser = (result as Ok<User>).value;
        expect(cachedUser.name, 'User V4');
        expect(cachedUser.emailVerified, true);
        expect(cachedUser.avatarUrl, 'https://example.com/avatar.jpg');
      });
    });

    group('邊界情況', () {
      test('emailVerified 為 false 應該能正確儲存與讀取', () async {
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );

        // Act
        await service.saveUser(user);

        // Assert
        final result = await service.getUser();
        expect(result.isOk, isTrue);
        final savedUser = (result as Ok<User>).value;
        expect(savedUser.emailVerified, false);
      });

      test('包含特殊字元的使用者資料應該能儲存', () async {
        final user = User(
          id: 'user-123',
          email: 'test+special@example.com',
          name: 'Test "User" <O\'Reilly>',
          avatarUrl: 'https://example.com/avatar?size=100&format=jpg',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 1, 15),
        );

        await service.saveUser(user);

        // Assert
        final result = await service.getUser();
        expect(result.isOk, isTrue);
        final savedUser = (result as Ok<User>).value;
        expect(savedUser.email, 'test+special@example.com');
        expect(savedUser.name, 'Test "User" <O\'Reilly>');
        expect(
          savedUser.avatarUrl,
          'https://example.com/avatar?size=100&format=jpg',
        );
      });

      test('極長的字串應該能儲存', () async {
        final longString = 'a' * 10000;
        final user = User(
          id: longString,
          email: 'test@example.com',
          name: longString,
          avatarUrl: 'https://example.com/$longString',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 1, 15),
        );

        await service.saveUser(user);

        final result = await service.getUser();
        expect(result.isOk, isTrue);
        final savedUser = (result as Ok<User>).value;
        expect(savedUser.id, longString);
        expect(savedUser.name, longString);
        expect(savedUser.avatarUrl, 'https://example.com/$longString');
      });

      test('快取剛好在 TTL 邊界內應該返回資料', () async {
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: false,
          createdAt: DateTime.utc(2024, 1, 15),
        );
        await service.saveUser(user);

        // 設置時間戳剛好為 24 小時前 - 1 毫秒 (還在有效期內)
        final prefs = await SharedPreferences.getInstance();
        final boundaryTimestamp =
            DateTime.now().millisecondsSinceEpoch - (24 * 60 * 60 * 1000 - 1);
        await prefs.setInt('user_timestamp', boundaryTimestamp);

        final result = await service.getUser();

        expect(result.isOk, isTrue);
        final cachedUser = (result as Ok<User>).value;
        expect(cachedUser.id, 'user-123');
      });

      test('DateTime 包含毫秒應該能正確序列化', () async {
        final user = User(
          id: 'user-123',
          email: 'test@example.com',
          name: 'Test User',
          emailVerified: true,
          createdAt: DateTime.utc(2024, 1, 15, 10, 30, 45, 123),
          lastLoginAt: DateTime.utc(2024, 7, 15, 15, 45, 30, 456),
        );

        await service.saveUser(user);

        final result = await service.getUser();
        expect(result.isOk, isTrue);
        final savedUser = (result as Ok<User>).value;
        expect(savedUser.createdAt, user.createdAt);
        expect(savedUser.lastLoginAt, user.lastLoginAt);
      });
    });
  });
}
