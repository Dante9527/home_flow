/// 排程自動化用例
///
/// 封裝自動化排程的業務邏輯,包含時間驗證、衝突檢查及排程註冊。
///
library;

import 'package:home_flow/utils/result.dart';

import '../exceptions/domain_exception.dart';
import '../models/automation.dart';
import '../repositories/automation_repository.dart';

/// Now 函數型態定義,用於測試時注入當前時間。
typedef Now = DateTime Function();

/// 建立或更新自動化排程的業務邏輯用例。
///
/// 此 Use Case 封裝了自動化規則排程的完整驗證流程:
/// 1. 驗證下次執行時間是否在未來 (避免排程已過期的規則)
/// 2. 檢查 ID 衝突 (避免重複的自動化 ID)
/// 3. 儲存並啟動排程任務
///
/// 支援依賴注入的時間函數 ([Now]),便於單元測試時模擬當前時間。
class ScheduleAutomationUseCase {
  /// 建立 [ScheduleAutomationUseCase] 實例。
  ///
  /// 參數:
  /// - [_repository] 自動化規則資料儲存庫,用於儲存與排程規則
  /// - [now] 可選的時間函數,預設為 [DateTime.now]。測試時可注入固定時間
  ///
  /// 範例:
  /// ```dart
  /// // 正常使用 (使用系統時間)
  /// final useCase = ScheduleAutomationUseCase(repository);
  ///
  /// // 測試時注入固定時間
  /// final fixedTime = DateTime(2024, 1, 1, 9, 0);
  /// final useCase = ScheduleAutomationUseCase(
  ///   repository,
  ///   now: () => fixedTime,
  /// );
  /// ```
  ScheduleAutomationUseCase(this._repository, {Now? now})
    : _now = now ?? DateTime.now;

  final AutomationRepository _repository;
  final Now _now;

  /// 執行自動化規則排程。
  ///
  /// 此方法會驗證規則的有效性,包括檢查下次執行時間是否在未來,
  /// 以及是否與現有規則的 ID 衝突。驗證通過後,將規則儲存並啟動排程。
  ///
  /// 參數:
  /// - [automation] 要排程的自動化規則
  /// - [existing] 現有的自動化規則列表,用於檢查 ID 衝突 (預設為空列表)
  ///
  /// 返回 [Result<Automation>]:
  /// - Success: 包含儲存後的自動化規則 (可能包含伺服器生成的 ID 或時間戳)
  /// - Failure: 包含驗證或儲存失敗的錯誤原因
  ///
  /// 可能的錯誤:
  /// - [ValidationException] 排程時間已過或規則定義無效
  /// - [ConflictException] 自動化 ID 與現有規則重複
  /// - [ConnectivityException] 儲存或排程操作失敗
  ///
  /// 範例:
  /// ```dart
  /// // 在 ViewModel 中使用
  /// final useCase = ref.read(scheduleAutomationUseCaseProvider);
  /// final automation = Automation(
  ///   id: 'morning-routine',
  ///   name: '早安自動化',
  ///   triggers: [TimeTrigger(timeOfDay: '07:00', weekdays: [1, 2, 3, 4, 5])],
  ///   actions: [SceneAction(deviceId: 'light-1', command: CommandType.toggle)],
  /// );
  ///
  /// final existingAutomations = await automationRepository.getAutomations();
  /// final result = await useCase.execute(
  ///   automation,
  ///   existing: existingAutomations,
  /// );
  ///
  /// result.fold(
  ///   onOk: (saved) {
  ///     final next = saved.nextRunAt();
  ///     showSnackbar('排程成功,下次執行: $next');
  ///   },
  ///   onError: (error) {
  ///     if (error is ValidationException) {
  ///       showSnackbar('排程時間已過,請重新設定');
  ///     } else if (error is ConflictException) {
  ///       showSnackbar('ID 重複,請使用其他 ID');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Result<Automation>> execute(
    Automation automation, {
    List<Automation> existing = const [],
  }) async {
    try {
      _ensureFutureTime(automation);
      _ensureNoConflict(automation, existing);
      final saved = await _repository.schedule(automation);
      return Result.ok(saved);
    } on DomainException catch (e) {
      return Result.error(e);
    } on Exception catch (e) {
      return Result.error(ValidationException('建立自動化失敗', cause: e));
    }
  }

  /// 驗證自動化規則的下次執行時間是否在未來。
  ///
  /// 使用 [Automation.nextRunAt] 計算下次執行時間,若計算結果為 null
  /// (表示規則無法產生有效的執行時間) 或時間已過,則拋出 [ValidationException]。
  ///
  /// 參數:
  /// - [automation] 要驗證的自動化規則
  ///
  /// 拋出:
  /// - [ValidationException] 當下次執行時間為 null 或已過期時
  void _ensureFutureTime(Automation automation) {
    final next = automation.nextRunAt(_now());
    if (next == null || !next.isAfter(_now())) {
      throw const ValidationException('排程時間已過');
    }
  }

  /// 驗證自動化規則的 ID 是否與現有規則衝突。
  ///
  /// 檢查新規則的 ID 是否已存在於現有規則列表中。若存在重複,
  /// 表示嘗試建立 ID 相同的規則,拋出 [ConflictException]。
  ///
  /// 參數:
  /// - [automation] 要驗證的自動化規則
  /// - [existing] 現有的自動化規則列表
  ///
  /// 拋出:
  /// - [ConflictException] 當 ID 重複時
  void _ensureNoConflict(Automation automation, List<Automation> existing) {
    final ids = existing.map((a) => a.id).toSet();
    if (ids.contains(automation.id)) {
      throw const ConflictException('自動化 ID 重複');
    }
  }
}
