/// 設備資料儲存庫介面
///
/// 定義智慧設備的資料存取抽象層,包含 CRUD 操作及即時更新 Stream。
///
library;

import '../models/device.dart';

/// 設備資料儲存庫介面,定義設備資料存取與控制的契約。
///
/// 此介面遵循 Repository Pattern,將資料來源的實作細節 (API、MQTT、本地快取)
/// 從領域邏輯中解耦。實際實作位於 Data 層。
///
/// 所有方法可能拋出:
/// - [NotFoundException] 當指定的設備不存在時
/// - [ConnectivityException] 當網路或 MQTT 連線失敗時
/// - [ValidationException] 當輸入資料無效時
abstract class DeviceRepository {
  /// 取得所有設備清單。
  ///
  /// 從資料來源 (通常是 API) 取得所有設備的最新狀態。
  ///
  /// 返回包含所有設備的列表。若無任何設備則返回空列表。
  ///
  /// 拋出:
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final devices = await deviceRepository.getDevices();
  /// print('共有 ${devices.length} 個設備');
  /// ```
  Future<List<Device>> getDevices();

  /// 根據 ID 取得單一設備。
  ///
  /// 參數:
  /// - [id] 設備的唯一識別碼
  ///
  /// 返回指定 ID 的設備物件。
  ///
  /// 拋出:
  /// - [NotFoundException] 當設備 ID 不存在時
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// try {
  ///   final device = await deviceRepository.getDevice('device-123');
  ///   print('設備名稱: ${device.name}');
  /// } on NotFoundException catch (e) {
  ///   print('設備不存在: ${e.message}');
  /// }
  /// ```
  Future<Device> getDevice(String id);

  /// 監聽設備狀態更新的即時串流。
  ///
  /// 返回一個 [Stream],當任何設備的狀態透過 MQTT 更新時發送事件。
  /// 此串流會持續運作直到被取消訂閱。
  ///
  /// Stream 發送的每個事件代表一個設備的最新狀態。
  ///
  /// 拋出:
  /// - [ConnectivityException] 當 MQTT 連線失敗時
  ///
  /// 範例:
  /// ```dart
  /// // 在 Riverpod Provider 中監聽
  /// final deviceUpdatesProvider = StreamProvider<Device>((ref) {
  ///   final repository = ref.watch(deviceRepositoryProvider);
  ///   return repository.watchDeviceUpdates();
  /// });
  ///
  /// // 在 ViewModel 中使用
  /// ref.listen(deviceUpdatesProvider, (_, asyncDevice) {
  ///   asyncDevice.whenData((device) {
  ///     // 更新本地設備列表
  ///     _updateDeviceInList(device);
  ///   });
  /// });
  /// ```
  Stream<Device> watchDeviceUpdates();

  /// 切換設備的開關狀態。
  ///
  /// 將設備的 [Device.isOn] 狀態反轉 (開 → 關, 關 → 開)。
  ///
  /// 參數:
  /// - [id] 要切換的設備 ID
  ///
  /// 返回更新後的設備物件。
  ///
  /// 拋出:
  /// - [NotFoundException] 當設備 ID 不存在時
  /// - [ConnectivityException] 當設備離線或操作失敗時
  ///
  /// 範例:
  /// ```dart
  /// final updatedDevice = await deviceRepository.toggleDevice('light-1');
  /// print('燈光現在${updatedDevice.isOn ? "開啟" : "關閉"}');
  /// ```
  Future<Device> toggleDevice(String id);

  /// 更新設備的完整狀態。
  ///
  /// 使用提供的設備物件更新資料來源中的對應記錄。通常用於更新設備屬性
  /// (如亮度、溫度設定) 或整合 MQTT 接收的遙測資料。
  ///
  /// 參數:
  /// - [device] 包含最新狀態的設備物件
  ///
  /// 返回更新後的設備物件 (可能包含伺服器端的額外修改)。
  ///
  /// 拋出:
  /// - [NotFoundException] 當設備不存在時
  /// - [ValidationException] 當設備資料驗證失敗時
  /// - [ConnectivityException] 當更新操作失敗時
  ///
  /// 範例:
  /// ```dart
  /// // 更新設備亮度
  /// final updatedDevice = device.updateProperty('brightness', 80);
  /// final result = await deviceRepository.updateDevice(updatedDevice);
  /// ```
  Future<Device> updateDevice(Device device);
}
