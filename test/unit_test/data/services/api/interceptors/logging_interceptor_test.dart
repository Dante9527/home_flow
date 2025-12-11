/// LoggingInterceptor 簡單行為測試
///
/// 確認 onRequest/onResponse/onError 皆會將控制權交回 handler
///
/// ## 測試涵蓋範圍
/// - onRequest 呼叫 handler.next 才能繼續請求
/// - onResponse 交還結果給 handler.next
/// - onError 於錯誤時也回傳 handler.next
library;

import 'package:dio/dio.dart';
import 'package:home_flow/data/services/api/interceptors/logging_interceptor.dart';
import 'package:mockito/mockito.dart';
import 'package:test/test.dart';

class _MockRequestHandler extends Mock implements RequestInterceptorHandler {}

class _MockResponseHandler extends Mock implements ResponseInterceptorHandler {}

class _MockErrorHandler extends Mock implements ErrorInterceptorHandler {}

void main() {
  group('LoggingInterceptor', () {
    late LoggingInterceptor interceptor;

    setUp(() {
      interceptor = LoggingInterceptor();
    });

    test('onRequest 會呼叫 handler.next', () {
      final handler = _MockRequestHandler();
      final options = RequestOptions(path: '/health');

      interceptor.onRequest(options, handler);

      verify(handler.next(options)).called(1);
    });

    test('onResponse 會呼叫 handler.next', () {
      final handler = _MockResponseHandler();
      final options = RequestOptions(path: '/health');
      final response = Response(requestOptions: options, statusCode: 200);

      interceptor.onResponse(response, handler);

      verify(handler.next(response)).called(1);
    });

    test('onError 會呼叫 handler.next', () {
      final handler = _MockErrorHandler();
      final options = RequestOptions(path: '/health');
      final error = DioException(
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: 500),
        type: DioExceptionType.badResponse,
      );

      interceptor.onError(error, handler);

      verify(handler.next(error)).called(1);
    });
  });
}
