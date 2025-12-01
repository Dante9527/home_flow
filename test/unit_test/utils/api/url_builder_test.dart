/// API URL 構建工具測試
///
/// 驗證 url_builder.dart 的完整 URL 與查詢參數組裝邏輯。
///
/// ## 測試涵蓋範圍
/// - baseUrl/apiVersion 與端點的組合
/// - 查詢參數轉字串與拼接
/// - 端點格式驗證（空字串、未以 / 開頭）
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/config/constants/api_endpoints.dart';
import 'package:home_flow/utils/api/url_builder.dart';

void main() {
  group('buildApiUrl', () {
    test('正確組合 baseUrl 與端點', () {
      expect(buildApiUrl('/devices'), equals('$fullBaseUrl/devices'));
      expect(buildApiUrl('/rooms/room-1'), equals('$fullBaseUrl/rooms/room-1'));
    });

    test('端點為空字串時拋出 ArgumentError', () {
      expect(() => buildApiUrl(''), throwsArgumentError);
    });

    test('端點未以 / 開頭時拋出 ArgumentError', () {
      expect(
        () => buildApiUrl('devices'),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('Endpoint must start with "/"'),
          ),
        ),
      );
    });
  });

  group('buildApiUrlWithQuery', () {
    test('正確組合 baseUrl、端點與查詢字串', () {
      final url = buildApiUrlWithQuery('/devices', {
        'status': 'online',
        'limit': 10,
      });

      expect(url, equals('$fullBaseUrl/devices?status=online&limit=10'));
    });

    test('查詢參數值會轉成字串', () {
      final url = buildApiUrlWithQuery('/devices', {
        'page': 1,
        'active': true,
        'ratio': 0.5,
      });

      expect(url, equals('$fullBaseUrl/devices?page=1&active=true&ratio=0.5'));
    });

    test('端點為空字串時拋出 ArgumentError', () {
      expect(() => buildApiUrlWithQuery('', {'k': 'v'}), throwsArgumentError);
    });

    test('端點未以 / 開頭時拋出 ArgumentError', () {
      expect(() => buildApiUrlWithQuery('devices', {}), throwsArgumentError);
    });
  });
}
