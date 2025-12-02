/// 房間領域模型
///
/// 定義智慧家庭空間區域及其包含的設備列表、統計資訊。
///
library;

import 'package:meta/meta.dart';

import '../exceptions/domain_exception.dart';

/// 房間領域模型,表示智慧家庭系統中的空間區域及其包含的設備。
///
/// 此類別使用 [@immutable] 標記為不可變類別,所有狀態變更都透過 [copyWith]
/// 創建新實例。房間模型主要功能:
/// - 管理設備 ID 列表 ([deviceIds])
/// - 維護設備統計資訊 (啟用數、離線數)
/// - 支援常用標籤 ([favorite]) 和自訂圖示 ([iconKey])
///
/// 建構時會自動驗證:
/// - ID 和名稱不可為空字串
/// - [deviceIds] 不可包含重複的 ID
///
/// 範例:
/// ```dart
/// // 建立一個房間
/// final livingRoom = Room(
///   id: 'room-1',
///   name: '客廳',
///   deviceIds: ['light-1', 'thermostat-1'],
///   favorite: true,
///   activeCount: 2,
///   offlineCount: 0,
/// );
///
/// // 新增設備
/// final updated = livingRoom.addDevice('camera-1');
/// print(updated.deviceIds.length); // 3
///
/// // 查看摘要
/// print(livingRoom.summary); // "on:2 offline:0 total:2"
/// ```
@immutable
class Room {
  /// 建立房間實例。
  ///
  /// 參數:
  /// - [id] 房間唯一識別碼,不可為空字串
  /// - [name] 房間名稱,不可為空字串
  /// - [deviceIds] 設備 ID 列表,不可包含重複 ID,預設為空列表
  /// - [favorite] 是否為常用房間,預設為 false
  /// - [iconKey] 圖示鍵值,用於 UI 顯示自訂圖示,可選
  /// - [activeCount] 啟用 (isOn = true) 的設備數,預設為 0
  /// - [offlineCount] 離線的設備數,預設為 0
  ///
  /// 拋出:
  /// - [AssertionError] 當 id 或 name 為空字串時
  /// - [ConflictException] 當 deviceIds 包含重複 ID 時
  ///
  /// 範例:
  /// ```dart
  /// final bedroom = Room(
  ///   id: 'bedroom',
  ///   name: '主臥室',
  ///   deviceIds: ['light-2', 'plug-1'],
  ///   favorite: true,
  ///   iconKey: 'bed',
  ///   activeCount: 1,
  ///   offlineCount: 0,
  /// );
  /// ```
  Room({
    required this.id,
    required this.name,
    this.deviceIds = const [],
    this.favorite = false,
    this.iconKey,
    this.activeCount = 0,
    this.offlineCount = 0,
  }) : assert(id != '' && name != '', 'id 與 name 不可為空') {
    _validateDeviceIds(deviceIds);
  }

  /// 房間的唯一識別碼。
  final String id;

  /// 房間的顯示名稱。
  final String name;

  /// 房間內設備的 ID 列表。
  final List<String> deviceIds;

  /// 是否為常用房間,用於 UI 快速存取。
  final bool favorite;

  /// 圖示鍵值,對應 UI 圖示集的鍵名,如 'living_room', 'bedroom'。
  final String? iconKey;

  /// 啟用中 (isOn = true) 的設備數量。
  final int activeCount;

  /// 離線的設備數量。
  final int offlineCount;

  /// 新增設備到房間。
  ///
  /// 此方法會檢查設備 ID 是否已存在,避免重複新增。若設備 ID 已存在,
  /// 則拋出 [ConflictException]。
  ///
  /// 參數:
  /// - [deviceId] 要新增的設備 ID
  ///
  /// 返回一個新的 [Room] 實例,包含更新後的設備列表。
  ///
  /// 拋出:
  /// - [ConflictException] 當設備 ID 已存在於房間中時
  ///
  /// 範例:
  /// ```dart
  /// final room = Room(id: 'r1', name: '客廳', deviceIds: ['light-1']);
  /// final updated = room.addDevice('plug-1');
  /// print(updated.deviceIds); // ['light-1', 'plug-1']
  ///
  /// // 重複新增會拋出例外
  /// try {
  ///   room.addDevice('light-1'); // 已存在
  /// } catch (e) {
  ///   print(e); // ConflictException: 重複的設備 ID
  /// }
  /// ```
  Room addDevice(String deviceId) {
    if (deviceIds.contains(deviceId)) {
      throw const ConflictException('重複的設備 ID');
    }

    final updated = List<String>.from(deviceIds)..add(deviceId);

    return copyWith(deviceIds: updated);
  }

