/// 場景領域模型
///
/// 定義場景動作序列,支援一鍵執行多個設備的預定義操作
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../exceptions/domain_exception.dart';
import 'enums.dart';

part 'scene.freezed.dart';

/// 場景動作模型,表示場景中對單一設備執行的操作
///
/// 每個場景動作包含:
/// - 目標設備 ([deviceId])
/// - 指令類型 ([command]): toggle, setLevel, setMode
/// - 指令參數 ([payload]): 根據指令類型提供不同的參數
/// - 執行順序 ([order]): 數字越小越先執行
/// - 延遲時間 ([delayMs]): 執行此動作後等待的毫秒數
///
/// 範例:
/// ```dart
/// // 切換燈光 (不需 payload)
/// final toggleAction = SceneAction(
///   deviceId: 'light-1',
///   command: CommandType.toggle,
///   order: 0,
/// );
///
/// // 設定亮度為 80% (需要 'level' 參數)
/// final dimAction = SceneAction(
///   deviceId: 'light-2',
///   command: CommandType.setLevel,
///   payload: {'level': 80},
///   order: 1,
///   delayMs: 500, // 執行後等待 500ms
/// );
///
/// // 設定恆溫器為冷卻模式 (需要 'mode' 參數)
/// final coolAction = SceneAction(
///   deviceId: 'thermostat-1',
///   command: CommandType.setMode,
///   payload: {'mode': 'cool'},
///   order: 2,
/// );
/// ```
@freezed
abstract class SceneAction with _$SceneAction {
  /// 用於自訂方法的私有建構子
  const SceneAction._();

  /// 建立場景動作實例
  ///
  /// 參數:
  /// - [deviceId] 目標設備的 ID,不可為空字串
  /// - [command] 指令類型,決定對設備執行什麼操作
  /// - [payload] 指令參數 Map,預設為空 Map。根據 [command] 提供不同參數:
  ///   - [CommandType.toggle]: 不需參數
  ///   - [CommandType.setLevel]: 需要 'level' 鍵 (數值 0-100)
  ///   - [CommandType.setMode]: 需要 'mode' 鍵 (字串,如 'heat', 'cool')
  /// - [order] 執行順序,數字越小越先執行,預設為 0
  /// - [delayMs] 執行此動作後延遲的毫秒數,預設為 0 (不延遲)
  ///
  /// 拋出:
  /// - [ValidationException] 當 deviceId 為空或 delayMs 為負數時
  ///
  /// 範例:
  /// ```dart
  /// // 第一個動作: 開燈,無延遲
  /// final action1 = SceneAction(
  ///   deviceId: 'light-1',
  ///   command: CommandType.toggle,
  ///   order: 0,
  /// );
  ///
  /// // 第二個動作: 調整亮度,執行後等待 1 秒
  /// final action2 = SceneAction(
  ///   deviceId: 'light-2',
  ///   command: CommandType.setLevel,
  ///   payload: {'level': 60},
  ///   order: 1,
  ///   delayMs: 1000,
  /// );
  /// ```
  @Assert('deviceId != ""', 'deviceId 不可為空')
  @Assert('order >= 0', 'order 不可為負')
  @Assert('delayMs >= 0', 'delayMs 不可為負')
  const factory SceneAction({
    required String deviceId,
    required CommandType command,
    @Default({}) Map<String, Object?> payload,
    @Default(0) int order,
    @Default(0) int delayMs,
  }) = _SceneAction;
}

