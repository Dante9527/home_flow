/// Result 型別測試
///
/// 驗證 Result.ok/error 的模式匹配、函數式操作與同步/非同步錯誤處理。
///
/// ## 測試涵蓋範圍
/// - 建構子與 toString 格式
/// - Dart 3 密封類別的模式匹配
/// - map/fold/when 等函數式操作
/// - getOrElse/getOrThrow 輔助方法
/// - from/fromAsync 工廠的例外捕捉
/// - foldAsync 非同步操作與例外傳播
/// - flatMapAsync 鏈式操作與錯誤傳播
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/utils/result.dart';

void main() {
  group('Result', () {
    group('建構子', () {
      test('Result.ok 建立 Ok 實例', () {
        final result = Result<int>.ok(42);

        expect(result, isA<Ok<int>>());
        final ok = result as Ok<int>;
        expect(ok.value, 42);
      });

      test('Result.error 建立 Error 實例', () {
        final exception = Exception('test error');

        final result = Result<int>.error(exception);

        expect(result, isA<Error<int>>());
        final error = result as Error<int>;
        expect(error.error, exception);
      });

      test('Result 支援不同型別', () {
        final intResult = Result<int>.ok(42);
        final stringResult = Result<String>.ok('hello');
        final boolResult = Result<bool>.ok(true);

        expect(intResult, isA<Ok<int>>());
        expect(stringResult, isA<Ok<String>>());
        expect(boolResult, isA<Ok<bool>>());
      });
    });

    group('toString', () {
      test('Ok toString 包含型別和值', () {
        final ok = Result<int>.ok(42);

        final string = ok.toString();

        expect(string, 'Result<int>.ok(42)');
      });

      test('Error toString 包含型別和錯誤', () {
        final exception = Exception('test error');
        final error = Result<int>.error(exception);

        final string = error.toString();

        expect(string, 'Result<int>.error(Exception: test error)');
      });

      test('Ok toString 支援 String 型別', () {
        final ok = Result<String>.ok('hello');

        final string = ok.toString();

        expect(string, 'Result<String>.ok(hello)');
      });
    });

    group('模式匹配', () {
      test('可以用模式匹配 Ok', () {
        final result = Result<int>.ok(42);
        int? extracted;

        switch (result) {
          case Ok(:final value):
            extracted = value;
          case Error():
            extracted = null;
        }

        expect(extracted, 42);
      });

      test('可以用模式匹配 Error', () {
        final exception = Exception('test error');
        final result = Result<int>.error(exception);
        Exception? extracted;

        switch (result) {
          case Ok():
            extracted = null;
          case Error(:final error):
            extracted = error;
        }

        expect(extracted, exception);
      });

      test('密封類別確保窮盡匹配', () {
        final result = Result<int>.ok(42);

        final value = switch (result) {
          Ok(:final value) => value,
          Error() => 0,
        };

        expect(value, 42);
      });
    });

    group('map', () {
      test('轉換 Ok 的值', () {
        final result = Result<int>.ok(5);

        final mapped = result.map((value) => value * 2);

        expect(mapped, isA<Ok<int>>());
        final ok = mapped as Ok<int>;
        expect(ok.value, 10);
      });

      test('保持 Error 不變', () {
        final exception = Exception('test error');
        final result = Result<int>.error(exception);

        final mapped = result.map((value) => value * 2);

        expect(mapped, isA<Error<int>>());
        final error = mapped as Error<int>;
        expect(error.error, exception);
      });

      test('可以轉換為不同型別', () {
        final result = Result<int>.ok(42);

        final mapped = result.map((value) => value.toString());

        expect(mapped, isA<Ok<String>>());
        final ok = mapped as Ok<String>;
        expect(ok.value, '42');
      });
    });

    group('fold', () {
      test('對 Ok 結果呼叫 onOk', () {
        final result = Result<int>.ok(10);

        final folded = result.fold(
          onOk: (value) => 'Success: $value',
          onError: (error) => 'Error: $error',
        );

        expect(folded, 'Success: 10');
      });

      test('對 Error 結果呼叫 onError', () {
        final exception = Exception('test error');
        final result = Result<int>.error(exception);

        final folded = result.fold(
          onOk: (value) => 'Success: $value',
          onError: (error) => 'Error: $error',
        );

        expect(folded, 'Error: Exception: test error');
      });

      test('可以回傳不同型別', () {
        final result = Result<String>.ok('hello');

        final folded = result.fold<int>(
          onOk: (value) => value.length,
          onError: (error) => -1,
        );

        expect(folded, 5);
      });
    });

    group('when', () {
      test('對 Ok 結果呼叫 onOk', () {
        final result = Result<int>.ok(10);
        String? called;

        result.when(
          onOk: (value) => called = 'ok: $value',
          onError: (error) => called = 'error: $error',
        );

        expect(called, 'ok: 10');
      });

      test('對 Error 結果呼叫 onError', () {
        final exception = Exception('test error');
        final result = Result<int>.error(exception);
        String? called;

        result.when(
          onOk: (value) => called = 'ok: $value',
          onError: (error) => called = 'error: $error',
        );

        expect(called, 'error: Exception: test error');
      });
    });

    group('getOrElse', () {
      test('對 Ok 結果回傳值', () {
        final result = Result<int>.ok(42);

        final value = result.getOrElse(0);

        expect(value, 42);
      });

      test('對 Error 結果回傳預設值', () {
        final exception = Exception('test error');
        final result = Result<int>.error(exception);

        final value = result.getOrElse(0);

        expect(value, 0);
      });
    });

    group('getOrThrow', () {
      test('對 Ok 結果回傳值', () {
        final result = Result<int>.ok(42);

        final value = result.getOrThrow();

        expect(value, 42);
      });

      test('對 Error 結果拋出例外', () {
        final exception = Exception('test error');
        final result = Result<int>.error(exception);

        expect(() => result.getOrThrow(), throwsA(exception));
      });
    });

    group('Result.from', () {
      test('計算成功時回傳 Ok', () {
        final result = Result.from(() => 42);

        expect(result, isA<Ok<int>>());
        final ok = result as Ok<int>;
        expect(ok.value, 42);
      });

      test('計算拋出例外時回傳 Error', () {
        final exception = Exception('computation failed');

        final result = Result<int>.from(() => throw exception);

        expect(result, isA<Error<int>>());
        final error = result as Error<int>;
        expect(error.error, exception);
      });

      test('支援複雜計算', () {
        final result = Result.from(() {
          final a = 10;
          final b = 20;
          return a + b;
        });

        expect(result, isA<Ok<int>>());
        final ok = result as Ok<int>;
        expect(ok.value, 30);
      });
    });

    group('Result.fromAsync', () {
      test('非同步計算成功時回傳 Ok', () async {
        final result = await Result.fromAsync(() async {
          await Future.delayed(Duration.zero);
          return 42;
        });

        expect(result, isA<Ok<int>>());
        final ok = result as Ok<int>;
        expect(ok.value, 42);
      });

      test('非同步計算拋出例外時回傳 Error', () async {
        final exception = Exception('async failed');

        final result = await Result.fromAsync<int>(() async {
          await Future.delayed(Duration.zero);
          throw exception;
        });

        expect(result, isA<Error<int>>());
        final error = result as Error<int>;
        expect(error.error, exception);
      });

      test('支援 Future 計算', () async {
        final result = await Result.fromAsync(() async {
          await Future.delayed(Duration.zero);
          return 'hello world';
        });

        expect(result, isA<Ok<String>>());
        final ok = result as Ok<String>;
        expect(ok.value, 'hello world');
      });
    });

    group('foldAsync', () {
      test('Ok 情況下應執行 onOk 非同步操作', () async {
        final result = Result<int>.ok(42);

        final output = await result.foldAsync(
          onOk: (value) async {
            await Future.delayed(const Duration(milliseconds: 10));
            return value * 2;
          },
          onError: (error) async => -1,
        );

        expect(output, 84);
      });

      test('Error 情況下應執行 onError 非同步操作', () async {
        final exception = Exception('test error');
        final result = Result<int>.error(exception);

        final output = await result.foldAsync(
          onOk: (value) async => value * 2,
          onError: (error) async {
            await Future.delayed(const Duration(milliseconds: 10));
            return -1;
          },
        );

        expect(output, -1);
      });

      test('onOk 拋出異常時應正確傳播', () async {
        final result = Result<int>.ok(42);

        expect(
          () => result.foldAsync(
            onOk: (value) async => throw Exception('測試異常'),
            onError: (error) async => -1,
          ),
          throwsA(isA<Exception>()),
        );
      });

      test('onError 拋出異常時應正確傳播', () async {
        final exception = Exception('test error');
        final result = Result<int>.error(exception);

        expect(
          () => result.foldAsync(
            onOk: (value) async => value * 2,
            onError: (error) async => throw Exception('處理錯誤時出錯'),
          ),
          throwsA(isA<Exception>()),
        );
      });

      test('可以回傳不同型別', () async {
        final result = Result<String>.ok('hello');

        final output = await result.foldAsync<int>(
          onOk: (value) async {
            await Future.delayed(Duration.zero);
            return value.length;
          },
          onError: (error) async => -1,
        );

        expect(output, 5);
      });

      test('支援複雜的非同步操作', () async {
        final result = Result<int>.ok(10);

        final output = await result.foldAsync(
          onOk: (value) async {
            // 模擬複雜的非同步操作
            await Future.delayed(const Duration(milliseconds: 10));
            final doubled = value * 2;
            await Future.delayed(const Duration(milliseconds: 10));
            return 'Result: $doubled';
          },
          onError: (error) async => 'Error: $error',
        );

        expect(output, 'Result: 20');
      });
    });

    group('flatMapAsync', () {
      test('Ok 且轉換成功時應回傳轉換後的 Ok', () async {
        final result = Result<int>.ok(42);

        final output = await result.flatMapAsync(
          (value) async => Result.ok(value * 2),
        );

        expect(output, isA<Ok<int>>());
        final ok = output as Ok<int>;
        expect(ok.value, 84);
      });

      test('Ok 但轉換失敗時應回傳轉換的 Error', () async {
        final result = Result<int>.ok(42);
        final transformException = Exception('轉換失敗');

        final output = await result.flatMapAsync<int>(
          (value) async => Result.error(transformException),
        );

        expect(output, isA<Error<int>>());
        final error = output as Error<int>;
        expect(error.error, transformException);
      });

      test('Error 時應直接傳播錯誤不執行轉換', () async {
        final originalException = Exception('原始錯誤');
        final result = Result<int>.error(originalException);
        var transformCalled = false;

        final output = await result.flatMapAsync((value) async {
          transformCalled = true;
          return Result.ok(value * 2);
        });

        expect(transformCalled, false);
        expect(output, isA<Error<int>>());
        final error = output as Error<int>;
        expect(error.error, originalException);
      });

      test('可以轉換為不同型別', () async {
        final result = Result<int>.ok(42);

        final output = await result.flatMapAsync(
          (value) async => Result.ok('數值: $value'),
        );

        expect(output, isA<Ok<String>>());
        final ok = output as Ok<String>;
        expect(ok.value, '數值: 42');
      });
    });
  });
}
