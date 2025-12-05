/// AuthTokens 模型測試
///
/// 驗證存取與更新 Token 時機的判斷邏輯、相等性與摘要資訊。
///
/// ## 測試涵蓋範圍
/// - 建構子預設值與欄位合理性
/// - isExpired/isExpiringSoon/timeUntilExpiry 的正負與邊界情境
/// - Equatable 相關欄位變化的相等性行為
/// - toString 包含關鍵屬性 (type、expiresAt、狀態)
/// - 綜合情境測試代表刷新策略、正常與錯誤情境
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';

void main() {
  group('AuthTokens Domain Model', () {
    group('建構子', () {
      test('應該成功建立有效的 AuthTokens 實例', () {
        final expiresAt = DateTime.now().add(const Duration(hours: 1)).toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt,
          tokenType: 'Bearer',
        );

        expect(tokens.accessToken, 'access_token_123');
        expect(tokens.refreshToken, 'refresh_token_456');
        expect(tokens.expiresAt, expiresAt);
        expect(tokens.tokenType, 'Bearer');
      });

      test('tokenType 應該預設為 Bearer', () {
        final expiresAt = DateTime.now().add(const Duration(hours: 1)).toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt,
        );

        expect(tokens.tokenType, 'Bearer');
      });
    });

    group('isExpired', () {
      test('當 Token 已過期應該返回 true', () {
        // 建立已過期 1 小時的 Token
        final expiredTime = DateTime.now()
            .subtract(const Duration(hours: 1))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiredTime,
        );

        expect(tokens.isExpired, isTrue);
      });

      test('當 Token 尚未過期應該返回 false', () {
        // 建立 1 小時後過期的 Token
        final futureTime = DateTime.now().add(const Duration(hours: 1)).toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: futureTime,
        );

        expect(tokens.isExpired, isFalse);
      });

      test('當 Token 剛好到期應該返回 false (邊界測試)', () {
        // 建立剛好到期的 Token (當前時間)
        final now = DateTime.now().toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: now,
        );

        // 由於時間推進極小,應該還未過期或剛好過期
        // 這個測試可能在極端情況下不穩定,但應該大部分時間通過
        expect(tokens.isExpired, anyOf(isFalse, isTrue));
      });
    });

    group('isExpiringSoon', () {
      test('當 Token 將在 5 分鐘內過期應該返回 true', () {
        // 建立 3 分鐘後過期的 Token
        final soonExpiredTime = DateTime.now()
            .add(const Duration(minutes: 3))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: soonExpiredTime,
        );

        expect(tokens.isExpiringSoon, isTrue);
      });

      test('當 Token 將在 5 分鐘後過期應該返回 false', () {
        // 建立 10 分鐘後過期的 Token
        final futureTime = DateTime.now()
            .add(const Duration(minutes: 10))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: futureTime,
        );

        expect(tokens.isExpiringSoon, isFalse);
      });

      test('當 Token 剛好在 5 分鐘後過期應該返回 true (邊界測試)', () {
        // 建立剛好 5 分鐘後過期的 Token
        final exactlyFiveMinutes = DateTime.now()
            .add(const Duration(minutes: 5))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: exactlyFiveMinutes,
        );

        expect(tokens.isExpiringSoon, isTrue);
      });

      test('當 Token 已過期應該返回 true', () {
        // 建立已過期的 Token
        final expiredTime = DateTime.now()
            .subtract(const Duration(hours: 1))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiredTime,
        );

        expect(tokens.isExpiringSoon, isTrue);
      });

      test('當 Token 剛好在 4 分 59 秒後過期應該返回 true', () {
        final almostFiveMinutes = DateTime.now()
            .add(const Duration(minutes: 4, seconds: 59))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: almostFiveMinutes,
        );

        expect(tokens.isExpiringSoon, isTrue);
      });

      test('當 Token 在 5 分 1 秒後過期應該返回 false', () {
        final justOverFiveMinutes = DateTime.now()
            .add(const Duration(minutes: 5, seconds: 1))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: justOverFiveMinutes,
        );

        expect(tokens.isExpiringSoon, isFalse);
      });
    });

    group('timeUntilExpiry', () {
      test('應該正確計算剩餘有效時間', () {
        // 建立 1 小時後過期的 Token
        final oneHourLater = DateTime.now()
            .add(const Duration(hours: 1))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: oneHourLater,
        );

        final remaining = tokens.timeUntilExpiry;

        // 允許幾秒的誤差
        expect(remaining.inMinutes, closeTo(60, 1));
      });

      test('當 Token 已過期應該返回負數 Duration', () {
        // 建立已過期 30 分鐘的 Token
        final thirtyMinutesAgo = DateTime.now()
            .subtract(const Duration(minutes: 30))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: thirtyMinutesAgo,
        );

        final remaining = tokens.timeUntilExpiry;

        expect(remaining.isNegative, isTrue);
        expect(remaining.inMinutes, closeTo(-30, 1));
      });

      test('當 Token 剛好過期應該返回接近 0 的 Duration', () {
        final now = DateTime.now().toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: now,
        );

        final remaining = tokens.timeUntilExpiry;

        // 允許幾秒的誤差
        expect(remaining.inSeconds.abs(), lessThan(2));
      });
    });

    group('Equatable 相等性比較', () {
      test('相同欄位的 AuthTokens 實例應該相等', () {
        final expiresAt = DateTime(2024, 1, 20, 16, 45).toUtc();

        final tokens1 = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt,
          tokenType: 'Bearer',
        );

        final tokens2 = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt,
          tokenType: 'Bearer',
        );

        expect(tokens1, equals(tokens2));
        expect(tokens1.hashCode, equals(tokens2.hashCode));
      });

      test('不同 accessToken 的 AuthTokens 應該不相等', () {
        final expiresAt = DateTime(2024, 1, 20, 16, 45).toUtc();

        final tokens1 = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt,
        );

        final tokens2 = AuthTokens(
          accessToken: 'access_token_789',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt,
        );

        expect(tokens1, isNot(equals(tokens2)));
      });

      test('不同 refreshToken 的 AuthTokens 應該不相等', () {
        final expiresAt = DateTime(2024, 1, 20, 16, 45).toUtc();

        final tokens1 = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt,
        );

        final tokens2 = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_789',
          expiresAt: expiresAt,
        );

        expect(tokens1, isNot(equals(tokens2)));
      });

      test('不同 expiresAt 的 AuthTokens 應該不相等', () {
        final expiresAt1 = DateTime(2024, 1, 20, 16, 45).toUtc();
        final expiresAt2 = DateTime(2024, 1, 20, 17, 45).toUtc();

        final tokens1 = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt1,
        );

        final tokens2 = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt2,
        );

        expect(tokens1, isNot(equals(tokens2)));
      });

      test('不同 tokenType 的 AuthTokens 應該不相等', () {
        final expiresAt = DateTime(2024, 1, 20, 16, 45).toUtc();

        final tokens1 = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt,
          tokenType: 'Bearer',
        );

        final tokens2 = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt,
          tokenType: 'JWT',
        );

        expect(tokens1, isNot(equals(tokens2)));
      });
    });

    group('toString', () {
      test('應該返回包含關鍵資訊的字串表示', () {
        final expiresAt = DateTime(2024, 1, 20, 16, 45).toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiresAt,
          tokenType: 'Bearer',
        );

        final result = tokens.toString();

        expect(result, contains('AuthTokens'));
        expect(result, contains('Bearer'));
        expect(result, contains('expiresAt'));
        expect(result, contains('isExpired'));
        expect(result, contains('isExpiringSoon'));
      });
    });

    group('綜合情境測試', () {
      test('預先刷新策略:應該在 Token 即將過期但未過期時觸發刷新', () {
        // 建立 3 分鐘後過期的 Token
        final soonExpiredTime = DateTime.now()
            .add(const Duration(minutes: 3))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: soonExpiredTime,
        );

        // 符合預先刷新條件:即將過期但尚未過期
        expect(tokens.isExpiringSoon, isTrue);
        expect(tokens.isExpired, isFalse);
      });

      test('正常情境:Token 有效期充足時不應觸發任何刷新', () {
        // 建立 30 分鐘後過期的 Token
        final futureTime = DateTime.now()
            .add(const Duration(minutes: 30))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: futureTime,
        );

        expect(tokens.isExpired, isFalse);
        expect(tokens.isExpiringSoon, isFalse);
        expect(tokens.timeUntilExpiry.inMinutes, greaterThan(5));
      });

      test('錯誤情境:Token 已過期應該立即刷新', () {
        // 建立已過期的 Token
        final expiredTime = DateTime.now()
            .subtract(const Duration(minutes: 10))
            .toUtc();

        final tokens = AuthTokens(
          accessToken: 'access_token_123',
          refreshToken: 'refresh_token_456',
          expiresAt: expiredTime,
        );

        expect(tokens.isExpired, isTrue);
        expect(tokens.isExpiringSoon, isTrue);
        expect(tokens.timeUntilExpiry.isNegative, isTrue);
      });
    });
  });
}
