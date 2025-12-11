/// TokenStorageService 基礎測試
///
/// 驗證 tokens 的儲存/讀取/update/清除與 provider 初始化
///
/// ## 測試涵蓋範圍
/// - saveTokens/getTokens round-trip
/// - updateAccessToken 保留 refreshToken 只更新 accessToken/expiresAt
/// - clearTokens 後應回傳 Error
/// - provider 可初始化 TokenStorageService
/// - 異常處理路徑 (使用 ThrowingSharedPreferencesWrapper)
///
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/services/local/token_storage_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/utils/result.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/throwing_shared_preferences_wrapper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TokenStorageService', () {
    late TokenStorageService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      service = TokenStorageService();
      await service.init();
    });

    test('save/getTokens roundtrip', () async {
      final tokens = AuthTokens(
        accessToken: 'a',
        refreshToken: 'r',
        expiresAt: DateTime.utc(2030, 1, 1),
      );

      await service.saveTokens(tokens);
      final result = await service.getTokens();

      expect(result.isOk, isTrue);
      final loaded = (result as Ok<AuthTokens>).value;
      expect(loaded.accessToken, 'a');
      expect(loaded.refreshToken, 'r');
      expect(loaded.tokenType, 'Bearer');
    });

    test('updateAccessToken 只更新 access 與 expiresAt', () async {
      final tokens = AuthTokens(
        accessToken: 'old',
        refreshToken: 'r',
        expiresAt: DateTime.utc(2020, 1, 1),
      );
      await service.saveTokens(tokens);

      final newExpiry = DateTime.utc(2040, 1, 1);
      await service.updateAccessToken(accessToken: 'new', expiresAt: newExpiry);

      final result = await service.getTokens();
      expect(result.isOk, isTrue);
      final loaded = (result as Ok<AuthTokens>).value;
      expect(loaded.accessToken, 'new');
      expect(loaded.expiresAt, newExpiry);
      expect(loaded.refreshToken, 'r');
    });

    test('clearTokens 後應回傳 Error(NotFoundException)', () async {
      final tokens = AuthTokens(
        accessToken: 'a',
        refreshToken: 'r',
        expiresAt: DateTime.utc(2030, 1, 1),
      );
      await service.saveTokens(tokens);

      await service.clearTokens();
      final result = await service.getTokens();

      expect(result.isError, isTrue);
      expect((result as Error).error, isA<NotFoundException>());
    });

    test('tokenStorageServiceProvider 應初始化服務', () async {
      final container = ProviderContainer();
      final providerService = await container.read(
        tokenStorageServiceProvider.future,
      );

      expect(providerService, isA<TokenStorageService>());
    });
  });

  group('TokenStorageService - 異常處理路徑', () {
    test('saveTokens - 寫入失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnWrite: true);
      final service = TokenStorageService(wrapper: wrapper);
      await service.init();

      final tokens = AuthTokens(
        accessToken: 'a',
        refreshToken: 'r',
        expiresAt: DateTime.utc(2030, 1, 1),
      );
      final result = await service.saveTokens(tokens);

      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('getTokens - 讀取失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRead: true);
      final service = TokenStorageService(wrapper: wrapper);
      await service.init();

      final result = await service.getTokens();

      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('updateAccessToken - 寫入失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnWrite: true);
      final service = TokenStorageService(wrapper: wrapper);
      await service.init();

      final result = await service.updateAccessToken(
        accessToken: 'new',
        expiresAt: DateTime.utc(2030, 1, 1),
      );

      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });

    test('clearTokens - 刪除失敗應返回 ConnectivityException', () async {
      final wrapper = ThrowingSharedPreferencesWrapper(throwOnRemove: true);
      final service = TokenStorageService(wrapper: wrapper);
      await service.init();

      final result = await service.clearTokens();

      expect(result, isA<Error>());
      expect((result as Error).error, isA<ConnectivityException>());
    });
  });
}
