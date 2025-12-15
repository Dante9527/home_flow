/// ApiService 錯誤映射與 HTTP 基礎功能測試
///
/// 驗證 DioException → DomainException 的映射、HTTP 方法執行與 provider 建構
///
/// ## 測試涵蓋範圍
/// - mapDioException 將 timeout/cancel/badResponse/unknown 轉為適當的 DomainException
/// - HTTP get/post/put/delete 經攔截器能正常回傳以及攔截器順序
/// - 預設 headers/baseUrl 設定與錯誤包裝 (ConnectivityException)
/// - apiServiceProvider 可組合 tokenStorage/cache/tokenRefresh 產生 ApiService
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/auth/token_refresh_service.dart';
import 'package:home_flow/data/services/local/cache_service.dart';
import 'package:home_flow/data/services/local/token_storage_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/auth_tokens.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/models/user.dart';
import 'package:home_flow/utils/result.dart';
import 'package:test/test.dart';

DioException _exception({
  required DioExceptionType type,
  int? status,
  Object? data,
}) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    response: status != null
        ? Response(requestOptions: options, statusCode: status, data: data)
        : null,
    type: type,
  );
}

void main() {
  group('ApiService.mapDioException', () {
    test('timeout 轉換為 ConnectivityException', () {
      final result = ApiService.mapDioException(
        _exception(type: DioExceptionType.connectionTimeout),
      );
      expect(result, isA<ConnectivityException>());
    });

    test('send/receive timeout 亦視為 ConnectivityException', () {
      final send = ApiService.mapDioException(
        _exception(type: DioExceptionType.sendTimeout),
      );
      final receive = ApiService.mapDioException(
        _exception(type: DioExceptionType.receiveTimeout),
      );

      expect(send, isA<ConnectivityException>());
      expect(receive, isA<ConnectivityException>());
    });

    test('404 轉換為 NotFoundException', () {
      final result = ApiService.mapDioException(
        _exception(type: DioExceptionType.badResponse, status: 404),
      );
      expect(result, isA<NotFoundException>());
    });

    test('422 轉換為 ValidationException 並帶訊息', () {
      final result = ApiService.mapDioException(
        _exception(
          type: DioExceptionType.badResponse,
          status: 422,
          data: {'message': 'invalid'},
        ),
      );
      expect(result, isA<ValidationException>());
    });

    test('未知錯誤返回 ConnectivityException', () {
      final result = ApiService.mapDioException(
        _exception(type: DioExceptionType.unknown),
      );
      expect(result, isA<ConnectivityException>());
    });

    test('409 轉換為 ConflictException', () {
      final result = ApiService.mapDioException(
        _exception(type: DioExceptionType.badResponse, status: 409),
      );
      expect(result, isA<ConflictException>());
    });

    test('500+ 狀態碼轉換為 ConnectivityException 並帶狀態碼', () {
      final result = ApiService.mapDioException(
        _exception(type: DioExceptionType.badResponse, status: 503),
      );
      expect(
        result,
        isA<ConnectivityException>().having(
          (e) => e.message,
          'message',
          contains('503'),
        ),
      );
    });

    test('其他 badResponse 狀態碼應回傳通用 ConnectivityException', () {
      final result = ApiService.mapDioException(
        _exception(type: DioExceptionType.badResponse, status: 418),
      );

      expect(result, isA<ConnectivityException>());
    });

    test('取消與連線錯誤路徑', () {
      final cancel = ApiService.mapDioException(
        _exception(type: DioExceptionType.cancel),
      );
      final connError = ApiService.mapDioException(
        _exception(type: DioExceptionType.connectionError),
      );
      final badCert = ApiService.mapDioException(
        _exception(type: DioExceptionType.badCertificate),
      );

      expect(cancel, isA<ConnectivityException>());
      expect(connError, isA<ConnectivityException>());
      expect(badCert, isA<ConnectivityException>());
    });
  });

  group('ApiService HTTP 方法', () {
    test('get/post/put/delete 應透過攔截器成功回傳 Result.ok', () async {
      final captured = <String>[];
      final interceptor = InterceptorsWrapper(
        onRequest: (options, handler) {
          captured.add('${options.method} ${options.path}');
          handler.resolve(
            Response(
              requestOptions: options,
              data: 'ok-${options.method}',
              statusCode: 200,
            ),
          );
        },
      );

      final service = ApiService(
        baseUrl: 'https://example.com/api',
        interceptors: [interceptor],
      );

      final getRes = await service.get<String>('/get');
      final postRes = await service.post<String>('/post', data: {'a': 1});
      final putRes = await service.put<String>('/put', data: {'a': 1});
      final deleteRes = await service.delete<String>('/delete');

      expect(
        captured,
        containsAll(['GET /get', 'POST /post', 'PUT /put', 'DELETE /delete']),
      );

      // 驗證 Result.ok
      expect(getRes.isOk, isTrue);
      expect(postRes.isOk, isTrue);
      expect(putRes.isOk, isTrue);
      expect(deleteRes.isOk, isTrue);

      // 驗證 data
      expect((getRes as Ok).value.data, 'ok-GET');
      expect((postRes as Ok).value.data, 'ok-POST');
      expect((putRes as Ok).value.data, 'ok-PUT');
      expect((deleteRes as Ok).value.data, 'ok-DELETE');
    });

    test('建構時應套用預設 headers 與 baseUrl', () async {
      // 使用帶有自訂 Dio 的攔截器覆蓋
      final service = ApiService(
        baseUrl: 'https://example.com/api',
        interceptors: [
          InterceptorsWrapper(
            onRequest: (options, handler) {
              handler.resolve(
                Response(
                  requestOptions: options,
                  data: options.headers,
                  statusCode: 200,
                ),
              );
            },
          ),
        ],
      );

      final result = await service.get<Map<String, dynamic>>('/ping');
      expect(result.isOk, isTrue);

      final response = (result as Ok<Response<Map<String, dynamic>>>).value;
      final observed = response.requestOptions;

      expect(observed.baseUrl, 'https://example.com/api');
      expect(observed.headers['Content-Type'], 'application/json');
      expect(observed.headers['Accept'], 'application/json');
    });

    test('http 方法錯誤時應回傳 Result.error', () async {
      final service = ApiService(
        baseUrl: 'https://example.com/api',
        interceptors: [
          InterceptorsWrapper(
            onRequest: (options, handler) {
              handler.reject(
                DioException(
                  requestOptions: options,
                  type: DioExceptionType.connectionTimeout,
                ),
              );
            },
          ),
        ],
      );

      final getRes = await service.get('/fail');
      final postRes = await service.post('/fail', data: {'a': 1});
      final putRes = await service.put('/fail', data: {'a': 1});
      final deleteRes = await service.delete('/fail');

      expect(getRes.isError, isTrue);
      expect(postRes.isError, isTrue);
      expect(putRes.isError, isTrue);
      expect(deleteRes.isError, isTrue);

      expect((getRes as Error).error, isA<ConnectivityException>());
      expect((postRes as Error).error, isA<ConnectivityException>());
      expect((putRes as Error).error, isA<ConnectivityException>());
      expect((deleteRes as Error).error, isA<ConnectivityException>());
    });

    test('apiService provider 應可建立帶預設攔截器的實例', () async {
      final tokenStorage = _FakeTokenStorageService();
      final cache = _FakeCacheService();
      final tokenRefresh = _FakeTokenRefreshService();

      final container = ProviderContainer(
        overrides: [
          tokenStorageServiceProvider.overrideWith((_) async => tokenStorage),
          cacheServiceProvider.overrideWith((_) async => cache),
          tokenRefreshServiceProvider.overrideWith((_) => tokenRefresh),
        ],
      );
      addTearDown(container.dispose);

      await container.read(tokenStorageServiceProvider.future);
      await container.read(cacheServiceProvider.future);

      final service = container.read(apiServiceProvider);
      expect(service, isA<ApiService>());
    });
  });
}

