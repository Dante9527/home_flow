/// 領域層異常定義
///
/// 定義業務邏輯層的所有自訂異常類別,包含驗證錯誤、資源未找到、衝突、連線異常等。
///
library;

/// 基礎領域例外類型,所有 Domain 層錯誤皆繼承此類。
///
/// 使用 sealed class 確保所有領域例外都能被窮舉處理。此類提供統一的錯誤訊息、
/// 根本原因追蹤與堆疊追蹤功能,便於除錯與錯誤報告。
///
/// 所有子類別都是 final class,確保類型層級不會無限擴展。
///
/// 參數:
/// - [message] 人類可讀的錯誤訊息,描述發生了什麼問題
/// - [cause] 可選的原始錯誤物件,用於追蹤錯誤鏈
/// - [stackTrace] 可選的堆疊追蹤,用於除錯
///
/// 範例:
/// ```dart
/// // 在具體業務邏輯中使用子類別
/// throw ValidationException('設備名稱不可為空');
///
/// // 使用 sealed class 進行窮舉處理
/// try {
///   await deviceRepository.getDevice('123');
/// } catch (e) {
///   switch (e) {
///     case NotFoundException():
///       print('設備不存在');
///     case ConnectivityException():
///       print('連線失敗');
///     case ValidationException():
///       print('驗證失敗');
///     case ConflictException():
///       print('資料衝突');
///     case DomainException():
///       print('其他領域錯誤: ${e.message}');
///   }
/// }
/// ```
sealed class DomainException implements Exception {
  const DomainException(this.message, {this.cause, this.stackTrace});

  /// 人類可讀的錯誤訊息。
  final String message;

  /// 原始錯誤物件,用於追蹤錯誤鏈。
  final Object? cause;

  /// 堆疊追蹤,用於除錯。
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType: $message';
}

/// 認證失敗例外,當使用者認證或授權失敗時拋出 (401, 403)。
///
/// 用於表示各種認證與授權問題,例如:
/// - 登入憑證無效 (帳號或密碼錯誤)
/// - Token 無效或已過期
/// - Refresh Token 無效
/// - 權限不足,無法存取資源
/// - 未登入嘗試存取需要認證的資源
///
/// 參數:
/// - [message] 描述認證失敗原因的錯誤訊息
/// - [cause] 可選的原始錯誤
/// - [stackTrace] 可選的堆疊追蹤
///
/// 拋出時機:
/// - AuthRepository 的 `login()` 登入失敗時
/// - AuthRepository 的 `refreshTokens()` Token 刷新失敗時
/// - API 返回 401 Unauthorized 時
/// - API 返回 403 Forbidden 時
/// - TokenStorageService 發現 Token 不存在時嘗試存取保護資源
///
/// 範例:
/// ```dart
/// // 在 AuthRepository 實作中處理登入失敗
/// try {
///   final response = await api.post('/auth/login', data: credentials);
/// } catch (e) {
///   if (e is DioException && e.response?.statusCode == 401) {
///     throw const AuthenticationException('帳號或密碼錯誤');
///   }
/// }
///
/// // 在 AuthInterceptor 中處理 Token 刷新失敗
/// try {
///   final newTokens = await authRepo.refreshTokens();
/// } on AuthenticationException {
///   // Token 無效,清除認證資料並導向登入頁
///   await authRepo.clearAuthData();
///   rethrow;
/// }
///
/// // 在 Use Case 中檢查認證狀態
/// final user = await authRepo.getCurrentUser();
/// if (user == null) {
///   throw const AuthenticationException('請先登入以存取此功能');
/// }
/// ```
final class AuthenticationException extends DomainException {
  const AuthenticationException([
    super.message = '認證失敗',
    Object? cause,
    StackTrace? stackTrace,
  ]) : super(cause: cause, stackTrace: stackTrace);
}

