/// ID 驗證工具
///
/// 提供通用的 ID 參數驗證函數，用於 API 端點和 MQTT 主題的路徑構建。
library;

/// 驗證 ID 參數不為空
///
/// 確保傳入的 ID 字串不為空，用於路徑或主題構建前的參數驗證。
///
/// 參數:
/// - [id] 要驗證的 ID 字串
/// - [paramName] 參數名稱，用於錯誤訊息
///
/// 拋出:
/// - [ArgumentError] 如果 id 為空字串
///
/// 範例:
/// ```dart
/// validateId(deviceId, 'deviceId');
/// // 如果 deviceId 為空，會拋出 ArgumentError('deviceId cannot be empty')
/// ```
void validateId(String id, String paramName) {
  if (id.isEmpty) {
    throw ArgumentError('$paramName cannot be empty');
  }
}
