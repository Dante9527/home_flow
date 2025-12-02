/// 驗證場景用例
///
/// 封裝場景可執行性驗證的業務邏輯,檢查設備存在性及指令相容性。
///
library;

import 'package:home_flow/utils/result.dart';

import '../exceptions/domain_exception.dart';
import '../models/scene.dart';
import '../repositories/scene_repository.dart';

/// 驗證場景可執行性的業務邏輯用例。
///
/// 此 Use Case 封裝了場景驗證的邏輯,委派給 [SceneRepository.validateScene]
/// 執行實際的驗證工作。驗證內容通常包括:
/// - 場景是否存在
/// - 動作引用的設備是否都存在
/// - 設備是否支援場景要求的指令型態
/// - 動作定義是否符合格式要求
///
/// 驗證通過後返回完整的場景物件,失敗則返回詳細的錯誤原因。
class ValidateSceneUseCase {
  /// 建立 [ValidateSceneUseCase] 實例。
  ///
  /// 參數:
  /// - [_repository] 場景資料儲存庫,用於執行場景驗證
  ValidateSceneUseCase(this._repository);

  final SceneRepository _repository;

  /// 執行場景驗證。
  ///
  /// 此方法呼叫 Repository 層的驗證邏輯,檢查場景的所有定義是否有效且可執行。
  /// 驗證是執行場景前的必要步驟,確保場景不會因為定義錯誤而執行失敗。
  ///
  /// 參數:
  /// - [sceneId] 要驗證的場景 ID
  ///
  /// 返回 [Result<Scene>]:
  /// - Success: 場景有效,包含完整的場景物件
  /// - Failure: 場景無效,包含驗證失敗的詳細原因
  ///
  /// 可能的錯誤:
  /// - [NotFoundException] 場景不存在或動作引用的設備不存在
  /// - [ValidationException] 場景定義無效,如:
  ///   - 動作列表為空
  ///   - 設備不支援指令型態 (如感測器不支援 toggle)
  ///   - payload 格式不正確 (如 setLevel 缺少 'level' 鍵)
  /// - [ConnectivityException] 驗證過程中網路失敗
  ///
  /// 範例:
  /// ```dart
  /// // 在建立場景後立即驗證
  /// final useCase = ref.read(validateSceneUseCaseProvider);
  /// final result = await useCase.execute('new-scene-123');
  ///
  /// result.fold(
  ///   onOk: (scene) {
  ///     showSnackbar('場景驗證通過,可以執行');
  ///     // 可以安全執行場景
  ///     executeSceneUseCase.execute(scene.id);
  ///   },
  ///   onError: (error) {
  ///     if (error is NotFoundException) {
  ///       showSnackbar('場景中引用的設備不存在,請檢查設定');
  ///     } else if (error is ValidationException) {
  ///       showSnackbar('場景定義無效: ${error.message}');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Result<Scene>> execute(String sceneId) async {
    try {
      final validated = await _repository.validateScene(sceneId);
      return validated;
    } on DomainException catch (e) {
      return Result.error(e);
    } on Exception catch (e) {
      return Result.error(ValidationException('驗證場景失敗', cause: e));
    }
  }
}