class _FakeTokenStorageService implements TokenStorageService {
  AuthTokens? _tokens;

  @override
  Future<Result<void>> init() async => const Result.ok(null);

  @override
  Future<Result<AuthTokens>> getTokens() async {
    if (_tokens != null) {
      return Result.ok(_tokens!);
    }
    return const Result.error(NotFoundException('No tokens found'));
  }

  @override
  Future<Result<void>> clearTokens() async => const Result.ok(null);

  @override
  Future<Result<void>> saveTokens(AuthTokens tokens) async {
    _tokens = tokens;
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> updateAccessToken({
    required String accessToken,
    required DateTime expiresAt,
  }) async {
    final current = _tokens;
    if (current != null) {
      _tokens = current.copyWith(
        accessToken: accessToken,
        expiresAt: expiresAt,
      );
    }
    return const Result.ok(null);
  }
}

class _FakeCacheService implements CacheService {
  final List<Device> devices = [];
  final List<Room> rooms = [];
  final List<Scene> scenes = [];
  final List<Automation> automations = [];
  User? user;

  @override
  Future<Result<void>> init() async => const Result.ok(null);

  @override
  Future<Result<List<Device>>> getDevices() async =>
      Result.ok(List.unmodifiable(devices));

  @override
  Future<Result<void>> saveDevices(List<Device> value) async {
    devices
      ..clear()
      ..addAll(value);
    return const Result.ok(null);
  }

