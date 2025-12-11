/// 場景資料儲存庫介面
///
/// 定義場景資料的存取與執行抽象層,支援查詢、執行與驗證等操作。
library;

import 'package:home_flow/utils/result.dart';

import '../models/scene.dart';

/// 場景資料儲存庫介面,定義場景資料存取與執行的契約
///
/// 所有方法可能拋出:
/// - [ConnectivityException] 當網路連線失敗或 API 無法回應時
/// - [NotFoundException] 當指定的場景或設備不存在時
/// - [ValidationException] 當場景定義驗證失敗或參數格式錯誤時
abstract class SceneRepository {
  /// 取得所有場景清單。
  ///
  /// 從資料來源取得所有已定義的場景,包含場景的動作序列和描述。
  ///
  /// 返回 [Result]:
  /// - Success: 包含所有場景的列表。若無任何場景則為空列表
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final result = await sceneRepository.getScenes();
  /// result.fold(
  ///   onOk: (scenes) {
  ///     for (final scene in scenes) {
  ///       print('${scene.name}: ${scene.actions.length} 個動作');
  ///     }
  ///   },
  ///   onError: (error) => print('取得場景失敗: $error'),
  /// );
  /// ```
  Future<Result<List<Scene>>> getScenes();

  /// 取得指定 ID 的場景
  ///
  /// 參數:
  /// - [id] 場景 ID
  ///
  /// 返回:
  /// - 成功: 場景物件
  /// - 失敗: NotFoundException (場景不存在)
  ///
  /// 範例:
  /// ```dart
  /// final result = await sceneRepository.getScene('good-morning');
  /// result.when(
  ///   onOk: (scene) => print('場景: ${scene.name}'),
  ///   onError: (error) => print('取得場景失敗: $error'),
  /// );
  /// ```
  Future<Result<Scene>> getScene(String id);

  /// 建立新場景
  ///
  /// 參數:
  /// - [scene] 要建立的場景 (id 應為新生成的 UUID)
  ///
  /// 返回:
  /// - 成功: 已儲存的場景
  /// - 失敗: ConflictException (ID 已存在), ValidationException (資料無效)
  ///
  /// 範例:
  /// ```dart
  /// final newScene = Scene(
  ///   id: uuid.v4(),
  ///   name: '離家模式',
  ///   actions: [/* ... */],
  /// );
  /// final result = await sceneRepository.createScene(newScene);
  /// ```
  Future<Result<Scene>> createScene(Scene scene);

  /// 更新現有場景
  ///
  /// 參數:
  /// - [scene] 要更新的場景 (id 必須已存在)
  ///
  /// 返回:
  /// - 成功: 更新後的場景
  /// - 失敗: NotFoundException (場景不存在), ValidationException (資料無效)
  ///
  /// 範例:
  /// ```dart
  /// final updatedScene = existingScene.copyWith(name: '新名稱');
  /// final result = await sceneRepository.updateScene(updatedScene);
  /// ```
  Future<Result<Scene>> updateScene(Scene scene);

  /// 刪除指定的場景
  ///
  /// 參數:
  /// - [id] 要刪除的場景 ID
  ///
  /// 返回:
  /// - 成功: void
  /// - 失敗: NotFoundException (場景不存在)
  ///
  /// 範例:
  /// ```dart
  /// final result = await sceneRepository.deleteScene('old-scene-id');
  /// ```
  Future<Result<void>> deleteScene(String id);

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
