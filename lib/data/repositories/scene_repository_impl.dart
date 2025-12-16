/// 場景 Repository 實作
///
/// 提供場景資料存取功能,整合 API、快取服務與設備驗證功能
library;

import 'package:home_flow/config/constants/api_endpoints.dart' as api_endpoints;
import 'package:home_flow/data/models/dto/scene_dto.dart';
import 'package:home_flow/data/models/mappers/scene_mapper.dart';
import 'package:home_flow/data/repositories/device_repository_impl.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/cache_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/domain/repositories/scene_repository.dart';
import 'package:home_flow/utils/result.dart';
import 'package:logger/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'scene_repository_impl.g.dart';

/// Scene Repository Provider
///
/// 提供 SceneRepository 實作實例
///
/// 此 Provider 為異步,因為依賴 CacheService 和 DeviceRepository 的異步初始化
///
/// 使用 `.future` 確保所有依賴完成初始化後才建立 Repository
@riverpod
Future<SceneRepository> sceneRepository(Ref ref) async {
  // 所有 ref.watch 調用在 await 之前（同步執行），避免 async gap 中存取 ref
  final cacheServiceFuture = ref.watch(cacheServiceProvider.future);
  final deviceRepositoryFuture = ref.watch(deviceRepositoryProvider.future);
  final apiService = ref.watch(apiServiceProvider);

  // 使用 Future.wait 並行等待，只有一個 await 點
  final results = await Future.wait([
    cacheServiceFuture,
    deviceRepositoryFuture,
  ]);

  return SceneRepositoryImpl(
    apiService,
    results[0] as CacheService,
    results[1] as DeviceRepository,
  );
}

/// 場景資料儲存庫實作
///
/// 整合 3 個服務提供完整的場景資料存取功能:
/// - ApiService: REST API 讀取/執行場景
/// - CacheService: 本地快取 (TTL: 10 分鐘)
/// - DeviceRepository: 設備驗證
///
/// 快取策略:
/// 1. 快取優先:優先返回有效快取,並在背景更新 API
/// 2. 快取未命中:呼叫 API 並更新快取
/// 3. API 失敗 Fallback:返回過期快取 (若存在)
///
/// 場景執行策略:
/// 1. 直接呼叫 API 執行場景 (伺服器端處理動作序列)
/// 2. 使用 Result 型別包裝成功/失敗結果
/// 3. 處理場景不存在、設備離線等錯誤情況
class SceneRepositoryImpl implements SceneRepository {
  final ApiService _api;
  final CacheService _cache;
  final DeviceRepository _deviceRepo;

  final Logger _logger = Logger();

  SceneRepositoryImpl(this._api, this._cache, this._deviceRepo);

  @override
  Future<Result<List<Scene>>> getScenes() async {
    // 1. 快取優先策略
    final cachedResult = await _cache.getScenes();
    if (cachedResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('從快取讀取場景列表 (${value.length} 個場景)');

      // 背景更新 API (不阻塞返回)
      _refreshScenesInBackground();

      return Result.ok(value);
    }

    // 2. 快取未命中,呼叫 API
    _logger.d('快取未命中,從 API 讀取場景列表');
    final responseResult = await _api.get(api_endpoints.scenes);

    return responseResult.foldAsync(
      onOk: (response) async {
        try {
          final scenes = _mapScenes(response.data);

          // 3. 更新快取
          await _cache.saveScenes(scenes);
          _logger.d('已更新場景快取 (${scenes.length} 個場景)');

          return Result.ok(scenes);
        } on DomainException catch (e) {
          return _fallbackToCacheResult(e);
        }
      },
      onError: (error) async => _fallbackToCacheResult(error),
    );
  }

  @override
  Future<Result<Scene>> getScene(String id) async {
    // 1. 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('場景 ID 不可為空'));
    }

    // 2. 先查快取
    final cachedResult = await _cache.getScenes();
    if (cachedResult case Ok(:final value)) {
      final scene = value.where((s) => s.id == id).firstOrNull;
      if (scene != null) {
        _logger.d('從快取讀取場景: $id');
        return Result.ok(scene);
      }
    }

    // 3. 查 API (從完整列表中篩選)
    final result = await getScenes();
    if (result case Error(:final error)) {
      return Result.error(error);
    }

