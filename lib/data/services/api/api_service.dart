/// REST API 通訊服務
///
/// 提供與後端 API 的 HTTP 通訊功能,整合 Dio 客戶端、認證攔截器與日誌攔截器
library;

import 'package:dio/dio.dart';
import 'package:home_flow/config/constants/api_endpoints.dart' as api_endpoints;
import 'package:home_flow/data/services/api/interceptors/auth_interceptor.dart';
import 'package:home_flow/data/services/api/interceptors/logging_interceptor.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/utils/result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_service.g.dart';

/// API Service Provider
///
/// 提供 Dio HTTP 客戶端實例,包含認證和日誌攔截器
@riverpod
ApiService apiService(Ref ref) {
  return ApiService(
    baseUrl: api_endpoints.fullBaseUrl,
    interceptors: [AuthInterceptor(ref), LoggingInterceptor()],
  );
}

/// REST API 通訊服務
///
/// 封裝 Dio HTTP 客戶端,提供統一的 API 呼叫介面和錯誤處理
class ApiService {
  final Dio _dio;

  ApiService({
    required String baseUrl,
    List<Interceptor> interceptors = const [],
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: const Duration(seconds: 10),
           receiveTimeout: const Duration(seconds: 10),
           sendTimeout: const Duration(seconds: 10),
           headers: {
             'Content-Type': 'application/json',
             'Accept': 'application/json',
           },
         ),
       ) {
    _dio.interceptors.addAll(interceptors);
  }

  /// GET 請求
  ///
  /// 參數:
  /// - [path] API 路徑
  /// - [queryParameters] 查詢參數
  /// - [options] 請求選項
  ///
  /// 返回:
  /// - [Result.ok] 包含 [Response] 當請求成功時
  /// - [Result.error] 包含 [DomainException] 當請求失敗時
  Future<Result<Response<T>>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return Result.ok(response);
    } on DioException catch (e) {
      return Result.error(mapDioException(e));
    }
  }

  /// POST 請求
  ///
  /// 參數:
  /// - [path] API 路徑
  /// - [data] 請求資料
  /// - [options] 請求選項
  ///
  /// 返回:
  /// - [Result.ok] 包含 [Response] 當請求成功時
  /// - [Result.error] 包含 [DomainException] 當請求失敗時
  Future<Result<Response<T>>> post<T>(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    try {
      final response = await _dio.post<T>(path, data: data, options: options);
      return Result.ok(response);
    } on DioException catch (e) {
      return Result.error(mapDioException(e));
    }
  }

  /// PUT 請求
  ///
  /// 參數:
  /// - [path] API 路徑
  /// - [data] 請求資料
  /// - [options] 請求選項
  ///
  /// 返回:
  /// - [Result.ok] 包含 [Response] 當請求成功時
  /// - [Result.error] 包含 [DomainException] 當請求失敗時
  Future<Result<Response<T>>> put<T>(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    try {
      final response = await _dio.put<T>(path, data: data, options: options);
      return Result.ok(response);
    } on DioException catch (e) {
      return Result.error(mapDioException(e));
    }
  }

  /// DELETE 請求
  ///
  /// 參數:
  /// - [path] API 路徑
  /// - [queryParameters] 查詢參數
  /// - [options] 請求選項
  ///
  /// 返回:
  /// - [Result.ok] 包含 [Response] 當請求成功時
  /// - [Result.error] 包含 [DomainException] 當請求失敗時
  Future<Result<Response<T>>> delete<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return Result.ok(response);
    } on DioException catch (e) {
      return Result.error(mapDioException(e));
    }
  }

  /// 將 DioException 轉換為 DomainException
  ///
  /// 參數:
  /// - [e] Dio 異常
  ///
  /// 返回對應的 [DomainException] 子類別
  static DomainException mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ConnectivityException('請求逾時,請檢查網路連線');

      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?.toString() ?? '';

        return _mapBadResponseStatus(statusCode, message);

      case DioExceptionType.cancel:
        return const ConnectivityException('請求已取消');

      case DioExceptionType.connectionError:
        return const ConnectivityException('網路連線失敗,請檢查網路設定');

      case DioExceptionType.badCertificate:
        return const ConnectivityException('SSL 憑證驗證失敗');

      case DioExceptionType.unknown:
        return ConnectivityException('網路錯誤: ${e.message}');
    }
  }

  /// 根據 HTTP 狀態碼回傳對應的 DomainException。
  ///
  /// 依據常見狀態碼 (404、409、422 以及 5xx) 給予明確錯誤描述，無法判斷時回傳通用錯誤。
  ///
  /// 參數:
  /// - [statusCode] 回應中的 HTTP 狀態碼。
  /// - [message] 回應中的錯誤資訊字串，供部分錯誤描述使用。
  ///
  /// 返回對應的 [DomainException]。
  ///
  /// 範例:
  /// ```dart
  /// ApiService._mapBadResponseStatus(404, 'not found');
  /// ```
  static DomainException _mapBadResponseStatus(
    int? statusCode,
    String message,
  ) {
    switch (statusCode) {
      case 404:
        return const NotFoundException('資源不存在');
      case 409:
        return const ConflictException('資料衝突');
      case 422:
        return ValidationException('資料驗證失敗: $message');
      default:
        if (statusCode != null && statusCode >= 500) {
          return ConnectivityException('伺服器錯誤: $statusCode');
        }
        return ConnectivityException('API 錯誤: $statusCode');
    }
  }
}
