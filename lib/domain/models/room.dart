/// 房間領域模型
///
/// 定義智慧家庭空間區域及其包含的設備列表、統計資訊
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../exceptions/domain_exception.dart';

part 'room.freezed.dart';

/// 房間領域模型,表示智慧家庭系統中的空間區域及其包含的設備
///
/// 房間模型主要功能:
/// - 管理設備 ID 列表 ([deviceIds])
/// - 維護設備統計資訊 (啟用數、離線數)
/// - 支援常用標籤 ([favorite]) 和自訂圖示 ([iconKey])
///
/// 範例:
/// ```dart
/// // 建立一個房間
/// const livingRoom = Room(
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
/// print(livingRoom.summary); // "on:2 offline:0 total:3"
/// ```
@freezed
abstract class Room with _$Room {
  /// 用於自訂方法的私有建構子
  const Room._();

  /// 建立房間實例。
  ///
  /// 參數:
  /// - [id] 房間唯一識別碼
  /// - [name] 房間名稱 (不可為空字串)
  /// - [deviceIds] 設備 ID 列表,不可包含重複 ID,預設為空列表
  /// - [favorite] 是否為常用房間,預設為 false
  /// - [iconKey] 圖示鍵值,用於 UI 顯示自訂圖示,可選
  /// - [activeCount] 啟用 (isOn = true) 的設備數,預設為 0
  /// - [offlineCount] 離線的設備數,預設為 0
  ///
  /// 注意: 此建構子會檢查 name 不為空字串,但不檢查空白字元。
  /// 若需要更嚴格的驗證（如排除僅空白的名稱）,請在 Repository 層進行額外檢查。
  ///
  /// 範例:
  /// ```dart
  /// const bedroom = Room(
  ///   id: 'bedroom',
  ///   name: '主臥室',
  ///   deviceIds: ['light-2', 'plug-1'],
  ///   favorite: true,
  ///   iconKey: 'bed',
  ///   activeCount: 1,
  ///   offlineCount: 0,
  /// );
  /// ```
  @Assert('id != ""', 'id 不可為空')
  @Assert('name != ""', 'name 不可為空')
  const factory Room({
    required String id,
    required String name,
    @Default([]) List<String> deviceIds,
    @Default(false) bool favorite,
    String? iconKey,
    @Default(0) int activeCount,
    @Default(0) int offlineCount,
  }) = _Room;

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
  /// const room = Room(id: 'r1', name: '客廳', deviceIds: ['light-1']);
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
  /// const room = Room(id: 'r1', name: '客廳', deviceIds: ['light-1', 'plug-1']);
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
  /// const room = Room(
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
}
