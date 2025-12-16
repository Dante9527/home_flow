/// 自動化 Repository 實作
///
/// 提供自動化規則的資料存取功能,整合 API 與本地快取服務
library;

import 'package:home_flow/config/constants/api_endpoints.dart' as api_endpoints;
import 'package:home_flow/data/models/dto/automation_dto.dart';
import 'package:home_flow/data/models/mappers/automation_mapper.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/cache_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/repositories/automation_repository.dart';
import 'package:home_flow/utils/result.dart';
import 'package:logger/logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'automation_repository_impl.g.dart';

/// Automation Repository Provider
///
/// 提供 AutomationRepository 實作實例
///
/// 此 Provider 為異步,因為依賴 CacheService 的異步初始化
///
/// 使用 `ref.watch(cacheServiceProvider.future)` 確保 CacheService 完成初始化後才建立 Repository
@riverpod
Future<AutomationRepository> automationRepository(Ref ref) async {
  // 所有 ref.watch 調用在 await 之前（同步執行），避免 async gap 中存取 ref
  final cacheServiceFuture = ref.watch(cacheServiceProvider.future);
  final apiService = ref.watch(apiServiceProvider);

  // 等待異步依賴完成
  final cacheService = await cacheServiceFuture;

  return AutomationRepositoryImpl(apiService, cacheService);
}

/// 自動化資料儲存庫實作
///
/// 整合 2 個服務提供完整的自動化資料存取功能:
/// - ApiService: REST API 讀取/排程/取消自動化規則
/// - CacheService: 本地快取 (TTL: 15 分鐘)
///
/// 快取策略:
/// 1. 快取優先:優先返回有效快取,並在背景更新 API
/// 2. 快取未命中:呼叫 API 並更新快取
/// 3. API 失敗 Fallback:返回過期快取 (若存在)
///
/// 排程策略:
/// 1. 驗證自動化規則有效性 (觸發器、動作、時區)
/// 2. POST (新增) 或 PUT (更新) 到 API
/// 3. 更新本地快取
/// 4. 後台排程由伺服器處理
class AutomationRepositoryImpl implements AutomationRepository {
  final ApiService _api;
  final CacheService _cache;

  final Logger _logger = Logger();

  AutomationRepositoryImpl(this._api, this._cache);

  @override
  Future<Result<List<Automation>>> getAutomations() async {
    // 1. 快取優先策略
    final cachedResult = await _cache.getAutomations();
    if (cachedResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('從快取讀取自動化列表 (${value.length} 個規則)');

      // 背景更新 API (不阻塞返回)
      _refreshAutomationsInBackground();

      return Result.ok(value);
    }

    // 2. 快取未命中,呼叫 API
    _logger.d('快取未命中,從 API 讀取自動化列表');
    final responseResult = await _api.get(api_endpoints.automations);

    return responseResult.foldAsync(
      onOk: (response) async {
        try {
          final automations = _mapAutomations(response.data);

          // 3. 更新快取
          await _cache.saveAutomations(automations);
          _logger.d('已更新自動化快取 (${automations.length} 個規則)');

          return Result.ok(automations);
        } on DomainException catch (e) {
          return _fallbackToCacheResult(e);
        }
      },
      onError: (error) async => _fallbackToCacheResult(error),
    );
  }

  @override
  Future<Result<Automation>> getAutomation(String id) async {
    // 1. 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('自動化 ID 不可為空'));
    }

    // 2. 先查快取
    final cachedResult = await _cache.getAutomations();
    if (cachedResult case Ok(:final value)) {
      final automation = value.where((a) => a.id == id).firstOrNull;
      if (automation != null) {
        return Result.ok(automation);
      }
    }

    // 3. 快取未命中,從 API 查詢完整列表
    final result = await getAutomations();
    if (result case Ok(:final value)) {
      final found = value.where((a) => a.id == id).firstOrNull;
      if (found != null) {
        return Result.ok(found);
      }
      return Result.error(NotFoundException('自動化規則不存在: $id'));
    } else if (result case Error(:final error)) {
      return Result.error(error);
    }

