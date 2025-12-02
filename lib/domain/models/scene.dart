/// 場景領域模型
///
/// 定義場景動作序列,支援一鍵執行多個設備的預定義操作。
///
library;

import 'package:meta/meta.dart';

import '../exceptions/domain_exception.dart';
import 'enums.dart';

/// 場景動作模型,表示場景中對單一設備執行的操作。
///
/// 每個場景動作包含:
/// - 目標設備 ([deviceId])
/// - 指令類型 ([command]): toggle, setLevel, setMode
/// - 指令參數 ([payload]): 根據指令類型提供不同的參數
/// - 執行順序 ([order]): 數字越小越先執行
/// - 延遲時間 ([delayMs]): 執行此動作後等待的毫秒數
///
/// 建構時會自動驗證:
/// - deviceId 不可為空字串
/// - delayMs 不可為負數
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
@immutable
class SceneAction {
  /// 建立場景動作實例。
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
  SceneAction({
    required this.deviceId,
    required this.command,
    this.payload = const {},
    this.order = 0,
    this.delayMs = 0,
  }) {
    if (deviceId.isEmpty) {
      throw const ValidationException('deviceId 不可為空');
    }

    if (delayMs < 0) {
      throw const ValidationException('delayMs 不可為負');
    }
  }

  /// 目標設備的唯一識別碼。
  final String deviceId;

  /// 要對設備執行的指令類型。
  final CommandType command;

  /// 指令參數 Map,內容依據 [command] 而定。
  ///
  /// 常見參數結構:
  /// - toggle: `{}` (無參數)
  /// - setLevel: `{'level': 80}` (亮度、音量等)
  /// - setMode: `{'mode': 'heat'}` (恆溫器模式等)
  final Map<String, Object?> payload;

  /// 執行順序,數字越小越先執行。
  ///
  /// 場景會按照此值由小到大排序後依序執行動作。
  final int order;

  /// 執行此動作後延遲的毫秒數。
  ///
  /// 用於在動作之間插入等待時間,例如先開燈再調整亮度時可能需要短暫延遲。
  final int delayMs;

  /// 建立動作的副本,並可選擇性覆蓋特定欄位。
  ///
  /// 參數:
  /// - [deviceId] 新的設備 ID
  /// - [command] 新的指令類型
  /// - [payload] 新的參數 Map
  /// - [order] 新的執行順序
  /// - [delayMs] 新的延遲時間
  ///
  /// 返回一個新的 [SceneAction] 實例。
  ///
  /// 範例:
  /// ```dart
  /// final action = SceneAction(
  ///   deviceId: 'light-1',
  ///   command: CommandType.toggle,
  ///   order: 0,
  /// );
  ///
  /// // 修改執行順序
  /// final reordered = action.copyWith(order: 5);
  ///
  /// // 改為調整亮度
  /// final modified = action.copyWith(
  ///   command: CommandType.setLevel,
  ///   payload: {'level': 70},
  /// );
  /// ```
  SceneAction copyWith({
    String? deviceId,
    CommandType? command,
    Map<String, Object?>? payload,
    int? order,
    int? delayMs,
  }) {
    return SceneAction(
      deviceId: deviceId ?? this.deviceId,
      command: command ?? this.command,
      payload: payload ?? this.payload,
      order: order ?? this.order,
      delayMs: delayMs ?? this.delayMs,
    );
  }

  @override
  int get hashCode =>
      Object.hash(deviceId, command, _hashMap(payload), order, delayMs);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SceneAction &&
        other.deviceId == deviceId &&
        other.command == command &&
        _mapsEqual(other.payload, payload) &&
        other.order == order &&
        other.delayMs == delayMs;
  }
}

/// 場景領域模型,包含一組有序的設備操作動作。
///
/// 場景是預定義的設備控制序列,可一鍵執行多個設備的操作。例如:
/// - "早安模式": 開燈 → 調整亮度 → 設定恆溫器
/// - "離家模式": 關閉所有燈光 → 鎖門 → 設定警報
///
/// 此類別使用 [@immutable] 標記為不可變類別。場景特性:
/// - 包含至少一個 [SceneAction]
/// - 動作會按 [SceneAction.order] 自動排序
/// - 同一設備不可重複出現 (避免衝突)
/// - [actions] 列表是不可變的 (unmodifiable)
///
/// 建構時會自動驗證並排序:
/// - ID 和名稱不可為空字串
/// - 至少需要一個動作
/// - 檢查設備 ID 不重複
/// - 按 order 由小到大排序
///
/// 範例:
/// ```dart
/// // 建立 "早安模式" 場景
/// final morningScene = Scene(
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
///
/// // 執行場景
/// await executeSceneUseCase.execute(morningScene.id);
/// ```
@immutable
class Scene {
  /// 建立場景實例。
  ///
  /// 建構子會自動執行以下處理:
  /// 1. 驗證 actions 至少有一個動作
  /// 2. 按 [SceneAction.order] 由小到大排序
  /// 3. 檢查同一設備不重複出現
  /// 4. 將 actions 設為不可變列表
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
  /// final leaveHome = Scene(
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
  Scene({
    required this.id,
    required this.name,
    required List<SceneAction> actions,
    this.description,
  }) : actions = List<SceneAction>.unmodifiable(
         _sortedValidated(actions, name),
       ) {
    if (id.isEmpty || name.isEmpty) {
      throw const ValidationException('id/name 不可為空');
    }
  }

