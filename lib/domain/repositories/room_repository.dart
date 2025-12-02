/// 房間資料儲存庫介面
///
/// 定義房間資料的存取抽象層,支援查詢及即時更新 Stream。
///
library;

import '../models/room.dart';

/// 房間資料儲存庫介面,定義房間資料存取的契約。
///
/// 此介面遵循 Repository Pattern,管理房間及其包含的設備列表。
/// 實際實作位於 Data 層,通常會整合 API 與 MQTT 更新。
///
/// 所有方法可能拋出:
/// - [ConnectivityException] 當網路連線失敗時
abstract class RoomRepository {
  /// 取得所有房間清單。
  ///
  /// 從資料來源取得所有房間及其關聯的設備 ID 列表。房間資料通常包含
  /// 統計資訊 (如啟用設備數、離線設備數) 供 UI 顯示。
  ///
  /// 返回包含所有房間的列表。若無任何房間則返回空列表。
  ///
  /// 拋出:
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final rooms = await roomRepository.getRooms();
  /// for (final room in rooms) {
  ///   print('${room.name}: ${room.activeCount} 個設備運作中');
  /// }
  /// ```
  Future<List<Room>> getRooms();

  /// 監聽房間清單的即時更新串流。
  ///
  /// 返回一個 [Stream],當房間資料 (包含設備列表或統計資訊) 更新時發送事件。
  /// 通常在背景設備狀態改變時,房間的統計資訊會相應更新。
  ///
  /// Stream 發送的每個事件是完整的房間列表,而非單一房間。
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
}
