/// HTTP 日誌攔截器
///
/// 記錄 Dio HTTP 請求與響應的詳細資訊,包含請求方法、URL、標頭、資料與錯誤
library;

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

/// 日誌攔截器
///
/// 記錄 HTTP 請求與響應詳情,方便除錯
class LoggingInterceptor extends Interceptor {
  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 75,
      colors: true,
      printEmojis: false,
    ),
  );

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.d(
      'REQUEST\n'
      'Method: ${options.method}\n'
      'URL: ${options.uri}\n'
      'Headers: ${options.headers}\n'
      'Data: ${options.data}',
    );

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.i(
      'RESPONSE\n'
      'Status Code: ${response.statusCode}\n'
      'URL: ${response.requestOptions.uri}\n'
      'Data: ${response.data}',
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e(
      'ERROR\n'
      'Type: ${err.type}\n'
      'URL: ${err.requestOptions.uri}\n'
      'Status Code: ${err.response?.statusCode}\n'
      'Message: ${err.message}\n'
      'Response: ${err.response?.data}',
    );

    handler.next(err);
  }
}