    final scenes = (result as Ok<List<Scene>>).value;
    final found = scenes.where((s) => s.id == id).firstOrNull;
    if (found != null) {
      return Result.ok(found);
    }
    return Result.error(NotFoundException('場景不存在: $id'));
  }

  @override
  Future<Result<Scene>> createScene(Scene scene) async {
    final dto = SceneMapper.fromDomain(scene);
    final jsonBody = dto.toJson();

    _logger.d('建立場景: ${scene.name} (ID: ${scene.id})');

    final responseResult = await _api.post(
      api_endpoints.scenes,
      data: jsonBody,
    );

    return responseResult.foldAsync(
      onOk: (response) async {
        try {
          final createdScene = _mapScenes([response.data]).first;

          // 更新快取
          final currentScenesResult = await _cache.getScenes();
          final currentScenes = currentScenesResult.fold(
            onOk: (scenes) => scenes,
            onError: (_) => <Scene>[],
          );
          await _cache.saveScenes([...currentScenes, createdScene]);

          _logger.d('場景建立成功: ${scene.name}');
          return Result.ok(createdScene);
        } on DomainException catch (e) {
          _logger.e('場景建立失敗: ${scene.name} - $e');
          return Result.error(e);
        }
      },
      onError: (error) async {
        _logger.e('場景建立失敗: ${scene.name} - $error');
        return Result.error(error);
      },
    );
  }

  @override
  Future<Result<Scene>> updateScene(Scene scene) async {
    final dto = SceneMapper.fromDomain(scene);
    final jsonBody = dto.toJson();

    _logger.d('更新場景: ${scene.name} (ID: ${scene.id})');

    final responseResult = await _api.put(
      api_endpoints.updateScenePath(scene.id),
      data: jsonBody,
    );

    return responseResult.foldAsync(
      onOk: (response) async {
        try {
          final updatedScene = _mapScenes([response.data]).first;

          // 更新快取
          final currentScenesResult = await _cache.getScenes();
          final currentScenes = currentScenesResult.fold(
            onOk: (scenes) => scenes,
            onError: (_) => <Scene>[],
          );
          final updatedList = currentScenes
              .map((s) => s.id == scene.id ? updatedScene : s)
              .toList();
          await _cache.saveScenes(updatedList);

          _logger.d('場景更新成功: ${scene.name}');
          return Result.ok(updatedScene);
        } on DomainException catch (e) {
          _logger.e('場景更新失敗: ${scene.name} - $e');
          return Result.error(e);
        }
      },
      onError: (error) async {
        _logger.e('場景更新失敗: ${scene.name} - $error');
        return Result.error(error);
      },
    );
  }

  @override
  Future<Result<void>> deleteScene(String id) async {
    if (id.isEmpty) {
      return const Result.error(ValidationException('場景 ID 不可為空'));
    }

    _logger.d('刪除場景: $id');
    final deleteResult = await _api.delete(api_endpoints.deleteScenePath(id));

    return deleteResult.foldAsync(
      onOk: (_) async {
        // 更新快取
        final scenesResult = await _cache.getScenes();
        final scenes = scenesResult.fold(
          onOk: (s) => s,
          onError: (_) => <Scene>[],
        );
        final updatedList = scenes.where((s) => s.id != id).toList();
        await _cache.saveScenes(updatedList);

        _logger.d('場景刪除成功: $id');
        return const Result.ok(null);
      },
      onError: (error) async {
        _logger.e('場景刪除失敗: $id - $error');
        return Result.error(error);
      },
    );
  }

  @override
  Future<Result<void>> executeScene(String sceneId) async {
    // 驗證場景 ID 不為空
    if (sceneId.isEmpty) {
      _logger.w('場景 ID 為空');
      return const Result.error(ValidationException('場景 ID 不可為空'));
    }

    // 呼叫 API 執行場景
    _logger.d('執行場景: $sceneId');
    final executeResult = await _api.post(
      api_endpoints.executeScenePath(sceneId),
    );

    return executeResult.fold(
      onOk: (_) {
        _logger.d('場景執行成功: $sceneId');
        return const Result.ok(null);
      },
      onError: (error) {
        _logger.e('場景執行失敗: $sceneId - $error');
        return _mapExecuteError(error);
      },
    );
  }

  @override
  Future<Result<Scene>> validateScene(String sceneId) async {
    try {
      // 1. 驗證場景 ID 不為空
      if (sceneId.isEmpty) {
        _logger.w('場景 ID 為空');
        return const Result.error(ValidationException('場景 ID 不可為空'));
      }

      // 2. 從快取或 API 獲取場景列表
      final scenesResult = await getScenes();
      if (scenesResult.isError) {
        return Result.error((scenesResult as Error).error);
      }

      final scenes = (scenesResult as Ok<List<Scene>>).value;
      final scene = scenes.cast<Scene?>().firstWhere(
        (s) => s?.id == sceneId,
        orElse: () => null,
      );

      if (scene == null) {
        _logger.w('場景不存在: $sceneId');
        return Result.error(NotFoundException('場景不存在: $sceneId'));
      }

      // 3. 驗證場景中的所有設備是否存在
      _logger.d('驗證場景設備: $sceneId (${scene.actions.length} 個動作)');

      final devicesResult = await _deviceRepo.getDevices();
      if (devicesResult.isError) {
        return Result.error((devicesResult as Error).error);
      }

      final devices = (devicesResult as Ok).value;
      final deviceIds = devices.map((d) => d.id).toSet();

      // 檢查每個動作引用的設備是否存在
      final missingDevices = <String>[];
      for (final action in scene.actions) {
        if (!deviceIds.contains(action.deviceId)) {
          missingDevices.add(action.deviceId);
        }
      }

      if (missingDevices.isNotEmpty) {
        _logger.w('場景 $sceneId 引用的設備不存在: ${missingDevices.join(', ')}');
        return Result.error(
          NotFoundException('場景引用的設備不存在: ${missingDevices.join(', ')}'),
        );
      }

      // 4. 驗證通過
      _logger.d('場景驗證通過: $sceneId');
      return Result.ok(scene);
    } on NotFoundException catch (e) {
      // 場景或設備不存在
      _logger.w('驗證失敗 (資源不存在): $sceneId - $e');
      return Result.error(e);
    } on ConnectivityException catch (e) {
      // 網路錯誤
      _logger.e('驗證失敗 (連線錯誤): $sceneId - $e');
      return Result.error(e);
    } on DomainException catch (e) {
      // 其他 Domain 層錯誤
      _logger.e('驗證失敗: $sceneId - $e');
      return Result.error(e);
    } catch (e) {
      // 未預期的錯誤
      _logger.e('驗證失敗 (未預期錯誤): $sceneId - $e');
      return const Result.error(ConnectivityException('場景驗證失敗,請稍後再試'));
    }
  }

  /// 背景更新場景列表 (不阻塞 UI)
  void _refreshScenesInBackground() {
    _api.get(api_endpoints.scenes).then((result) async {
      if (result case Ok(:final value)) {
        try {
          final scenes = _mapScenes(value.data);
          await _cache.saveScenes(scenes);
          _logger.d('背景更新快取完成 (${scenes.length} 個場景)');
        } catch (e) {
          _logger.w('背景更新失敗: $e');
        }
      } else if (result case Error(:final error)) {
        _logger.w('背景更新失敗: $error');
      }
    });
  }

  /// 將 API 回應資料轉換為場景列表並處理潛在型別問題。
  List<Scene> _mapScenes(dynamic data) {
    if (data is! List) {
      throw const ValidationException('場景列表格式不正確');
    }

    final dtos = data.map((json) {
      if (json is Map) {
        final sceneMap = Map<String, dynamic>.from(json);
        final actions = sceneMap['actions'];

        if (actions is! List) {
          throw const ValidationException('場景資料格式不正確');
        }

        sceneMap['actions'] = actions.map((action) {
          if (action is! Map) {
            throw const ValidationException('場景資料格式不正確');
          }

          final actionMap = Map<String, dynamic>.from(action);
          final payload = actionMap['payload'];

          if (payload is Map) {
            actionMap['payload'] = Map<String, dynamic>.from(payload);
          } else if (payload == null) {
            actionMap['payload'] = <String, dynamic>{};
          }

          return actionMap;
        }).toList();

        return SceneDto.fromJson(sceneMap);
      }
      throw const ValidationException('場景資料格式不正確');
    }).toList();

    return SceneMapper.toDomainList(dtos);
  }

  /// 在 API 失敗時回退到過期快取,若無快取則返回錯誤。
  Future<Result<List<Scene>>> _fallbackToCacheResult(Exception error) async {
    _logger.w('API 讀取失敗,嘗試使用過期快取: $error');
    final staleCacheResult = await _cache.getScenes();

    if (staleCacheResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('使用過期快取 (${value.length} 個場景)');
      return Result.ok(value);
    }

    if (error is ConnectivityException) {
      return Result.error(error);
    }

    return const Result.error(ConnectivityException('無法讀取場景列表,請檢查網路連線'));
  }

  /// 將 Exception 映射為對應的 Result 錯誤。
  Result<void> _mapExecuteError(Exception error) {
    switch (error) {
      case NotFoundException():
        return Result.error(error);
      case ConnectivityException():
        return Result.error(error);
      case ValidationException():
        return Result.error(error);
      default:
        return const Result.error(ConnectivityException('場景執行失敗,請稍後再試'));
    }
  }
}
