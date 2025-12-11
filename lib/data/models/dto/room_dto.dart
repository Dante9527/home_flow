/// 房間資料傳輸物件 (DTO)
///
/// 用於 API 資料傳輸的 JSON 序列化,封裝房間資訊及其包含的設備列表
library;

import 'package:json_annotation/json_annotation.dart';

part 'room_dto.g.dart';

/// 房間資料傳輸物件 (DTO)
///
/// 用於 API 資料傳輸的 JSON 序列化類別
/// 欄位名稱使用 snake_case 對應後端 API 格式
///
/// JSON 結構範例:
/// ```json
/// {
///   "id": "room-001",
///   "name": "客廳",
///   "device_ids": ["device-1", "device-2"],
///   "favorite": true,
///   "icon_key": "living_room",
///   "active_count": 2,
///   "offline_count": 0
/// }
/// ```
@JsonSerializable()
class RoomDto {
  /// 房間 ID
  final String id;

  /// 房間名稱
  final String name;

  /// 房間內設備的 ID 列表
  @JsonKey(name: 'device_ids')
  final List<String> deviceIds;

  /// 是否為常用房間
  final bool favorite;

  /// 圖示鍵值
  @JsonKey(name: 'icon_key')
  final String? iconKey;

  /// 啟用中的設備數量
  @JsonKey(name: 'active_count')
  final int activeCount;

  /// 離線的設備數量
  @JsonKey(name: 'offline_count')
  final int offlineCount;

  /// 建立房間 DTO 實例
  ///
  /// 參數:
  /// - [id] 房間 ID
  /// - [name] 房間名稱
  /// - [deviceIds] 設備 ID 列表
  /// - [favorite] 是否為常用房間
  /// - [iconKey] 圖示鍵值（可選）
  /// - [activeCount] 啟用中的設備數量
  /// - [offlineCount] 離線的設備數量
  const RoomDto({
    required this.id,
    required this.name,
    required this.deviceIds,
    required this.favorite,
    this.iconKey,
    required this.activeCount,
    required this.offlineCount,
  });

  /// 從 JSON 建立 DTO
  ///
  /// 參數:
  /// - [json] JSON 資料 Map
  ///
  /// 返回:
  /// - RoomDto 實例
  factory RoomDto.fromJson(Map<String, dynamic> json) =>
      _$RoomDtoFromJson(json);

  /// 轉換為 JSON
  ///
  /// 返回 JSON 格式的 Map
  Map<String, dynamic> toJson() => _$RoomDtoToJson(this);

  @override
  String toString() =>
      'RoomDto{id: $id, name: $name, devices: ${deviceIds.length}}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoomDto &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          _listEquals(deviceIds, other.deviceIds) &&
          favorite == other.favorite &&
          iconKey == other.iconKey &&
          activeCount == other.activeCount &&
          offlineCount == other.offlineCount;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      Object.hashAll(deviceIds) ^
      favorite.hashCode ^
      (iconKey?.hashCode ?? 0) ^
      activeCount.hashCode ^
      offlineCount.hashCode;

  /// 比較兩個列表是否相等
  bool _listEquals(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