  /// 從房間移除設備。
  ///
  /// 此方法從設備列表中移除指定的設備 ID。若設備 ID 不存在,
  /// 則靜默完成,不會拋出例外。
  ///
  /// 參數:
  /// - [deviceId] 要移除的設備 ID
  ///
  /// 返回一個新的 [Room] 實例,包含更新後的設備列表。
  ///
  /// 範例:
  /// ```dart
  /// final room = Room(id: 'r1', name: '客廳', deviceIds: ['light-1', 'plug-1']);
  /// final updated = room.removeDevice('plug-1');
  /// print(updated.deviceIds); // ['light-1']
  ///
  /// // 移除不存在的設備 ID 不會報錯
  /// final same = room.removeDevice('不存在的ID');
  /// ```
  Room removeDevice(String deviceId) {
    final updated = List<String>.from(deviceIds)..remove(deviceId);

    return copyWith(deviceIds: updated);
  }

  /// 房間設備狀態摘要字串。
  ///
  /// 返回格式為 "on:{activeCount} offline:{offlineCount} total:{總數}",
  /// 方便在 UI 中快速顯示房間狀態。
  ///
  /// 範例:
  /// ```dart
  /// final room = Room(
  ///   id: 'r1',
  ///   name: '客廳',
  ///   deviceIds: ['1', '2', '3'],
  ///   activeCount: 2,
  ///   offlineCount: 1,
  /// );
  /// print(room.summary); // "on:2 offline:1 total:3"
  /// ```
  String get summary =>
      'on:$activeCount offline:$offlineCount total:${deviceIds.length}';

  /// 建立房間的副本,並可選擇性覆蓋特定欄位。
  ///
  /// 此方法是不可變類別的標準模式,用於創建部分修改的新實例。
  /// 所有參數都是可選的,未提供的參數會使用當前實例的值。
  ///
  /// 參數:
  /// - [id] 新的房間 ID
  /// - [name] 新的房間名稱
  /// - [deviceIds] 新的設備 ID 列表
  /// - [favorite] 新的常用標籤
  /// - [iconKey] 新的圖示鍵值
  /// - [activeCount] 新的啟用設備數
  /// - [offlineCount] 新的離線設備數
  ///
  /// 返回一個新的 [Room] 實例。
  ///
  /// 範例:
  /// ```dart
  /// final room = Room(id: 'r1', name: '客廳', activeCount: 0);
  ///
  /// // 只更新啟用數
  /// final updated = room.copyWith(activeCount: 2);
  ///
  /// // 更新多個欄位
  /// final starred = room.copyWith(
  ///   favorite: true,
  ///   iconKey: 'star',
  /// );
  /// ```
  Room copyWith({
    String? id,
    String? name,
    List<String>? deviceIds,
    bool? favorite,
    String? iconKey,
    int? activeCount,
    int? offlineCount,
  }) {
    return Room(
      id: id ?? this.id,
      name: name ?? this.name,
      deviceIds: deviceIds ?? this.deviceIds,
      favorite: favorite ?? this.favorite,
      iconKey: iconKey ?? this.iconKey,
      activeCount: activeCount ?? this.activeCount,
      offlineCount: offlineCount ?? this.offlineCount,
    );
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    favorite,
    iconKey,
    activeCount,
    offlineCount,
    Object.hashAll(deviceIds),
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Room &&
        other.id == id &&
        other.name == name &&
        _listsEqual(other.deviceIds, deviceIds) &&
        other.favorite == favorite &&
        other.iconKey == iconKey &&
        other.activeCount == activeCount &&
        other.offlineCount == offlineCount;
  }

  @override
  String toString() => 'Room($id, ${deviceIds.length} devices)';

  /// 驗證設備 ID 列表是否包含重複項。
  ///
  /// 透過將列表轉換為 Set 並比較長度,檢測是否有重複的設備 ID。
  ///
  /// 參數:
  /// - [ids] 要驗證的設備 ID 列表
  ///
  /// 拋出:
  /// - [ConflictException] 當列表包含重複的設備 ID 時
  void _validateDeviceIds(List<String> ids) {
    final set = ids.toSet();

    if (set.length != ids.length) {
      throw const ConflictException('deviceIds 不可重複');
    }
  }

  /// 比較兩個字串列表是否相等。
  ///
  /// 此方法用於 [operator ==] 實作中,逐一比較兩個列表的元素。
  ///
  /// 參數:
  /// - [left] 第一個列表
  /// - [right] 第二個列表
  ///
  /// 返回 true 若兩個列表完全相等 (長度相同且元素順序一致)。
  bool _listsEqual(List<String> left, List<String> right) {
    if (identical(left, right)) return true;
    if (left.length != right.length) return false;

    for (var i = 0; i < left.length; i++) {
      if (left[i] != right[i]) return false;
    }

    return true;
  }
}
