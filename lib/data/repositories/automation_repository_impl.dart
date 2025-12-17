/// 自動化 Repository 實作
///
/// 提供自動化規則的資料存取功能,整合 REST API 與本地儲存服務
library;

import 'package:home_flow/config/constants/api_endpoints.dart' as api_endpoints;
import 'package:home_flow/data/models/dto/automation_dto.dart';
import 'package:home_flow/data/models/mappers/automation_mapper.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/local/hive_service.dart';
import 'package:home_flow/data/services/local/sqlite_service.dart';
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
/// 此 Provider 為異步,因為依賴 HiveService 和 SqliteService 的異步初始化
///
/// 使用 `ref.watch(xxxProvider.future)` 確保服務完成初始化後才建立 Repository
@riverpod
Future<AutomationRepository> automationRepository(Ref ref) async {
  // 所有 ref.watch 調用在 await 之前（同步執行），避免 async gap 中存取 ref
  final hiveServiceFuture = ref.watch(hiveServiceProvider.future);
  final sqliteServiceFuture = ref.watch(sqliteServiceProvider.future);
  final apiService = ref.watch(apiServiceProvider);

  // 等待異步依賴完成
  final hiveService = await hiveServiceFuture;
  final sqliteService = await sqliteServiceFuture;

  return AutomationRepositoryImpl(apiService, hiveService, sqliteService);
}

/// 自動化資料儲存庫實作
///
/// 整合 3 個服務提供完整的自動化資料存取功能:
/// - ApiService: REST API 讀取/排程/取消自動化規則
/// - HiveService: Hive 快取層
/// - SqliteService: SQLite 離線持久化
///
/// 儲存策略:
/// 1. Hive 快取優先:優先返回 Hive 快取,並在背景更新 API
/// 2. Hive 未命中:嘗試 SQLite 離線資料
/// 3. SQLite 未命中:呼叫 API 並同時寫入 Hive 和 SQLite
/// 4. API 失敗 Fallback:返回 SQLite 離線資料 (若存在)
///
/// 排程策略:
/// 1. 驗證自動化規則有效性 (觸發器、動作、時區)
/// 2. POST (新增) 或 PUT (更新) 到 API
/// 3. 更新本地儲存 (Hive + SQLite)
/// 4. 後台排程由伺服器處理
class AutomationRepositoryImpl implements AutomationRepository {
  final ApiService _api;
  final HiveService _hive;
  final SqliteService _sqlite;

  final Logger _logger = Logger();

  AutomationRepositoryImpl(this._api, this._hive, this._sqlite);

  @override
  Future<Result<List<Automation>>> getAutomations() async {
    // 1. Hive 快取優先
    final hiveResult = await _hive.getAutomations();
    if (hiveResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('從 Hive 快取讀取自動化列表 (${value.length} 個規則)');

      // 背景更新 API (不阻塞返回)
      _refreshAutomationsInBackground();

      return Result.ok(value);
    }

    // 2. Hive 未命中,嘗試 SQLite 離線資料
    final sqliteResult = await _sqlite.getAutomations();
    if (sqliteResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('從 SQLite 離線資料讀取自動化列表 (${value.length} 個規則)');

      // 同步到 Hive 快取
      await _hive.saveAutomations(value);

      // 背景嘗試 API 更新
      _refreshAutomationsInBackground();

      return Result.ok(value);
    }

    // 3. 本地無資料,呼叫 API
    _logger.d('本地無資料,從 API 讀取自動化列表');
    final responseResult = await _api.get(api_endpoints.automations);

    return responseResult.foldAsync(
      onOk: (response) async {
        try {
          final automations = _mapAutomations(response.data);

          // 4. 同時寫入 Hive 和 SQLite
          await Future.wait([
            _hive.saveAutomations(automations),
            _sqlite.saveAutomations(automations),
          ]);
          _logger.d('已更新 Hive + SQLite (${automations.length} 個規則)');

          return Result.ok(automations);
        } on DomainException catch (e) {
          return _fallbackToSqliteResult(e);
        }
      },
      onError: (error) async => _fallbackToSqliteResult(error),
    );
  }

  @override
  Future<Result<Automation>> getAutomation(String id) async {
    // 1. 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('自動化 ID 不可為空'));
    }

    // 2. 嘗試從 Hive 快取讀取
    final hiveResult = await _hive.getAutomations();
    if (hiveResult case Ok(:final value)) {
      final automation = value.where((a) => a.id == id).firstOrNull;
      if (automation != null) {
        _logger.d('從 Hive 快取讀取自動化: $id');
        return Result.ok(automation);
      }
    }

    // 3. 嘗試從 SQLite 讀取
    final sqliteResult = await _sqlite.getAutomations();
    if (sqliteResult case Ok(:final value)) {
      final automation = value.where((a) => a.id == id).firstOrNull;
      if (automation != null) {
        _logger.d('從 SQLite 讀取自動化: $id');
        // 同步到 Hive
        await _hive.saveAutomations(value);
        return Result.ok(automation);
      }
    }

    // 4. 本地未命中,從 API 查詢完整列表
    _logger.d('本地未命中,從 API 讀取自動化: $id');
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

          // 4. 清除 Hive 和 SQLite 快取 (因為列表已變更)
          await Future.wait([
            _hive.clearAutomations(),
            _sqlite.clearAutomations(),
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

          // 4. 更新 Hive 和 SQLite 快取
          final hiveResult = await _hive.getAutomations();
          final currentAutomations = hiveResult.fold(
            onOk: (list) => list,
            onError: (_) => <Automation>[],
          );
          final updatedList = currentAutomations
              .map((a) => a.id == automation.id ? updatedAutomation : a)
              .toList();

          await Future.wait([
            _hive.saveAutomations(updatedList),
            _sqlite.saveAutomations(updatedList),
          ]);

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
    final hiveResult = await _hive.getAutomations();
    final automations = hiveResult.fold(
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
        // 4. 從 Hive 和 SQLite 移除
        final updatedList = automations.where((a) => a.id != id).toList();

        await Future.wait([
          _hive.saveAutomations(updatedList),
          _sqlite.saveAutomations(updatedList),
        ]);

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

          // 同時更新 Hive 和 SQLite
          await Future.wait([
            _hive.saveAutomations(automations),
            _sqlite.saveAutomations(automations),
          ]);
          _logger.d('背景更新 Hive + SQLite 完成 (${automations.length} 個規則)');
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

  /// 在 API 失敗時回退到 SQLite 離線資料,若無資料則返回錯誤。
  Future<Result<List<Automation>>> _fallbackToSqliteResult(
    Exception error,
  ) async {
    _logger.w('API 讀取失敗,嘗試使用 SQLite 離線資料: $error');
    final sqliteResult = await _sqlite.getAutomations();

    if (sqliteResult case Ok(:final value) when value.isNotEmpty) {
      _logger.d('使用 SQLite 離線資料 (${value.length} 個規則)');
      return Result.ok(value);
    }

    if (error is ConnectivityException) {
      return Result.error(error);
    }

    return const Result.error(ConnectivityException('無法讀取自動化列表,請檢查網路連線'));
  }
}
