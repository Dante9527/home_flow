/// Result 型別的測試套件。
///
/// 此測試檔案驗證 [Result] 型別的所有功能,包括建構子、模式匹配、
/// 函數式操作(map、fold、when)以及同步與非同步的錯誤處理。
///
/// ## 測試涵蓋範圍
///
/// - **建構子測試**: 驗證 Result.ok() 和 Result.error() 的正確建立
/// - **toString 測試**: 確保除錯輸出格式正確
/// - **模式匹配測試**: 驗證 Dart 3 的密封類別模式匹配功能
/// - **函數式操作測試**: 測試 map、fold、when 等方法
/// - **輔助方法測試**: getOrElse 和 getOrThrow 的行為驗證
/// - **工廠方法測試**: Result.from() 和 Result.fromAsync() 的例外捕捉
///
/// ## TDD 實踐
///
/// 此測試檔案遵循 Test-Driven Development (TDD) 原則:
/// 1. 先撰寫測試定義預期行為
/// 2. 實作最小程式碼使測試通過
/// 3. 重構並保持測試通過
///
/// 所有測試遵循 AAA 模式:
/// - Arrange(準備): 設定測試資料
/// - Act(執行): 執行待測程式碼
/// - Assert(驗證): 驗證預期結果
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/utils/result.dart';

