/// 場景資料儲存庫介面
///
/// 定義場景的資料存取抽象層,包含查詢、執行、驗證等操作。
///
library;

import 'package:home_flow/utils/result.dart';

import '../models/scene.dart';

/// 場景資料儲存庫介面,定義場景資料存取與執行的契約。
///
/// 此介面遵循 Repository Pattern,管理場景定義及其執行邏輯。
/// 場景執行通常涉及多個設備的順序操作,因此使用 [Result] 型態包裝結果,
/// 以便優雅地處理部分失敗的情況。
///
/// 實際實作位於 Data 層,會呼叫 [DeviceRepository] 執行具體的設備控制。
abstract class SceneRepository {
  /// 取得所有場景清單。
  ///
  /// 從資料來源取得所有已定義的場景,包含場景的動作序列和描述。
  ///
  /// 返回包含所有場景的列表。若無任何場景則返回空列表。
  ///
  /// 拋出:
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final scenes = await sceneRepository.getScenes();
  /// for (final scene in scenes) {
  ///   print('${scene.name}: ${scene.actions.length} 個動作');
  /// }
  /// ```
  Future<List<Scene>> getScenes();

  /// 執行指定的場景。
  ///
  /// 按照場景定義的動作順序 ([SceneAction.order]) 依序執行,並遵守延遲設定
  /// ([SceneAction.delayMs])。若任一動作失敗,後續動作將不會執行。
  ///
  /// 參數:
  /// - [sceneId] 要執行的場景 ID
  ///
  /// 返回 [Result<void>]:
  /// - Success: 場景執行成功
  /// - Failure: 場景執行失敗,包含錯誤原因
  ///
  /// 失敗情況:
  /// - 場景不存在 ([NotFoundException])
  /// - 場景包含的設備不存在或離線 ([ConnectivityException])
  /// - 動作執行失敗 ([ValidationException] 或其他錯誤)
  ///
  /// 範例:
  /// ```dart
  /// final result = await sceneRepository.executeScene('good-morning');
  /// result.when(
  ///   success: (_) => print('場景執行成功'),
  ///   failure: (error) => print('場景執行失敗: $error'),
  /// );
  /// ```
  Future<Result<void>> executeScene(String sceneId);

  /// 驗證場景的有效性。
  ///
  /// 檢查場景定義是否有效,包括:
  /// - 場景是否存在
  /// - 動作中引用的設備是否都存在
  /// - 設備是否支援場景要求的指令型態
  ///
  /// 此方法通常在場景建立/編輯後呼叫,確保場景可以正常執行。
  ///
  /// 參數:
  /// - [sceneId] 要驗證的場景 ID
  ///
  /// 返回 [Result<Scene>]:
  /// - Success: 場景有效,返回完整的場景物件
  /// - Failure: 場景無效,包含驗證失敗原因
  ///
  /// 失敗情況:
  /// - 場景不存在 ([NotFoundException])
  /// - 動作引用的設備不存在 ([NotFoundException])
  /// - 設備不支援指令型態 ([ValidationException])
  ///
  /// 範例:
  /// ```dart
  /// final result = await sceneRepository.validateScene('good-night');
  /// result.fold(
  ///   onSuccess: (scene) => print('場景 ${scene.name} 驗證通過'),
  ///   onFailure: (error) => print('驗證失敗: $error'),
  /// );
  /// ```
  Future<Result<Scene>> validateScene(String sceneId);
}