  /// 場景的唯一識別碼。
  final String id;

  /// 場景的顯示名稱。
  final String name;

  /// 場景的描述說明,可選。
  final String? description;

  /// 場景包含的動作列表,已按 [SceneAction.order] 排序且不可變。
  ///
  /// 此列表是不可變的 (unmodifiable),無法直接修改。若要修改動作,
  /// 需使用 [copyWith] 方法創建新的場景實例。
  final List<SceneAction> actions;

  /// 驗證並排序場景動作列表。
  ///
  /// 此靜態方法執行以下檢查:
  /// 1. 確保 actions 至少有一個動作
  /// 2. 按 [SceneAction.order] 由小到大排序
  /// 3. 檢查同一設備 ID 不重複出現
  ///
  /// 參數:
  /// - [items] 原始動作列表
  /// - [name] 場景名稱,用於錯誤訊息
  ///
  /// 返回已排序且驗證通過的動作列表。
  ///
  /// 拋出:
  /// - [ValidationException] 當 items 為空列表時
  /// - [ConflictException] 當同一設備重複出現時
  static List<SceneAction> _sortedValidated(
    List<SceneAction> items,
    String name,
  ) {
    if (items.isEmpty) {
      throw ValidationException('場景 $name 至少需要一個動作');
    }

    final sorted = List<SceneAction>.from(items)
      ..sort((a, b) => a.order.compareTo(b.order));
    final deviceIds = <String>{};

    for (final action in sorted) {
      if (!deviceIds.add(action.deviceId)) {
        throw const ConflictException('同一設備重複出現在場景中');
      }
    }
    return sorted;
  }

  /// 建立場景的副本,並可選擇性覆蓋特定欄位。
  ///
  /// 參數:
  /// - [id] 新的場景 ID
  /// - [name] 新的場景名稱
  /// - [description] 新的場景描述
  /// - [actions] 新的動作列表
  ///
  /// 返回一個新的 [Scene] 實例。
  ///
  /// 範例:
  /// ```dart
  /// final scene = Scene(
  ///   id: 's1',
  ///   name: '早安',
  ///   actions: [action1, action2],
  /// );
  ///
  /// // 修改描述
  /// final withDesc = scene.copyWith(
  ///   description: '工作日早上 7 點執行',
  /// );
  ///
  /// // 修改動作列表
  /// final withNewActions = scene.copyWith(
  ///   actions: [action1, action2, action3],
  /// );
  /// ```
  Scene copyWith({
    String? id,
    String? name,
    String? description,
    List<SceneAction>? actions,
  }) {
    return Scene(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      actions: actions ?? this.actions,
    );
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, Object.hashAll(actions));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Scene &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        _listsEqual(other.actions, actions);
  }
}

/// 比較兩個 Map 是否相等。
///
/// 此輔助函數用於 [SceneAction.operator ==] 實作中。
///
/// 參數:
/// - [left] 第一個 Map
/// - [right] 第二個 Map
///
/// 返回 true 若兩個 Map 完全相等 (鍵值對完全相同)。
bool _mapsEqual(Map<String, Object?> left, Map<String, Object?> right) {
  if (identical(left, right)) return true;
  if (left.length != right.length) return false;

  for (final entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }

  return true;
}

/// 計算 Map 的雜湊值。
///
/// 此輔助函數用於 [SceneAction.hashCode] 實作中,確保 payload Map 的
/// 雜湊值計算穩定且可重現。透過排序鍵值對並使用 [Object.hashAll] 組合雜湊值。
///
/// 參數:
/// - [map] 要計算雜湊的 Map
///
/// 返回 Map 的穩定雜湊值。
int _hashMap(Map<String, Object?> map) {
  if (map.isEmpty) return 0;
  final entries = map.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
  return Object.hashAll(entries.map((e) => Object.hash(e.key, e.value)));
}

/// 比較兩個 [SceneAction] 列表是否相等。
///
/// 此輔助函數用於 [Scene.operator ==] 實作中。
///
/// 參數:
/// - [left] 第一個列表
/// - [right] 第二個列表
///
/// 返回 true 若兩個列表完全相等 (長度相同且元素順序一致)。
bool _listsEqual(List<SceneAction> left, List<SceneAction> right) {
  if (identical(left, right)) return true;
  if (left.length != right.length) return false;

  for (var i = 0; i < left.length; i++) {
    if (left[i] != right[i]) return false;
  }

  return true;
}
