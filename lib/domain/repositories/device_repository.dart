/// 設備資料儲存庫介面
///
/// 定義智慧設備的資料存取抽象層,包含 CRUD 操作及即時更新 Stream
library;

import 'package:home_flow/utils/result.dart';

import '../models/device.dart';

/// 設備資料儲存庫介面,定義設備資料存取與控制的契約
///
/// 所有方法可能拋出:
/// - [ConnectivityException] 當網路或 MQTT 連線失敗時
/// - [NotFoundException] 當指定的設備不存在時
/// - [ValidationException] 當輸入資料無效時
abstract class DeviceRepository {
  /// 取得所有設備清單。
  ///
  /// 從資料來源 (通常是 API) 取得所有設備的最新狀態
  ///
  /// 返回 [Result]:
  /// - Success: 包含所有設備的列表。若無任何設備則為空列表
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當 API 請求失敗時
  ///
  /// 範例:
  /// ```dart
  /// final result = await deviceRepository.getDevices();
  /// result.fold(
  ///   onOk: (devices) => print('共有 ${devices.length} 個設備'),
  ///   onError: (error) => print('取得設備失敗: $error'),
  /// );
  /// ```
  Future<Result<List<Device>>> getDevices();

  /// 根據 ID 取得單一設備。
  ///
  /// 參數:
  /// - [id] 設備的唯一識別碼
  ///
  /// 返回 [Result]:
  /// - Success: 指定 ID 的設備物件
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當 API 請求失敗時
  /// - [NotFoundException] 當設備 ID 不存在時
  ///
  /// 範例:
  /// ```dart
  /// final result = await deviceRepository.getDevice('device-123');
  /// result.when(
  ///   onOk: (device) => print('設備名稱: ${device.name}'),
  ///   onError: (error) {
  ///     if (error is NotFoundException) {
  ///       print('設備不存在: ${error.message}');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Result<Device>> getDevice(String id);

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
  /// 將設備的 [Device.isOn] 狀態反轉 (開 → 關, 關 → 開)
  ///
  /// 參數:
  /// - [id] 要切換的設備 ID
  ///
  /// 返回 [Result]:
  /// - Success: 更新後的設備物件
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當設備離線或操作失敗時
  /// - [NotFoundException] 當設備 ID 不存在時
  ///
  /// 範例:
  /// ```dart
  /// final result = await deviceRepository.toggleDevice('light-1');
  /// result.when(
  ///   onOk: (device) => print('燈光現在${device.isOn ? "開啟" : "關閉"}'),
  ///   onError: (error) => print('切換失敗: $error'),
  /// );
  /// ```
  Future<Result<Device>> toggleDevice(String id);

  /// 更新設備的完整狀態
  ///
  /// 使用提供的設備物件更新資料來源中的對應記錄。通常用於更新設備屬性
  /// (如亮度、溫度設定) 或整合 MQTT 接收的遙測資料
  ///
  /// 參數:
  /// - [device] 包含最新狀態的設備物件
  ///
  /// 返回 [Result]:
  /// - Success: 更新後的設備物件 (可能包含伺服器端的額外修改)
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當更新操作失敗時
  /// - [NotFoundException] 當設備不存在時
  /// - [ValidationException] 當設備資料驗證失敗時
  ///
  /// 範例:
  /// ```dart
  /// // 更新設備亮度
  /// final updatedDevice = device.updateProperty('brightness', 80);
  /// final result = await deviceRepository.updateDevice(updatedDevice);
  /// result.when(
  ///   onOk: (device) => print('設備已更新'),
  ///   onError: (error) => print('更新失敗: $error'),
  /// );
  /// ```
  Future<Result<Device>> updateDevice(Device device);

  /// 刪除設備
  ///
  /// 從系統中移除指定的設備
  ///
  /// 參數:
  /// - [id] 設備的唯一識別碼
  ///
  /// 返回 [Result]:
  /// - Success: 刪除成功
  /// - Failure: 包含錯誤原因
  ///
  /// 失敗情況:
  /// - [ConnectivityException] 當 API 請求失敗時
  /// - [NotFoundException] 當設備 ID 不存在時
  /// - [ValidationException] 當設備 ID 無效時
  ///
  /// 範例:
  /// ```dart
  /// final result = await deviceRepository.deleteDevice('device-123');
  /// result.when(
  ///   onOk: (_) => print('設備已刪除'),
  ///   onError: (error) => print('刪除失敗: $error'),
  /// );
  /// ```
  Future<Result<void>> deleteDevice(String id);
}