void main() {
  group('Result', () {
    group('建構子', () {
      test('Result.ok 建立 Ok 實例', () {
        // Act
        final result = Result<int>.ok(42);

        // Assert
        expect(result, isA<Ok<int>>());
        final ok = result as Ok<int>;
        expect(ok.value, 42);
      });

      test('Result.error 建立 Error 實例', () {
        // Arrange
        final exception = Exception('test error');

        // Act
        final result = Result<int>.error(exception);

        // Assert
        expect(result, isA<Error<int>>());
        final error = result as Error<int>;
        expect(error.error, exception);
      });

      test('Result 支援不同型別', () {
        // Act
        final intResult = Result<int>.ok(42);
        final stringResult = Result<String>.ok('hello');
        final boolResult = Result<bool>.ok(true);

        // Assert
        expect(intResult, isA<Ok<int>>());
        expect(stringResult, isA<Ok<String>>());
        expect(boolResult, isA<Ok<bool>>());
      });
    });

    group('toString', () {
      test('Ok toString 包含型別和值', () {
        // Arrange
        final ok = Result<int>.ok(42);

        // Act
        final string = ok.toString();

        // Assert
        expect(string, 'Result<int>.ok(42)');
      });

      test('Error toString 包含型別和錯誤', () {
        // Arrange
        final exception = Exception('test error');
        final error = Result<int>.error(exception);

        // Act
        final string = error.toString();

        // Assert
        expect(string, 'Result<int>.error(Exception: test error)');
      });

      test('Ok toString 支援 String 型別', () {
        // Arrange
        final ok = Result<String>.ok('hello');

        // Act
        final string = ok.toString();

        // Assert
        expect(string, 'Result<String>.ok(hello)');
      });
    });

    group('模式匹配', () {
      test('可以用模式匹配 Ok', () {
        // Arrange
        final result = Result<int>.ok(42);
        int? extracted;

        // Act
        switch (result) {
          case Ok(:final value):
            extracted = value;
          case Error():
            extracted = null;
        }

        // Assert
        expect(extracted, 42);
      });

      test('可以用模式匹配 Error', () {
        // Arrange
        final exception = Exception('test error');
        final result = Result<int>.error(exception);
        Exception? extracted;

        // Act
        switch (result) {
          case Ok():
            extracted = null;
          case Error(:final error):
            extracted = error;
        }

        // Assert
        expect(extracted, exception);
      });

      test('密封類別確保窮盡匹配', () {
        // Arrange
        final result = Result<int>.ok(42);

        // Act - this should compile because Result is sealed
        final value = switch (result) {
          Ok(:final value) => value,
          Error() => 0,
        };

        // Assert
        expect(value, 42);
      });
    });

    group('map', () {
      test('轉換 Ok 的值', () {
        // Arrange
        final result = Result<int>.ok(5);

        // Act
        final mapped = result.map((value) => value * 2);

        // Assert
        expect(mapped, isA<Ok<int>>());
        final ok = mapped as Ok<int>;
        expect(ok.value, 10);
      });

      test('保持 Error 不變', () {
        // Arrange
        final exception = Exception('test error');
        final result = Result<int>.error(exception);

        // Act
        final mapped = result.map((value) => value * 2);

        // Assert
        expect(mapped, isA<Error<int>>());
        final error = mapped as Error<int>;
        expect(error.error, exception);
      });

      test('可以轉換為不同型別', () {
        // Arrange
        final result = Result<int>.ok(42);

        // Act
        final mapped = result.map((value) => value.toString());

        // Assert
        expect(mapped, isA<Ok<String>>());
        final ok = mapped as Ok<String>;
        expect(ok.value, '42');
      });
    });

    group('fold', () {
      test('對 Ok 結果呼叫 onOk', () {
        // Arrange
        final result = Result<int>.ok(10);

        // Act
        final folded = result.fold(
          onOk: (value) => 'Success: $value',
          onError: (error) => 'Error: $error',
        );

        // Assert
        expect(folded, 'Success: 10');
      });

      test('對 Error 結果呼叫 onError', () {
        // Arrange
        final exception = Exception('test error');
        final result = Result<int>.error(exception);

        // Act
        final folded = result.fold(
          onOk: (value) => 'Success: $value',
          onError: (error) => 'Error: $error',
        );

        // Assert
        expect(folded, 'Error: Exception: test error');
      });

      test('可以回傳不同型別', () {
        // Arrange
        final result = Result<String>.ok('hello');

        // Act
        final folded = result.fold<int>(
          onOk: (value) => value.length,
          onError: (error) => -1,
        );

        // Assert
        expect(folded, 5);
      });
    });

    group('when', () {
      test('對 Ok 結果呼叫 onOk', () {
        // Arrange
        final result = Result<int>.ok(10);
        String? called;

        // Act
        result.when(
          onOk: (value) => called = 'ok: $value',
          onError: (error) => called = 'error: $error',
        );

        // Assert
        expect(called, 'ok: 10');
      });

      test('對 Error 結果呼叫 onError', () {
        // Arrange
        final exception = Exception('test error');
        final result = Result<int>.error(exception);
        String? called;

        // Act
        result.when(
          onOk: (value) => called = 'ok: $value',
          onError: (error) => called = 'error: $error',
        );

        // Assert
        expect(called, 'error: Exception: test error');
      });
    });

    group('getOrElse', () {
      test('對 Ok 結果回傳值', () {
        // Arrange
        final result = Result<int>.ok(42);

        // Act
        final value = result.getOrElse(0);

        // Assert
        expect(value, 42);
      });

      test('對 Error 結果回傳預設值', () {
        // Arrange
        final exception = Exception('test error');
        final result = Result<int>.error(exception);

        // Act
        final value = result.getOrElse(0);

        // Assert
        expect(value, 0);
      });
    });

    group('getOrThrow', () {
      test('對 Ok 結果回傳值', () {
        // Arrange
        final result = Result<int>.ok(42);

        // Act
        final value = result.getOrThrow();

        // Assert
        expect(value, 42);
      });

      test('對 Error 結果拋出例外', () {
        // Arrange
        final exception = Exception('test error');
        final result = Result<int>.error(exception);

        // Act & Assert
        expect(() => result.getOrThrow(), throwsA(exception));
      });
    });

    group('Result.from', () {
      test('計算成功時回傳 Ok', () {
        // Act
        final result = Result.from(() => 42);

        // Assert
        expect(result, isA<Ok<int>>());
        final ok = result as Ok<int>;
        expect(ok.value, 42);
      });

      test('計算拋出例外時回傳 Error', () {
        // Arrange
        final exception = Exception('computation failed');

        // Act
        final result = Result<int>.from(() => throw exception);

        // Assert
        expect(result, isA<Error<int>>());
        final error = result as Error<int>;
        expect(error.error, exception);
      });

      test('支援複雜計算', () {
        // Act
        final result = Result.from(() {
          final a = 10;
          final b = 20;
          return a + b;
        });

        // Assert
        expect(result, isA<Ok<int>>());
        final ok = result as Ok<int>;
        expect(ok.value, 30);
      });
    });

    group('Result.fromAsync', () {
      test('非同步計算成功時回傳 Ok', () async {
        // Act
        final result = await Result.fromAsync(() async {
          await Future.delayed(Duration.zero);
          return 42;
        });

        // Assert
        expect(result, isA<Ok<int>>());
        final ok = result as Ok<int>;
        expect(ok.value, 42);
      });

      test('非同步計算拋出例外時回傳 Error', () async {
        // Arrange
        final exception = Exception('async failed');

        // Act
        final result = await Result.fromAsync<int>(() async {
          await Future.delayed(Duration.zero);
          throw exception;
        });

        // Assert
        expect(result, isA<Error<int>>());
        final error = result as Error<int>;
        expect(error.error, exception);
      });

      test('支援 Future 計算', () async {
        // Act
        final result = await Result.fromAsync(() async {
          await Future.delayed(Duration.zero);
          return 'hello world';
        });

        // Assert
        expect(result, isA<Ok<String>>());
        final ok = result as Ok<String>;
        expect(ok.value, 'hello world');
      });
    });
  });
}
