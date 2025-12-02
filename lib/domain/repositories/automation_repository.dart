/// 自動化資料儲存庫介面
///
/// 定義自動化排程的資料存取抽象層,包含查詢、排程、取消等操作。
///
library;

import '../models/automation.dart';

/// 自動化規則資料儲存庫介面,定義自動化規則的管理與排程契約。
///
/// 此介面遵循 Repository Pattern,管理自動化規則的儲存、排程與取消。
/// 自動化規則通常涉及複雜的時間計算和後台任務排程,實作層需要整合
/// 排程服務 (如 cron job、background tasks)。
///
/// 所有方法可能拋出:
/// - [NotFoundException] 當指定的自動化規則不存在時
/// - [ValidationException] 當規則定義無效時
/// - [ConnectivityException] 當網路連線失敗時
abstract class AutomationRepository {
  /// 取得所有自動化規則清單。
  ///
  /// 從資料來源取得所有已定義的自動化規則,包含觸發條件、動作與啟用狀態。
  ///
  /// 返回包含所有自動化規則的列表。若無任何規則則返回空列表。
  ///
  /// 拋出:
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final automations = await automationRepository.getAutomations();
  /// final enabledCount = automations.where((a) => a.enabled).length;
  /// print('共有 $enabledCount 個自動化規則啟用中');
  /// ```
  Future<List<Automation>> getAutomations();

  /// 排程或更新自動化規則。
  ///
  /// 將自動化規則儲存至資料來源,並根據觸發條件設定後台排程任務。
  /// 若規則已存在 (ID 相同),則更新現有規則。
  ///
  /// 此方法會:
  /// 1. 驗證規則定義的有效性 (觸發器、動作、時間格式)
  /// 2. 計算下次執行時間 ([Automation.nextRunAt])
  /// 3. 檢查時間衝突 (可選,依實作決定)
  /// 4. 設定後台排程任務
  ///
  /// 參數:
  /// - [automation] 要排程的自動化規則
  ///
  /// 返回儲存後的自動化規則物件 (可能包含伺服器生成的 ID 或時間戳)。
  ///
  /// 拋出:
  /// - [ValidationException] 當規則定義無效時 (如缺少觸發器或動作)
  /// - [ConflictException] 當規則與現有規則時間衝突時
  /// - [ConnectivityException] 當儲存或排程失敗時
  ///
  /// 範例:
  /// ```dart
  /// final automation = Automation(
  ///   id: 'auto-1',
  ///   name: '早安模式',
  ///   triggers: [TimeTrigger(timeOfDay: '07:00', weekdays: [1, 2, 3, 4, 5])],
  ///   actions: [SceneAction(deviceId: 'light-1', command: CommandType.toggle)],
  /// );
  /// final scheduled = await automationRepository.schedule(automation);
  /// print('下次執行時間: ${scheduled.nextRunAt()}');
  /// ```
  Future<Automation> schedule(Automation automation);

  /// 取消指定的自動化規則。
  ///
  /// 停止規則的排程任務並標記為停用 (若需保留歷史) 或完全刪除 (依實作決定)。
  ///
  /// 參數:
  /// - [automationId] 要取消的自動化規則 ID
  ///
  /// 無返回值,操作成功時靜默完成。
  ///
  /// 拋出:
  /// - [NotFoundException] 當自動化規則不存在時
  /// - [ConnectivityException] 當取消操作失敗時
  ///
  /// 範例:
  /// ```dart
  /// await automationRepository.cancel('auto-1');
  /// print('自動化規則已取消');
  /// ```
  Future<void> cancel(String automationId);
}
