/// API URL 構建工具函數
///
/// 提供 URL 構建和查詢參數處理功能。
library;

import 'package:home_flow/config/constants/api_endpoints.dart';

// ============================================
// URL 構建
// ============================================

/// 構建完整的 API URL。
///
/// 將端點路徑與 [fullBaseUrl] 組合成完整的 URL。
///
/// 參數:
/// - [endpoint] API 端點路徑,必須以 '/' 開頭,不可為空
///
/// 返回完整的 URL。
///
/// 拋出:
/// - [ArgumentError] 如果 endpoint 為空字串或格式錯誤
///
/// 範例:
/// ```dart
/// final url = buildApiUrl('/devices');
/// // 'https://dev-api.homeflow.app/api/v1/devices'
///
/// final deviceUrl = buildApiUrl(deviceDetailPath('light-001'));
/// // 'https://dev-api.homeflow.app/api/v1/devices/light-001'
/// ```
String buildApiUrl(String endpoint) {
  if (endpoint.isEmpty) {
    throw ArgumentError('endpoint cannot be empty');
  }

  if (!endpoint.startsWith('/')) {
    throw ArgumentError('Endpoint must start with "/", got: $endpoint');
  }

  return '$fullBaseUrl$endpoint';
}

/// 構建帶查詢參數的完整 URL。
///
/// 將端點路徑與 [fullBaseUrl] 組合,並附加查詢參數。
///
/// 參數:
/// - [endpoint] API 端點路徑,必須以 '/' 開頭,不可為空
/// - [queryParams] 查詢參數 Map,鍵值對會被轉換為查詢字串
///
/// 返回帶查詢字串的完整 URL。
///
/// 拋出:
/// - [ArgumentError] 如果 endpoint 為空字串或格式錯誤
///
/// 範例:
/// ```dart
/// final url = buildApiUrlWithQuery(
///   '/devices',
///   {'status': 'online', 'limit': 10},
/// );
/// // 'https://dev-api.homeflow.app/api/v1/devices?status=online&limit=10'
/// ```
String buildApiUrlWithQuery(String endpoint, Map<String, dynamic> queryParams) {
  if (endpoint.isEmpty) {
    throw ArgumentError('endpoint cannot be empty');
  }

  if (!endpoint.startsWith('/')) {
    throw ArgumentError('Endpoint must start with "/", got: $endpoint');
  }

  final uri = Uri.parse('$fullBaseUrl$endpoint');
  final newUri = uri.replace(
    queryParameters: {
      for (var entry in queryParams.entries) entry.key: entry.value.toString(),
    },
  );

  return newUri.toString();
}
