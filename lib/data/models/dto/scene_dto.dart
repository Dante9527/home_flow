/// 場景相關資料傳輸物件 (DTO)
///
/// 包含場景與場景動作的 JSON 序列化,用於 API 資料傳輸與本地儲存
library;

import 'package:json_annotation/json_annotation.dart';

part 'scene_dto.g.dart';

/// 場景動作資料傳輸物件 (DTO)
///
/// 用於 API 資料傳輸的 JSON 序列化類別
/// 表示場景中對單一設備執行的操作
///
/// 範例:
/// ```json
/// {
///   "device_id": "light-1",
///   "command": "toggle",
///   "payload": {},
///   "order": 0,
///   "delay_ms": 0
/// }
/// ```
@JsonSerializable()
class SceneActionDto {
  /// 目標設備 ID
  @JsonKey(name: 'device_id')
  final String deviceId;

  /// 指令類型 (toggle, setLevel, setMode)
  final String command;

  /// 指令參數 Map
  final Map<String, dynamic> payload;

  /// 執行順序
  final int order;

  /// 執行後延遲的毫秒數
  @JsonKey(name: 'delay_ms')
  final int delayMs;

  /// 建立場景動作 DTO 實例
  ///
  /// 參數:
  /// - [deviceId] 目標設備 ID
  /// - [command] 指令類型字串
  /// - [payload] 指令參數 Map
  /// - [order] 執行順序
  /// - [delayMs] 延遲毫秒數
  const SceneActionDto({
    required this.deviceId,
    required this.command,
    required this.payload,
    required this.order,
    required this.delayMs,
  });

  /// 從 JSON 建立 DTO
  factory SceneActionDto.fromJson(Map<String, dynamic> json) =>
      _$SceneActionDtoFromJson(json);

  /// 轉換為 JSON
  Map<String, dynamic> toJson() => _$SceneActionDtoToJson(this);

  @override
  String toString() =>
      'SceneActionDto{deviceId: $deviceId, command: $command, order: $order}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SceneActionDto &&
          runtimeType == other.runtimeType &&
          deviceId == other.deviceId &&
          command == other.command &&
          _mapEquals(payload, other.payload) &&
          order == other.order &&
          delayMs == other.delayMs;

  @override
  int get hashCode =>
      deviceId.hashCode ^
      command.hashCode ^
      _hashMap(payload) ^
      order.hashCode ^
      delayMs.hashCode;

  /// 比較兩個 Map 是否相等
  bool _mapEquals(Map<String, dynamic> a, Map<String, dynamic> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  /// 計算 Map 的雜湊值
  int _hashMap(Map<String, dynamic> map) {
    if (map.isEmpty) return 0;
    final entries = map.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return Object.hashAll(entries.map((e) => Object.hash(e.key, e.value)));
  }
}

/// 場景資料傳輸物件 (DTO)
///
/// 用於 API 資料傳輸的 JSON 序列化類別
/// 表示包含一組有序設備操作的場景
///
/// JSON 結構範例:
/// ```json
/// {
///   "id": "scene-morning",
///   "name": "早安模式",
///   "description": "每天早上 7 點執行",
///   "actions": [
///     {
///       "device_id": "light-1",
///       "command": "toggle",
///       "payload": {},
///       "order": 0,
///       "delay_ms": 0
///     }
///   ]
/// }
/// ```
@JsonSerializable(explicitToJson: true)
class SceneDto {
  /// 場景 ID
  final String id;

  /// 場景名稱
  final String name;

  /// 場景描述（可選）
  final String? description;

  /// 場景包含的動作列表
  final List<SceneActionDto> actions;

  /// 建立場景 DTO 實例
  ///
  /// 參數:
  /// - [id] 場景 ID
  /// - [name] 場景名稱
  /// - [description] 場景描述（可選）
  /// - [actions] 動作列表
  const SceneDto({
    required this.id,
    required this.name,
    this.description,
    required this.actions,
  });

  /// 從 JSON 建立 DTO
  factory SceneDto.fromJson(Map<String, dynamic> json) =>
      _$SceneDtoFromJson(json);

  /// 轉換為 JSON
  Map<String, dynamic> toJson() => _$SceneDtoToJson(this);

  @override
  String toString() =>
      'SceneDto{id: $id, name: $name, actions: ${actions.length}}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SceneDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          description == other.description &&
          _listEquals(actions, other.actions);

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      (description?.hashCode ?? 0) ^
      Object.hashAll(actions);

  /// 比較兩個 SceneActionDto 列表是否相等
  bool _listEquals(List<SceneActionDto> a, List<SceneActionDto> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
