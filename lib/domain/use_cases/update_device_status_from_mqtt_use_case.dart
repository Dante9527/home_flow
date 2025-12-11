/// 從 MQTT 更新設備狀態用例
///
/// 封裝處理 MQTT 遙測資料並更新設備狀態的業務邏輯
///
library;

import 'package:home_flow/utils/result.dart';

import '../exceptions/domain_exception.dart';
import '../models/device.dart';
import '../repositories/device_repository.dart';

/// 將 MQTT 遙測資料合併到設備狀態並更新的業務邏輯用例。
///
/// 此 Use Case 處理即時的 MQTT 訊息更新流程:
/// 1. 取得設備當前狀態
/// 2. 使用 [Device.mergeTelemetry] 合併 MQTT payload
/// 3. 驗證合併後的資料 (自動驗證屬性範圍)
/// 4. 更新設備狀態到資料來源
///
/// 這是 MQTT 即時更新的核心邏輯,通常由 Repository 層在接收到 MQTT 訊息時呼叫。
class UpdateDeviceStatusFromMqttUseCase {
  /// 建立 [UpdateDeviceStatusFromMqttUseCase] 實例。
  ///
  /// 參數:
  /// - [_repository] 設備資料儲存庫,用於存取與更新設備資料
  UpdateDeviceStatusFromMqttUseCase(this._repository);

  final DeviceRepository _repository;

  /// 執行 MQTT 遙測資料合併與更新。
  ///
  /// 此方法會智能合併 payload 到設備的現有屬性中,payload 中的鍵值會覆蓋
  /// 設備當前對應的屬性,未提供的鍵值則保持不變。
  ///
  /// 合併過程會自動驗證屬性值的有效性 (如亮度範圍 0-100, 溫度範圍 10-35)。
  ///
  /// 參數:
  /// - [deviceId] 要更新的設備 ID
  /// - [payload] MQTT 訊息中的遙測資料,通常包含狀態或屬性更新
  ///
  /// Payload 結構範例:
  /// ```json
  /// {
  ///   "isOn": true,
  ///   "brightness": 75,
  ///   "connectionStatus": "online"
  /// }
  /// ```
  ///
  /// 返回 [Result<Device>]:
  /// - Success: 包含更新後的完整設備物件
  /// - Failure: 包含錯誤原因 ([DomainException] 子類別)
  ///
  /// 可能的錯誤:
  /// - [NotFoundException] 設備不存在
  /// - [ValidationException] payload 包含無效的屬性值 (如亮度超出範圍)
  /// - [ConnectivityException] 更新操作失敗
  ///
  /// 範例:
  /// ```dart
  /// // 在 Repository 的 MQTT 訂閱中使用
  /// mqttService.messages.listen((message) {
  ///   if (message.topic.startsWith('devices/')) {
  ///     final deviceId = extractDeviceId(message.topic);
  ///     final payload = jsonDecode(message.payload);
  ///
  ///     final result = await updateUseCase.execute(deviceId, payload);
  ///     result.fold(
  ///       onOk: (device) => _deviceStreamController.add(device),
  ///       onError: (error) => logger.error('MQTT 更新失敗: $error'),
  ///     );
  ///   }
  /// });
  /// ```
  Future<Result<Device>> execute(
    String deviceId,
    Map<String, Object?> payload,
  ) async {
    try {
      final deviceResult = await _repository.getDevice(deviceId);
      return await deviceResult.flatMapAsync((device) async {
        final merged = device.mergeTelemetry(payload);
        return _repository.updateDevice(merged);
      });
    } on DomainException catch (e) {
      return Result.error(e);
    } on Exception catch (e) {
      return Result.error(ValidationException('更新設備狀態失敗', cause: e));
    }
  }
}