/// 資料衝突錯誤,當操作違反唯一性約束或狀態不一致時拋出。
///
/// 用於表示資料操作產生衝突,例如:
/// - 嘗試新增已存在的資源 (ID 重複)
/// - 同一房間內設備 ID 重複
/// - 同一場景內同一設備出現多次
/// - 狀態不一致導致操作無法執行
///
/// 參數:
/// - [message] 描述衝突原因的錯誤訊息
/// - [cause] 可選的原始錯誤
/// - [stackTrace] 可選的堆疊追蹤
///
/// 拋出時機:
/// - Room 的 `addDevice()` 發現設備 ID 已存在時
/// - Scene 驗證時發現同一設備重複出現時
/// - Automation 排程時發現時間衝突時
///
/// 範例:
/// ```dart
/// // 在 Room 模型中檢查重複設備
/// if (deviceIds.contains(newDeviceId)) {
///   throw ConflictException('設備 $newDeviceId 已存在於房間中');
/// }
///
/// // 在 Scene 驗證中檢查重複
/// final deviceIds = actions.map((a) => a.deviceId).toSet();
/// if (deviceIds.length != actions.length) {
///   throw ConflictException('場景中同一設備不可重複出現');
/// }
/// ```
final class ConflictException extends DomainException {
  const ConflictException(super.message, {super.cause, super.stackTrace});
}

/// 連線相關錯誤,當網路、MQTT 或設備連線失敗時拋出。
///
/// 用於表示各種連線問題,例如:
/// - 網路連線中斷
/// - MQTT broker 無法連接
/// - 設備離線無法操作
/// - API 請求逾時
///
/// 參數:
/// - [message] 描述連線問題的錯誤訊息
/// - [cause] 可選的原始錯誤 (如 SocketException)
/// - [stackTrace] 可選的堆疊追蹤
///
/// 拋出時機:
/// - Repository 呼叫 API 時網路失敗
/// - MQTT 訊息發送失敗
/// - 設備狀態為 offline 時嘗試操作
/// - 連線逾時
///
/// 範例:
/// ```dart
/// // 在 Use Case 中檢查設備連線狀態
/// if (device.connectionStatus == ConnectionStatus.offline) {
///   throw ConnectivityException('設備 ${device.name} 目前離線,無法操作');
/// }
///
/// // 在 Repository 中處理 MQTT 連線錯誤
/// try {
///   await mqttClient.publish(topic, message);
/// } catch (e) {
///   throw ConnectivityException(
///     'MQTT 訊息發送失敗',
///     cause: e,
///   );
/// }
/// ```
final class ConnectivityException extends DomainException {
  const ConnectivityException(super.message, {super.cause, super.stackTrace});
}

/// 查無資料錯誤,當請求的資源不存在時拋出。
///
/// 用於表示根據指定的識別碼或查詢條件無法找到對應的資料實體,例如:
/// - 設備 ID 不存在
/// - 房間 ID 不存在
/// - 場景或自動化規則不存在
///
/// 參數:
/// - [message] 描述找不到什麼資源的錯誤訊息
/// - [cause] 可選的原始錯誤
/// - [stackTrace] 可選的堆疊追蹤
///
/// 拋出時機:
/// - Repository 的 `getDevice(id)` 找不到指定設備時
/// - Repository 的 `getRoom(id)` 找不到指定房間時
/// - Use Case 執行時依賴的資源不存在時
///
/// 範例:
/// ```dart
/// // 在 Repository 實作中
/// final device = await api.fetchDevice(id);
/// if (device == null) {
///   throw NotFoundException('找不到 ID 為 $id 的設備');
/// }
///
/// // 在 Use Case 中
/// final scene = await sceneRepository.getScene(sceneId);
/// if (scene == null) {
///   throw NotFoundException('場景 $sceneId 不存在,無法執行');
/// }
/// ```
final class NotFoundException extends DomainException {
  const NotFoundException(super.message, {super.cause, super.stackTrace});
}

/// 驗證錯誤,當資料不符合領域規則時拋出。
///
/// 用於表示輸入資料違反業務邏輯約束,例如:
/// - 必填欄位為空
/// - 數值超出有效範圍
/// - 格式不正確
/// - 違反唯一性約束
///
/// 參數:
/// - [message] 描述驗證失敗原因的錯誤訊息
/// - [cause] 可選的原始錯誤
/// - [stackTrace] 可選的堆疊追蹤
///
/// 拋出時機:
/// - Model 建構子驗證失敗時
/// - Use Case 執行前的參數驗證失敗時
/// - Repository 方法接收到無效資料時
///
/// 範例:
/// ```dart
/// // 在 Device model 中驗證電量範圍
/// if (batteryLevel < 0 || batteryLevel > 100) {
///   throw ValidationException('電量必須在 0-100 之間,收到: $batteryLevel');
/// }
///
/// // 在 Use Case 中驗證必填欄位
/// if (deviceName.trim().isEmpty) {
///   throw ValidationException('設備名稱不可為空');
/// }
/// ```
final class ValidationException extends DomainException {
  const ValidationException(super.message, {super.cause, super.stackTrace});
}
