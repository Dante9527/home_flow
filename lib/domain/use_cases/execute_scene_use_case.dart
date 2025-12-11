/// 執行場景用例
///
/// 封裝場景執行的業務邏輯,包含驗證、按順序執行動作、延遲處理及錯誤管理
library;

import 'package:home_flow/utils/result.dart';

import '../exceptions/domain_exception.dart';
import '../models/enums.dart';
import '../models/scene.dart';
import '../repositories/device_repository.dart';
import '../repositories/scene_repository.dart';

/// 執行場景的業務邏輯用例,依序執行場景定義的所有動作
///
/// 此 Use Case 封裝了場景執行的完整流程:
/// 1. 驗證場景的有效性 (設備存在、支援指令等)
/// 2. 按照 [SceneAction.order] 順序執行動作
/// 3. 遵守每個動作的延遲設定 [SceneAction.delayMs]
/// 4. 任一動作失敗時,立即停止並返回錯誤 (fail-fast 策略)
///
/// 場景執行是原子性的 - 要麼全部成功,要麼在第一個失敗處停止
class ExecuteSceneUseCase {
  /// 建立 [ExecuteSceneUseCase] 實例
  ///
  /// 參數:
  /// - [_deviceRepository] 設備資料儲存庫,用於執行設備控制
  /// - [_sceneRepository] 場景資料儲存庫,用於驗證場景
  ExecuteSceneUseCase(this._deviceRepository, this._sceneRepository);

  final DeviceRepository _deviceRepository;
  final SceneRepository _sceneRepository;

  /// 執行指定的場景。
  ///
  /// 此方法會先驗證場景,確保所有引用的設備存在且支援場景要求的指令
  /// 驗證通過後,依序執行場景的每個動作。
  ///
  /// 參數:
  /// - [sceneId] 要執行的場景 ID
  ///
  /// 返回 [Result<void>]:
  /// - Success: 場景所有動作執行成功
  /// - Failure: 驗證失敗或任一動作執行失敗
  ///
  /// 可能的錯誤:
  /// - [NotFoundException] 場景或動作引用的設備不存在
  /// - [ValidationException] 場景定義無效或設備不支援指令
  /// - [ConnectivityException] 設備離線或操作失敗
  ///
  /// 範例:
  /// ```dart
  /// // 在 ViewModel 中使用
  /// final useCase = ref.read(executeSceneUseCaseProvider);
  /// final result = await useCase.execute('good-morning');
  ///
  /// result.fold(
  ///   onOk: (_) {
  ///     showSnackbar('早安場景執行成功');
  ///   },
  ///   onError: (error) {
  ///     if (error is ConnectivityException) {
  ///       showSnackbar('部分設備離線,場景執行中止');
  ///     } else {
  ///       showSnackbar('場景執行失敗: ${error.message}');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Result<void>> execute(String sceneId) async {
    try {
      final sceneResult = await _sceneRepository.validateScene(sceneId);
      return await sceneResult.fold(
        onOk: (scene) => _runScene(scene),
        onError: (error) => Result.error(error),
      );
    } on DomainException catch (e) {
      return Result.error(e);
    } on Exception catch (e) {
      return Result.error(ValidationException('執行場景失敗', cause: e));
    }
  }

  /// 執行場景的所有動作。
  ///
  /// 此方法按照動作的排序順序 ([SceneAction.order]) 依序執行每個動作,
  /// 並在動作之間插入指定的延遲 ([SceneAction.delayMs])
  ///
  /// 根據 [CommandType] 執行不同的操作:
  /// - [CommandType.toggle]: 切換設備開關狀態
  /// - [CommandType.setLevel]: 設定數值參數 (如亮度),從 payload 讀取 'level' 鍵
  /// - [CommandType.setMode]: 設定模式 (如溫度模式),從 payload 讀取 'mode' 鍵
  ///
  /// 若任一動作執行失敗,立即返回錯誤,後續動作不會執行
  ///
  /// 參數:
  /// - [scene] 已驗證的場景物件
  ///
  /// 返回 [Result<void>]:
  /// - Success: 所有動作執行成功
  /// - Failure: 任一動作執行失敗
  ///
  /// 範例場景執行流程:
  /// ```
  /// Scene: "早安模式"
  /// Action 1 (order: 0): toggle 臥室燈 → 執行 → 等待 0ms
  /// Action 2 (order: 1): setLevel 客廳燈亮度 80% → 執行 → 等待 500ms
  /// Action 3 (order: 2): setMode 恆溫器加熱模式 → 執行 → 完成
  /// ```
  Future<Result<void>> _runScene(Scene scene) async {
    for (final action in scene.actions) {
      try {
        Result<void> actionResult;

        switch (action.command) {
          case CommandType.toggle:
            actionResult = await _deviceRepository.toggleDevice(
              action.deviceId,
            );
            break;
          case CommandType.setLevel:
          case CommandType.setMode:
            final deviceResult = await _deviceRepository.getDevice(
              action.deviceId,
            );
            actionResult = await deviceResult.flatMapAsync((device) async {
              final updated = device.mergeTelemetry(action.payload);
              return _deviceRepository.updateDevice(updated);
            });
            break;
        }

        // 檢查動作執行結果
        if (actionResult.isError) {
          return Result.error((actionResult as Error).error);
        }

        if (action.delayMs > 0) {
          await Future<void>.delayed(Duration(milliseconds: action.delayMs));
        }
      } on DomainException catch (e) {
        return Result.error(e);
      }
    }
    return const Result<void>.ok(null);
  }
}
