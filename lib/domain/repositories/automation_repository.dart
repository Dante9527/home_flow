/// 自動化資料儲存庫介面
///
/// 定義自動化排程的資料存取抽象層,包含查詢、排程、取消等操作
library;

import 'package:home_flow/utils/result.dart';

import '../models/automation.dart';

/// 自動化規則資料儲存庫介面,定義自動化規則的管理與排程契約
///
/// 所有方法可能拋出:
/// - [ConflictException] 當規則時間衝突或 ID 重複時
/// - [ConnectivityException] 當網路連線失敗或 API 無法回應時
/// - [NotFoundException] 當指定的自動化規則不存在時
/// - [ValidationException] 當規則定義無效或格式錯誤時
abstract class AutomationRepository {
  /// 取得所有自動化規則清單。
  ///
  /// 從資料來源取得所有已定義的自動化規則,包含觸發條件、動作與啟用狀態
  ///
  /// 返回 [Result]:
  /// - Success: 包含所有自動化規則的列表。若無任何規則則為空列表
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final result = await automationRepository.getAutomations();
  /// result.fold(
  ///   onOk: (automations) {
  ///     final enabledCount = automations.where((a) => a.enabled).length;
  ///     print('共有 $enabledCount 個自動化規則啟用中');
  ///   },
  ///   onError: (error) => print('取得規則失敗: $error'),
  /// );
  /// ```
  Future<Result<List<Automation>>> getAutomations();

  /// 取得指定 ID 的自動化規則。
  ///
  /// 從資料來源查詢單一自動化規則
  ///
  /// 參數:
  /// - [id] 自動化規則 ID (不可為空)
  ///
  /// 返回 [Result]:
  /// - Success: 指定的自動化規則
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ValidationException] 當 ID 為空時
  /// - [NotFoundException] 當規則不存在時
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final result = await automationRepository.getAutomation('auto-1');
  /// result.when(
  ///   onOk: (automation) => print('規則名稱: ${automation.name}'),
  ///   onError: (error) => print('查詢失敗: $error'),
  /// );
  /// ```
  Future<Result<Automation>> getAutomation(String id);

  /// 建立新的自動化規則。
  ///
  /// 將自動化規則儲存至資料來源並設定後台排程任務
  ///
  /// 參數:
  /// - [automation] 要建立的自動化規則 (id 應為新生成的 UUID)
  ///
  /// 返回 [Result]:
  /// - Success: 已儲存的自動化規則
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConflictException] 當 ID 已存在時
  /// - [ValidationException] 當規則資料無效時
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final automation = Automation(
  ///   id: uuid.v4(),
  ///   name: '早安模式',
  ///   triggers: [Trigger.time(timeOfDay: '07:00', weekdays: [1, 2, 3, 4, 5])],
  ///   actions: [SceneAction(deviceId: 'light-1', command: CommandType.toggle)],
  /// );
  /// final result = await automationRepository.createAutomation(automation);
  /// ```
  Future<Result<Automation>> createAutomation(Automation automation);

  /// 更新現有的自動化規則。
  ///
  /// 更新已存在的自動化規則並重新設定排程任務
  ///
  /// 參數:
  /// - [automation] 要更新的自動化規則 (id 必須已存在)
  ///
  /// 返回 [Result]:
  /// - Success: 更新後的自動化規則
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [NotFoundException] 當規則不存在時
  /// - [ValidationException] 當規則資料無效時
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final updated = automation.copyWith(enabled: false);
  /// final result = await automationRepository.updateAutomation(updated);
  /// ```
  Future<Result<Automation>> updateAutomation(Automation automation);

  /// 刪除指定的自動化規則。
  ///
  /// 停止規則的排程任務並從資料來源移除
  ///
  /// 參數:
  /// - [id] 要刪除的自動化規則 ID (不可為空)
  ///
  /// 返回 [Result]:
  /// - Success: 操作成功完成
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ValidationException] 當 ID 為空時
  /// - [NotFoundException] 當規則不存在時
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final result = await automationRepository.deleteAutomation('auto-1');
  /// ```
  Future<Result<void>> deleteAutomation(String id);
}
