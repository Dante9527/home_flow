/// 假場景 Repository (開發用)
///
/// 提供模擬的場景資料，用於開發和測試環境
///
/// 不需要後端 API，完全離線運作
library;

import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/repositories/scene_repository.dart';
import 'package:home_flow/utils/result.dart';

/// 假場景 Repository 實作
///
/// 開發環境使用，提供以下功能：
/// - 預設 2 個假場景（早安模式、離家模式）
/// - 模擬場景 CRUD 操作
/// - 模擬場景執行與驗證
/// - 不需要後端 API
///
/// 假場景列表：
/// - 早安模式 (morning): 開啟臥室燈、調整客廳燈亮度
/// - 離家模式 (leave-home): 關閉所有設備
class FakeSceneRepository implements SceneRepository {
  /// 內部場景狀態
  final List<Scene> _scenes = [
    Scene.create(
      id: 'morning',
      name: '早安模式',
      description: '開啟臥室燈和客廳燈',
      actions: [
        const SceneAction(
          deviceId: 'light-2',
          command: CommandType.toggle,
          order: 0,
        ),
        const SceneAction(
          deviceId: 'light-1',
          command: CommandType.setLevel,
          payload: {'level': 80},
          order: 1,
          delayMs: 500,
        ),
      ],
    ),
    Scene.create(
      id: 'leave-home',
      name: '離家模式',
      description: '關閉所有設備',
      actions: [
        const SceneAction(
          deviceId: 'light-1',
          command: CommandType.toggle,
          order: 0,
        ),
        const SceneAction(
          deviceId: 'light-2',
          command: CommandType.toggle,
          order: 1,
        ),
        const SceneAction(
          deviceId: 'thermostat-1',
          command: CommandType.toggle,
          order: 2,
        ),
      ],
    ),
  ];

  /// 自動遞增 ID 計數器
  int _idCounter = 1;

  /// 已知的設備 ID 列表 (用於驗證)
  final Set<String> _validDeviceIds = {
    'light-1',
    'light-2',
    'thermostat-1',
    'sensor-1',
    'plug-1',
  };

  @override
  Future<Result<List<Scene>>> getScenes() async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 返回場景列表的複本
    return Result.ok(List<Scene>.from(_scenes));
  }

  @override
  Future<Result<Scene>> getScene(String id) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 200));

    // 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('場景 ID 不可為空'));
    }

    // 查找場景
    final scene = _scenes.cast<Scene?>().firstWhere(
      (s) => s?.id == id,
      orElse: () => null,
    );

    if (scene == null) {
      return Result.error(NotFoundException('場景不存在: $id'));
    }

    return Result.ok(scene);
  }

  @override
  Future<Result<Scene>> createScene(Scene scene) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 驗證名稱
    if (scene.name.trim().isEmpty) {
      return const Result.error(ValidationException('場景名稱不可為空'));
    }

    // 產生新 ID
    final newId = 'scene-${_idCounter++}';
    final newScene = Scene.create(
      id: newId,
      name: scene.name,
      description: scene.description,
      actions: scene.actions,
    );

    // 新增到列表
    _scenes.add(newScene);

    return Result.ok(newScene);
  }

  @override
  Future<Result<Scene>> updateScene(Scene scene) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 驗證名稱
    if (scene.name.trim().isEmpty) {
      return const Result.error(ValidationException('場景名稱不可為空'));
    }

    // 查找場景
    final index = _scenes.indexWhere((s) => s.id == scene.id);
    if (index == -1) {
      return Result.error(NotFoundException('場景不存在: ${scene.id}'));
    }

    // 更新場景
    _scenes[index] = scene;

    return Result.ok(scene);
  }

  @override
  Future<Result<void>> deleteScene(String id) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 300));

    // 驗證 ID
    if (id.isEmpty) {
      return const Result.error(ValidationException('場景 ID 不可為空'));
    }

    // 查找場景
    final index = _scenes.indexWhere((s) => s.id == id);
    if (index == -1) {
      return Result.error(NotFoundException('場景不存在: $id'));
    }

    // 刪除場景
    _scenes.removeAt(index);

    return const Result.ok(null);
  }

  @override
  Future<Result<void>> executeScene(String sceneId) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 500));

    // 驗證 ID
    if (sceneId.isEmpty) {
      return const Result.error(ValidationException('場景 ID 不可為空'));
    }

    // 查找場景
    final scene = _scenes.cast<Scene?>().firstWhere(
      (s) => s?.id == sceneId,
      orElse: () => null,
    );

    if (scene == null) {
      return Result.error(NotFoundException('場景不存在: $sceneId'));
    }

    // 模擬執行成功
    return const Result.ok(null);
  }

  @override
  Future<Result<Scene>> validateScene(String sceneId) async {
    // 模擬網路延遲
    await Future.delayed(const Duration(milliseconds: 200));

    // 驗證 ID
    if (sceneId.isEmpty) {
      return const Result.error(ValidationException('場景 ID 不可為空'));
    }

    // 查找場景
    final scene = _scenes.cast<Scene?>().firstWhere(
      (s) => s?.id == sceneId,
      orElse: () => null,
    );

    if (scene == null) {
      return Result.error(NotFoundException('場景不存在: $sceneId'));
    }

    // 驗證所有動作引用的設備是否存在
    final missingDevices = <String>[];
    for (final action in scene.actions) {
      if (!_validDeviceIds.contains(action.deviceId)) {
        missingDevices.add(action.deviceId);
      }
    }

    if (missingDevices.isNotEmpty) {
      return Result.error(
        NotFoundException('場景引用的設備不存在: ${missingDevices.join(', ')}'),
      );
    }

    return Result.ok(scene);
  }
}