/// 場景領域模型,包含一組有序的設備操作動作
///
/// 場景是預定義的設備控制序列,可一鍵執行多個設備的操作。例如:
/// - "早安模式": 開燈 → 調整亮度 → 設定恆溫器
/// - "離家模式": 關閉所有燈光 → 鎖門 → 設定警報
///
/// 使用 Freezed 自動生成不可變類別的樣板代碼 (copyWith, ==, hashCode, toString)。
///
/// 場景特性:
/// - 包含至少一個 [SceneAction]
/// - 動作會按 [SceneAction.order] 自動排序
/// - 同一設備不可重複出現 (避免衝突)
/// - [actions] 列表是不可變的 (unmodifiable)
///
/// 範例:
/// ```dart
/// // 建立 "早安模式" 場景
/// final morningScene = Scene.create(
///   id: 'morning',
///   name: '早安模式',
///   description: '每天早上 7 點自動執行',
///   actions: [
///     SceneAction(
///       deviceId: 'bedroom-light',
///       command: CommandType.toggle,
///       order: 0,
///     ),
///     SceneAction(
///       deviceId: 'living-room-light',
///       command: CommandType.setLevel,
///       payload: {'level': 80},
///       order: 1,
///       delayMs: 500,
///     ),
///     SceneAction(
///       deviceId: 'thermostat',
///       command: CommandType.setMode,
///       payload: {'mode': 'heat'},
///       order: 2,
///     ),
///   ],
/// );
/// ```
@freezed
abstract class Scene with _$Scene {
  /// 用於自訂方法的私有建構子
  const Scene._();

  /// 私有 Freezed factory - 由 [Scene.create] 內部使用。
  @Assert('id != ""', 'id 不可為空')
  @Assert('name != ""', 'name 不可為空')
  @Assert('actions.length != 0', 'actions 不可為空')
  const factory Scene({
    required String id,
    required String name,
    String? description,
    required List<SceneAction> actions,
  }) = _Scene;

  /// 建立場景實例 (推薦的建構方式)
  ///
  /// 建構時會自動執行以下處理:
  /// 1. 驗證 actions 至少有一個動作
  /// 2. 按 [SceneAction.order] 由小到大排序
  /// 3. 檢查同一設備不重複出現
  ///
  /// 參數:
  /// - [id] 場景唯一識別碼,不可為空字串
  /// - [name] 場景名稱,不可為空字串
  /// - [actions] 場景包含的動作列表,至少需要一個動作
  /// - [description] 場景描述,可選
  ///
  /// 拋出:
  /// - [ValidationException] 當 id/name 為空或 actions 為空列表時
  /// - [ConflictException] 當同一設備重複出現在 actions 中時
  ///
  /// 範例:
  /// ```dart
  /// // 簡單的 "離家模式" 場景
  /// final leaveHome = Scene.create(
  ///   id: 'leave-home',
  ///   name: '離家模式',
  ///   description: '關閉所有設備',
  ///   actions: [
  ///     SceneAction(deviceId: 'light-1', command: CommandType.toggle, order: 0),
  ///     SceneAction(deviceId: 'light-2', command: CommandType.toggle, order: 1),
  ///     SceneAction(deviceId: 'plug-1', command: CommandType.toggle, order: 2),
  ///   ],
  /// );
  ///
  /// // 動作會自動排序
  /// print(leaveHome.actions[0].order); // 0
  /// print(leaveHome.actions[1].order); // 1
  /// ```
  factory Scene.create({
    required String id,
    required String name,
    required List<SceneAction> actions,
    String? description,
  }) {
    if (id.isEmpty || name.isEmpty) {
      throw const ValidationException('id/name 不可為空');
    }

    if (actions.isEmpty) {
      throw ValidationException('場景 $name 至少需要一個動作');
    }

    // 排序動作
    final sorted = List<SceneAction>.from(actions)
      ..sort((a, b) => a.order.compareTo(b.order));

    // 檢查設備 ID 不重複
    final deviceIds = <String>{};
    for (final action in sorted) {
      if (!deviceIds.add(action.deviceId)) {
        throw const ConflictException('同一設備重複出現在場景中');
      }
    }

    return Scene(
      id: id,
      name: name,
      description: description,
      actions: List<SceneAction>.unmodifiable(sorted),
    );
  }
}
