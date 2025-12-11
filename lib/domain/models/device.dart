/// 智慧設備領域模型
///
/// 定義智慧家庭設備的核心資料結構,包含設備狀態、屬性、連線狀態及操作方法。
library;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../exceptions/domain_exception.dart';
import 'enums.dart';

part 'device.freezed.dart';

/// 智慧設備領域模型,表示智慧家庭系統中的可控制設備
///
/// 設備模型包含:
/// - 基本資訊: ID、名稱、型態、所屬房間
/// - 狀態資訊: 開關、連線狀態、電量、最後查看時間
/// - 動態屬性: [properties] Map 儲存設備特定屬性 (如亮度、溫度)
///
/// 驗證規則:
/// - 電量範圍 0-100
/// - 亮度範圍 0-100
/// - 溫度範圍 10-35
///
/// 範例:
/// ```dart
/// // 建立一個燈具設備
/// const light = Device(
///   id: 'light-1',
///   name: '客廳主燈',
///   type: DeviceType.light,
///   roomId: 'living-room',
///   isOn: true,
///   properties: {'brightness': 80},
///   connectionStatus: ConnectionStatus.online,
/// );
///
/// // 切換開關
/// final toggled = light.toggle();
/// print(toggled.isOn); // false
///
/// // 更新亮度
/// final dimmed = light.updateProperty('brightness', 50);
/// ```
@freezed
abstract class Device with _$Device {
  /// 用於自訂方法的私有建構子
  const Device._();

  /// 建立設備實例。
  ///
  /// 參數:
  /// - [id] 設備唯一識別碼
  /// - [name] 設備名稱
  /// - [type] 設備型態,決定可用的控制方式
  /// - [roomId] 所屬房間 ID,可選
  /// - [isOn] 開關狀態,預設為 false (關閉)
  /// - [properties] 動態屬性 Map,預設為空 Map
  /// - [connectionStatus] 連線狀態,預設為 offline
  /// - [batteryLevel] 電量百分比,範圍 0-100,預設為 100
  /// - [lastSeen] 最後查看時間,可選
  ///
  /// 範例:
  /// ```dart
  /// // 建立恆溫器
  /// const thermostat = Device(
  ///   id: 'thermo-1',
  ///   name: '客廳恆溫器',
  ///   type: DeviceType.thermostat,
  ///   roomId: 'living-room',
  ///   properties: {'temperature': 22},
  ///   batteryLevel: 85,
  /// );
  /// ```
  @Assert('id != ""', 'id 不可為空')
  @Assert('name != ""', 'name 不可為空')
  @Assert('batteryLevel >= 0 && batteryLevel <= 100', '電量範圍 0-100')
  const factory Device({
    required String id,
    required String name,
    required DeviceType type,
    String? roomId,
    @Default(false) bool isOn,
    @Default({}) Map<String, Object?> properties,
    @Default(ConnectionStatus.offline) ConnectionStatus connectionStatus,
    @Default(100) int batteryLevel,
    DateTime? lastSeen,
  }) = _Device;

  /// 切換設備的開關狀態。
  ///
  /// 返回一個新的 [Device] 實例,其 [isOn] 狀態已反轉 (開 → 關, 關 → 開)。
  ///
  /// 範例:
  /// ```dart
  /// const light = Device(id: '1', name: '燈', type: DeviceType.light, isOn: true);
  /// final toggledLight = light.toggle();
  /// print(toggledLight.isOn); // false
  /// ```
  Device toggle() => copyWith(isOn: !isOn);

  /// 更新單一屬性值。
  ///
  /// 此方法會複製當前的 [properties] Map,更新指定的鍵值對,並驗證屬性值的有效性。
  ///
  /// 參數:
  /// - [key] 屬性鍵名,如 'brightness', 'temperature'
  /// - [value] 屬性值,會根據 key 自動驗證範圍
  ///
  /// 返回一個新的 [Device] 實例,包含更新後的屬性。
  ///
  /// 拋出:
  /// - [ValidationException] 當屬性值超出有效範圍時:
  ///   - 'brightness' 必須在 0-100 之間
  ///   - 'temperature' 必須在 10-35 度之間
  ///
  /// 範例:
  /// ```dart
  /// const light = Device(id: '1', name: '燈', type: DeviceType.light);
  /// final brightLight = light.updateProperty('brightness', 80);
  /// print(brightLight.properties['brightness']); // 80
  ///
  /// // 驗證失敗範例
  /// try {
  ///   light.updateProperty('brightness', 150); // 超出範圍
  /// } catch (e) {
  ///   print(e); // ValidationException: 亮度需介於 0-100
  /// }
  /// ```
  Device updateProperty(String key, Object? value) {
    final updated = Map<String, Object?>.from(properties)..[key] = value;
    _validateProperties(updated);
    return copyWith(properties: updated);
  }

  /// 合併 MQTT 遙測資料到設備屬性。
  ///
  /// 此方法用於整合從 MQTT 接收的即時資料更新,將 payload 中的所有鍵值對
  /// 合併到 [properties] 中。若 payload 中的鍵已存在,則覆蓋原值;
  /// 未提供的鍵則保持不變。
  ///
  /// 合併後會自動驗證屬性值,並更新 [lastSeen] 為當前時間。
  ///
  /// 參數:
  /// - [payload] MQTT 訊息的 payload,通常是 JSON 解析後的 Map
  ///
  /// 返回一個新的 [Device] 實例,包含合併後的屬性與更新的 lastSeen。
  ///
  /// 拋出:
  /// - [ValidationException] 當 payload 中的屬性值超出範圍時
  ///
  /// 範例:
  /// ```dart
  /// const light = Device(
  ///   id: '1',
  ///   name: '燈',
  ///   type: DeviceType.light,
  ///   properties: {'brightness': 50, 'color': 'white'},
  /// );
  ///
  /// // MQTT 收到更新: {"brightness": 80, "isOn": true}
  /// final updated = light.mergeTelemetry({'brightness': 80, 'isOn': true});
  /// print(updated.properties); // {brightness: 80, color: white, isOn: true}
  /// print(updated.lastSeen); // 當前時間
  /// ```
  Device mergeTelemetry(Map<String, Object?> payload) {
    final merged = Map<String, Object?>.from(properties)..addAll(payload);
    _validateProperties(merged);
    return copyWith(properties: merged, lastSeen: DateTime.now());
  }

  /// 驗證設備屬性值是否在有效範圍內。
  ///
  /// 此方法檢查 properties Map 中特定屬性的值,確保符合業務規則:
  /// - 'brightness' (亮度) 必須在 0-100 之間
  /// - 'temperature' (溫度) 必須在 10-35 度之間
  ///
  /// 其他屬性不進行範圍驗證,允許任意值。
  ///
  /// 參數:
  /// - [props] 要驗證的屬性 Map
  ///
  /// 拋出:
  /// - [ValidationException] 當屬性值超出範圍時
  void _validateProperties(Map<String, Object?> props) {
    final brightness = props['brightness'];

    if (brightness is num && (brightness < 0 || brightness > 100)) {
      throw const ValidationException('亮度需介於 0-100');
    }

    final temperature = props['temperature'];

    if (temperature is num && (temperature < 10 || temperature > 35)) {
      throw const ValidationException('溫度需介於 10-35 度');
    }
  }
}
