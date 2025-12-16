/// 假自動化 Repository (開發用)
///
/// 提供模擬的自動化資料，用於開發和測試環境
///
/// 不需要後端 API，完全離線運作
library;

import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/repositories/automation_repository.dart';
import 'package:home_flow/utils/result.dart';

/// 假自動化 Repository 實作
///
/// 開發環境使用，提供以下功能：
/// - 預設 2 個假自動化（工作日早晨、高溫警報）
/// - 模擬自動化 CRUD 操作
/// - 不需要後端 API
///
/// 假自動化列表：
/// - 工作日早晨 (auto-morning): 每天早上 7:00 開燈
/// - 高溫警報 (auto-temp): 溫度超過 30 度時開冷氣
class FakeAutomationRepository implements AutomationRepository {
  /// 內部自動化狀態
  final List<Automation> _automations = [
    Automation(
      id: 'auto-morning',
      name: '工作日早晨',
      triggers: [
        Trigger.time(timeOfDay: '07:00', weekdays: [1, 2, 3, 4, 5]),
      ],
      actions: [
        const SceneAction(deviceId: 'light-2', command: CommandType.toggle),
      ],
      enabled: true,
      timezone: 'Asia/Taipei',
    ),
    Automation(
      id: 'auto-temp',
      name: '高溫警報',
      triggers: [
        Trigger.sensorThreshold(
          sensorKey: 'temperature',
          operator: '>',
          value: 30,
        ),
      ],
      actions: [
        const SceneAction(
          deviceId: 'thermostat-1',
          command: CommandType.toggle,
        ),
      ],
      enabled: true,
    ),
  ];

  /// 自動遞增 ID 計數器
  int _idCounter = 1;

  @override
  Future<Result<List<Automation>>> getAutomations() async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 返回自動化列表的複本
    return Result.ok(List<Automation>.from(_automations));
  }

  @override
  Future<Result<Automation>> getAutomation(String id) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 200));

    // 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('自動化 ID 不可為空'));
    }

    // 查找自動化
    final automation = _automations.cast<Automation?>().firstWhere(
      (a) => a?.id == id,
      orElse: () => null,
    );

    if (automation == null) {
      return Result.error(NotFoundException('自動化規則不存在: $id'));
    }

    return Result.ok(automation);
  }

  @override
  Future<Result<Automation>> createAutomation(Automation automation) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 驗證名稱
    if (automation.name.trim().isEmpty) {
      return const Result.error(ValidationException('自動化名稱不可為空'));
    }

    // 產生新 ID
    final newId = 'auto-${_idCounter++}';
    final newAutomation = Automation(
      id: newId,
      name: automation.name,
      triggers: automation.triggers,
      actions: automation.actions,
      enabled: automation.enabled,
      conditions: automation.conditions,
      timezone: automation.timezone,
    );

    // 新增到列表
    _automations.add(newAutomation);

    return Result.ok(newAutomation);
  }

  @override
  Future<Result<Automation>> updateAutomation(Automation automation) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 驗證名稱
    if (automation.name.trim().isEmpty) {
      return const Result.error(ValidationException('自動化名稱不可為空'));
    }

    // 查找自動化
    final index = _automations.indexWhere((a) => a.id == automation.id);
    if (index == -1) {
      return Result.error(NotFoundException('自動化規則不存在: ${automation.id}'));
    }

    // 更新自動化
    _automations[index] = automation;

    return Result.ok(automation);
  }

  @override
  Future<Result<void>> deleteAutomation(String id) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 驗證 ID
    if (id.trim().isEmpty) {
      return const Result.error(ValidationException('自動化 ID 不可為空'));
    }

    // 查找自動化
    final index = _automations.indexWhere((a) => a.id == id);
    if (index == -1) {
      return Result.error(NotFoundException('自動化規則不存在: $id'));
    }

    // 刪除自動化
    _automations.removeAt(index);

    return const Result.ok(null);
  }
}