    return Result.error(NotFoundException('自動化規則不存在: $id'));
  }

  @override
  Future<Result<Automation>> createAutomation(Automation automation) async {
    // 1. 轉換為 DTO (Domain 模型已有 @Assert 驗證,不需重複驗證)
    final dto = AutomationMapper.fromDomain(automation);
    final jsonBody = dto.toJson();

    _logger.d('建立自動化: ${automation.name} (ID: ${automation.id})');

    // 2. POST 到 API
    final responseResult = await _api.post(
      api_endpoints.automations,
      data: jsonBody,
    );

    return responseResult.foldAsync(
      onOk: (response) async {
        try {
          // 3. 解析返回的自動化規則
          final createdAutomation = _mapAutomation(response.data);

          // 4. 更新快取 (新增此規則)
          final currentAutomationsResult = await _cache.getAutomations();
          final currentAutomations = currentAutomationsResult.fold(
            onOk: (list) => list,
            onError: (_) => <Automation>[],
          );
          await _cache.saveAutomations([
            ...currentAutomations,
            createdAutomation,
          ]);

          _logger.d('自動化建立成功: ${automation.name}');
          return Result.ok(createdAutomation);
        } on DomainException catch (e) {
          _logger.e('自動化建立失敗: ${automation.name} - $e');
          return Result.error(e);
        }
      },
      onError: (error) async {
        _logger.e('自動化建立失敗: ${automation.name} - $error');
        return Result.error(error);
      },
    );
  }

  @override
  Future<Result<Automation>> updateAutomation(Automation automation) async {
    // 1. 轉換為 DTO (Domain 模型已有 @Assert 驗證,不需重複驗證)
    final dto = AutomationMapper.fromDomain(automation);
    final jsonBody = dto.toJson();

    _logger.d('更新自動化: ${automation.name} (ID: ${automation.id})');

    // 2. PUT 到 API
    final responseResult = await _api.put(
      api_endpoints.updateAutomationPath(automation.id),
      data: jsonBody,
    );

    return responseResult.foldAsync(
      onOk: (response) async {
        try {
          // 3. 解析返回的自動化規則
          final updatedAutomation = _mapAutomation(response.data);

          // 4. 更新快取 (替換此規則)
          final currentAutomationsResult = await _cache.getAutomations();
          final currentAutomations = currentAutomationsResult.fold(
            onOk: (list) => list,
            onError: (_) => <Automation>[],
          );
          final updatedList = currentAutomations
              .map((a) => a.id == automation.id ? updatedAutomation : a)
              .toList();
          await _cache.saveAutomations(updatedList);

          _logger.d('自動化更新成功: ${automation.name}');
          return Result.ok(updatedAutomation);
        } on DomainException catch (e) {
          _logger.e('自動化更新失敗: ${automation.name} - $e');
          return Result.error(e);
        }
      },
      onError: (error) async {
        _logger.e('自動化更新失敗: ${automation.name} - $error');
        return Result.error(error);
      },
    );
  }

  @override
  Future<Result<void>> deleteAutomation(String id) async {
    // 1. 驗證 ID
    if (id.trim().isEmpty) {
      return const Result.error(ValidationException('自動化 ID 不可為空'));
    }

    // 2. 檢查自動化是否存在
    final automationsResult = await _cache.getAutomations();
    final automations = automationsResult.fold(
      onOk: (list) => list,
      onError: (_) => <Automation>[],
    );
    final exists = automations.any((a) => a.id == id);
    if (!exists) {
      _logger.w('嘗試刪除不存在的自動化: $id');
      return const Result.error(NotFoundException('找不到指定的自動化'));
    }

    _logger.d('刪除自動化: $id');

    // 3. 呼叫 API 刪除
    final deleteResult = await _api.delete(
      api_endpoints.deleteAutomationPath(id),
    );

    return deleteResult.foldAsync(
      onOk: (_) async {
        // 4. 更新快取 (移除此規則)
        final updatedList = automations.where((a) => a.id != id).toList();
        await _cache.saveAutomations(updatedList);

        _logger.d('自動化刪除成功: $id');
        return const Result.ok(null);
      },
      onError: (error) async {
        _logger.e('自動化刪除失敗: $id - $error');
        return Result.error(error);
      },
    );
  }

  /// 背景更新自動化列表 (不阻塞 UI)
  void _refreshAutomationsInBackground() {
    _api.get(api_endpoints.automations).then((result) async {
      if (result case Ok(:final value)) {
        try {
          final automations = _mapAutomations(value.data);
          await _cache.saveAutomations(automations);
          _logger.d('背景更新快取完成 (${automations.length} 個規則)');
        } catch (e) {
          _logger.w('背景更新失敗: $e');
        }
      } else if (result case Error(:final error)) {
        _logger.w('背景更新失敗: $error');
      }
    });
  }

  List<Automation> _mapAutomations(dynamic data) {
    if (data is! List) {
      throw const ValidationException('自動化列表回應格式錯誤');
    }

    final dtos = data
        .map((json) => AutomationDto.fromJson(_asStringKeyedMap(json)))
        .toList();

    return AutomationMapper.toDomainList(dtos);
  }

  Automation _mapAutomation(dynamic data) {
    final dto = AutomationDto.fromJson(_asStringKeyedMap(data));
    return AutomationMapper.toDomain(dto);
  }

  /// 將動態 JSON 轉換為 `Map<String, dynamic>`，支援嵌套結構
  Map<String, dynamic> _asStringKeyedMap(dynamic json) {
    if (json is Map<String, dynamic>) {
      return _deepConvertMap(json);
    }

    if (json is Map) {
      final converted = <String, dynamic>{};
      for (final entry in json.entries) {
        converted[entry.key.toString()] = _deepConvertValue(entry.value);
      }
      return converted;
    }

    throw const ValidationException('自動化資料格式錯誤');
  }

  /// 遞迴轉換 Map 中所有嵌套的值
  Map<String, dynamic> _deepConvertMap(Map<String, dynamic> map) {
    final converted = <String, dynamic>{};
    for (final entry in map.entries) {
      converted[entry.key] = _deepConvertValue(entry.value);
    }
    return converted;
  }

  /// 遞迴轉換任意值
  dynamic _deepConvertValue(dynamic value) {
    return switch (value) {
      Map<String, dynamic>() => _deepConvertMap(value),
      Map() => _asStringKeyedMap(value),
      List() => _deepConvertList(value),
      _ => value,
    };
  }

  /// 遞迴轉換 List 中所有嵌套的 dynamic Map
  List<dynamic> _deepConvertList(List<dynamic> list) {
    return list.map(_deepConvertValue).toList();
  }

  /// 在 API 失敗時回退到過期快取,若無快取則返回錯誤。
  Future<Result<List<Automation>>> _fallbackToCacheResult(
    Exception error,
  ) async {
    _logger.w('API 讀取失敗,嘗試使用過期快取: $error');
    final staleCacheResult = await _cache.getAutomations();

    if (staleCacheResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('使用過期快取 (${value.length} 個規則)');
      return Result.ok(value);
    }

    if (error is ConnectivityException) {
      return Result.error(error);
    }

    return const Result.error(ConnectivityException('無法讀取自動化列表,請檢查網路連線'));
  }
}