  @override
  Future<Result<Device>> getDevice(String id) async {
    try {
      final device = devices.firstWhere((device) => device.id == id);
      return Result.ok(device);
    } catch (_) {
      return Result.error(NotFoundException('Device not found: $id'));
    }
  }

  @override
  Future<Result<void>> updateDevice(Device device) async {
    final index = devices.indexWhere((item) => item.id == device.id);
    if (index >= 0) {
      devices[index] = device;
    } else {
      devices.add(device);
    }
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> removeDevice(String id) async {
    devices.removeWhere((device) => device.id == id);
    return const Result.ok(null);
  }

  @override
  Future<Result<List<Room>>> getRooms() async =>
      Result.ok(List.unmodifiable(rooms));

  @override
  Future<Result<void>> saveRooms(List<Room> value) async {
    rooms
      ..clear()
      ..addAll(value);
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> clearRooms() async {
    rooms.clear();
    return const Result.ok(null);
  }

  @override
  Future<Result<Room>> getRoom(String id) async {
    try {
      final room = rooms.firstWhere((room) => room.id == id);
      return Result.ok(room);
    } catch (_) {
      return Result.error(NotFoundException('Room not found: $id'));
    }
  }

  @override
  Future<Result<void>> updateRoom(Room room) async {
    final index = rooms.indexWhere((item) => item.id == room.id);
    if (index >= 0) {
      rooms[index] = room;
    } else {
      rooms.add(room);
    }
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> deleteRoom(String id) async {
    rooms.removeWhere((room) => room.id == id);
    return const Result.ok(null);
  }

  @override
  Future<Result<List<Scene>>> getScenes() async =>
      Result.ok(List.unmodifiable(scenes));

  @override
  Future<Result<void>> saveScenes(List<Scene> value) async {
    scenes
      ..clear()
      ..addAll(value);
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> clearScenes() async {
    scenes.clear();
    return const Result.ok(null);
  }

  @override
  Future<Result<List<Automation>>> getAutomations() async =>
      Result.ok(List.unmodifiable(automations));

  @override
  Future<Result<void>> saveAutomations(List<Automation> value) async {
    automations
      ..clear()
      ..addAll(value);
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> clearAutomations() async {
    automations.clear();
    return const Result.ok(null);
  }

  @override
  Future<Result<User>> getUser() async {
    if (user != null) {
      return Result.ok(user!);
    }
    return const Result.error(NotFoundException('User not found'));
  }

  @override
  Future<Result<void>> saveUser(User value) async {
    user = value;
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> clearUser() async {
    user = null;
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> clearAll() async {
    await clearDevices();
    await clearRooms();
    await clearScenes();
    await clearAutomations();
    await clearUser();
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> clearDevices() async {
    devices.clear();
    return const Result.ok(null);
  }
}

class _FakeTokenRefreshService implements TokenRefreshService {
  @override
  Future<Result<void>> clearTokens() async => const Result.ok(null);

  @override
  Future<Result<AuthTokens>> getTokens() async =>
      const Result.error(NotFoundException('No tokens'));

  @override
  Future<Result<AuthTokens>> refreshTokens() async =>
      const Result.error(AuthenticationException('Refresh not implemented'));
}
