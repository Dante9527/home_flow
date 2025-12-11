/// 房間資料儲存庫介面
///
/// 定義房間資料的存取抽象層,支援查詢及即時更新 Stream。
library;

import 'package:home_flow/utils/result.dart';

import '../models/room.dart';

/// 房間資料儲存庫介面,定義房間資料存取的契約
///
/// 所有方法可能拋出:
/// - [ConflictException] 當嘗試建立的房間 ID 重複時
/// - [ConnectivityException] 當網路連線失敗或 API 無法回應時
/// - [NotFoundException] 當指定的房間不存在時
/// - [ValidationException] 當房間資料格式驗證不通過時
abstract class RoomRepository {
  /// 取得所有房間清單
  ///
  /// 從資料來源取得所有房間及其關聯的設備 ID 列表。房間資料通常包含
  /// 統計資訊 (如啟用設備數、離線設備數) 供 UI 顯示
  ///
  /// 返回 [Result]:
  /// - Success: 包含所有房間的列表。若無任何房間則為空列表
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final result = await roomRepository.getRooms();
  /// result.fold(
  ///   onOk: (rooms) {
  ///     for (final room in rooms) {
  ///       print('${room.name}: ${room.activeCount} 個設備運作中');
  ///     }
  ///   },
  ///   onError: (error) => print('取得房間失敗: $error'),
  /// );
  /// ```
  Future<Result<List<Room>>> getRooms();

  /// 監聽房間清單的即時更新串流
  ///
  /// 返回一個 [Stream],當房間資料 (包含設備列表或統計資訊) 更新時發送事件
  /// 通常在背景設備狀態改變時,房間的統計資訊會相應更新
  ///
  /// Stream 發送的每個事件是完整的房間列表,而非單一房間
  ///
  /// 拋出:
  /// - [ConnectivityException] 當 MQTT 或 API 連線失敗時
  ///
  /// 範例:
  /// ```dart
  /// // 在 Riverpod Provider 中監聽
  /// final roomsStreamProvider = StreamProvider<List<Room>>((ref) {
  ///   final repository = ref.watch(roomRepositoryProvider);
  ///   return repository.watchRooms();
  /// });
  ///
  /// // 在 Widget 中使用
  /// final roomsAsync = ref.watch(roomsStreamProvider);
  /// roomsAsync.when(
  ///   data: (rooms) => RoomList(rooms: rooms),
  ///   loading: () => CircularProgressIndicator(),
  ///   error: (err, stack) => ErrorWidget(err),
  /// );
  /// ```
  Stream<List<Room>> watchRooms();

  /// 取得單一房間
  ///
  /// 根據房間 ID 查詢指定房間的完整資訊,包含設備列表及統計資訊
  ///
  /// 參數:
  /// - [id] 房間唯一識別碼
  ///
  /// 返回 [Result]:
  /// - Success: 指定 ID 的房間物件
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當 API 請求失敗時
  /// - [NotFoundException] 當房間不存在時
  ///
  /// 範例:
  /// ```dart
  /// final result = await roomRepository.getRoom('room-001');
  /// result.when(
  ///   onOk: (room) => print('${room.name}: ${room.deviceIds.length} 個設備'),
  ///   onError: (error) => print('取得房間失敗: $error'),
  /// );
  /// ```
  Future<Result<Room>> getRoom(String id);

  /// 新增房間
  ///
  /// 建立新的房間並同步到伺服器。房間名稱不可為空,ID 由伺服器生成。
  ///
  /// 參數:
  /// - [room] 要新增的房間物件 (ID 可為空,由後端生成)
  ///
  /// 返回 [Result]:
  /// - Success: 新建立的房間物件 (包含伺服器生成的 ID)
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConflictException] 當房間 ID 已存在時 (如果手動指定 ID)
  /// - [ConnectivityException] 當 API 請求失敗時
  /// - [ValidationException] 當房間名稱為空或驗證失敗時
  ///
  /// 範例:
  /// ```dart
  /// final newRoom = Room(
  ///   id: '', // 由後端生成
  ///   name: '主臥室',
  ///   deviceIds: [],
  /// );
  /// final result = await roomRepository.addRoom(newRoom);
  /// result.when(
  ///   onOk: (created) => print('房間已建立: ${created.id}'),
  ///   onError: (error) => print('建立失敗: $error'),
  /// );
  /// ```
  Future<Result<Room>> addRoom(Room room);

  /// 更新房間資訊
  ///
  /// 更新指定房間的名稱、圖示、常用標記等資訊。設備列表的變更
  /// 應透過 Device 相關 API 處理,而非直接修改房間的 deviceIds
  ///
  /// 參數:
  /// - [room] 要更新的房間物件 (必須包含有效的 ID)
  ///
  /// 返回 [Result]:
  /// - Success: 更新後的房間物件
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當 API 請求失敗時
  /// - [NotFoundException] 當房間不存在時
  /// - [ValidationException] 當房間名稱為空或驗證失敗時
  ///
  /// 範例:
  /// ```dart
  /// final updatedRoom = room.copyWith(
  ///   name: '主臥室 (已升級)',
  ///   favorite: true,
  /// );
  /// final result = await roomRepository.updateRoom(updatedRoom);
  /// result.when(
  ///   onOk: (room) => print('房間已更新'),
  ///   onError: (error) => print('更新失敗: $error'),
  /// );
  /// ```
  Future<Result<Room>> updateRoom(Room room);

  /// 刪除房間
  ///
  /// 從系統中移除指定房間。注意:刪除房間不會自動刪除其內的設備,
  /// 設備將變為未分配狀態 (room_id = null)
  ///
  /// 參數:
  /// - [id] 要刪除的房間 ID
  ///
  /// 返回 [Result]:
  /// - Success: 刪除成功
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當 API 請求失敗時
  /// - [NotFoundException] 當房間不存在時
  ///
  /// 範例:
  /// ```dart
  /// final result = await roomRepository.deleteRoom('room-001');
  /// result.when(
  ///   onOk: (_) => print('房間已刪除'),
  ///   onError: (error) => print('刪除失敗: $error'),
  /// );
  /// ```
  Future<Result<void>> deleteRoom(String id);
}
