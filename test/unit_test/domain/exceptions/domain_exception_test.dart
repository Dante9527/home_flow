/// Domain 例外測試
///
/// 驗證 domain_exception.dart 中定義的例外類型繼承體系與錯誤訊息。
///
/// ## 測試涵蓋範圍
/// - 所有例外類型繼承自 DomainException
/// - AuthenticationException、ConflictException、ConnectivityException、NotFoundException、ValidationException
/// - 例外訊息包含在 toString() 中
/// - cause 欄位正確追蹤原始錯誤
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';

void main() {
  test('各例外應繼承 DomainException 並包含訊息/原因', () {
    final cause = Exception('root cause');

    final authentication = AuthenticationException('unauthorized');
    final conflict = ConflictException('conflict');
    final connectivity = ConnectivityException('offline');
    final notFound = NotFoundException('missing');
    final validation = ValidationException('invalid', cause: cause);

    final exceptions = [
      authentication,
      conflict,
      connectivity,
      notFound,
      validation,
    ];

    for (final exception in exceptions) {
      expect(exception, isA<DomainException>());
      expect(exception.toString(), contains(exception.message));
    }

    expect(validation.cause, cause);
  });

  group('AuthenticationException', () {
    test('應該正確建立認證失敗例外', () {
      const exception = AuthenticationException('Token 無效');

      expect(exception, isA<DomainException>());
      expect(exception.message, 'Token 無效');
      expect(exception.cause, isNull);
      expect(exception.stackTrace, isNull);
    });

    test('應該支援包含原始錯誤的認證失敗例外', () {
      final cause = Exception('Network error');

      final exception = AuthenticationException('登入失敗', cause);

      expect(exception.message, '登入失敗');
      expect(exception.cause, cause);
    });

    test('應該支援包含堆疊追蹤的認證失敗例外', () {
      final stackTrace = StackTrace.current;

      final exception = AuthenticationException('Token 過期', null, stackTrace);

      expect(exception.message, 'Token 過期');
      expect(exception.stackTrace, stackTrace);
    });

    test('toString 應該包含例外類型和訊息', () {
      const exception = AuthenticationException('帳號或密碼錯誤');

      final result = exception.toString();

      expect(result, contains('AuthenticationException'));
      expect(result, contains('帳號或密碼錯誤'));
    });

    test('應該使用預設訊息建立認證失敗例外', () {
      const exception = AuthenticationException();

      expect(exception.message, '認證失敗');
    });
  });

  group('ConflictException', () {
    test('應該包含訊息與原因', () {
      final cause = Exception('duplicate id');
      final exception = ConflictException('資源重複', cause: cause);

      expect(exception.message, '資源重複');
      expect(exception.cause, cause);
      expect(exception.toString(), contains('ConflictException'));
    });
  });

  group('ConnectivityException', () {
    test('應該包含訊息與原因', () {
      final cause = Exception('socket error');
      final exception = ConnectivityException('網路中斷', cause: cause);

      expect(exception.message, '網路中斷');
      expect(exception.cause, cause);
      expect(exception.toString(), contains('ConnectivityException'));
    });
  });

  group('NotFoundException', () {
    test('應該正確建立資源找不到例外', () {
      // Arrange & Act
      const exception = NotFoundException('找不到設備 ID: device-123');

      // Assert
      expect(exception, isA<DomainException>());
      expect(exception.message, '找不到設備 ID: device-123');
      expect(exception.cause, isNull);
    });

    test('toString 應該包含例外類型和訊息', () {
      // Arrange
      const exception = NotFoundException('找不到場景');

      // Act
      final result = exception.toString();

      // Assert
      expect(result, contains('NotFoundException'));
      expect(result, contains('找不到場景'));
    });
  });

  group('ValidationException', () {
    test('應該正確建立驗證失敗例外並包含訊息', () {
      // Arrange & Act
      const exception = ValidationException('欄位不可為空');

      // Assert
      expect(exception, isA<DomainException>());
      expect(exception.message, '欄位不可為空');
      expect(exception.cause, isNull);
    });

    test('應該支援包含原始錯誤的驗證失敗例外', () {
      // Arrange
      final cause = FormatException('Invalid format');

      // Act
      final exception = ValidationException('日期格式錯誤', cause: cause);

      // Assert
      expect(exception.message, '日期格式錯誤');
      expect(exception.cause, cause);
      expect(exception.toString(), contains('ValidationException'));
      expect(exception.toString(), contains('日期格式錯誤'));
    });
  });
}
