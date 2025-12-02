/// 智慧設備領域模型
///
/// 定義智慧家庭設備的核心資料結構,包含設備狀態、屬性、連線狀態及操作方法。
///
library;

import 'package:meta/meta.dart';

import '../exceptions/domain_exception.dart';
import 'enums.dart';

/// 智慧設備領域模型,表示智慧家庭系統中的可控制設備。
///
/// 此類別使用 [@immutable] 標記為不可變類別,所有狀態變更都透過 [copyWith]
/// 創建新實例。設備模型包含:
/// - 基本資訊: ID、名稱、型態、所屬房間
/// - 狀態資訊: 開關、連線狀態、電量、最後查看時間
/// - 動態屬性: [properties] Map 儲存設備特定屬性 (如亮度、溫度)
///
/// 建構時會自動驗證:
/// - ID 和名稱不可為空字串
/// - 電量範圍 0-100
/// - 屬性值範圍 (亮度 0-100, 溫度 10-35)
///
/// 範例:
/// ```dart
/// // 建立一個燈具設備
/// final light = Device(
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
@immutable
class Device {
  /// 建立設備實例。
  ///
  /// 參數:
  /// - [id] 設備唯一識別碼,不可為空字串
  /// - [name] 設備名稱,不可為空字串
  /// - [type] 設備型態,決定可用的控制方式
  /// - [roomId] 所屬房間 ID,可選
  /// - [isOn] 開關狀態,預設為 false (關閉)
  /// - [properties] 動態屬性 Map,預設為空 Map
  /// - [connectionStatus] 連線狀態,預設為 offline
  /// - [batteryLevel] 電量百分比,範圍 0-100,預設為 100
  /// - [lastSeen] 最後查看時間,可選
  ///
  /// 拋出:
  /// - [AssertionError] 當 id 或 name 為空字串時
  /// - [ValidationException] 當電量或屬性值超出範圍時
  ///
  /// 範例:
  /// ```dart
  /// // 建立恆溫器
  /// final thermostat = Device(
  ///   id: 'thermo-1',
  ///   name: '客廳恆溫器',
  ///   type: DeviceType.thermostat,
  ///   properties: {'temperature': 22},
  ///   batteryLevel: 85,
  /// );
  /// ```
  Device({
    required this.id,
    required this.name,
    required this.type,
    this.roomId,
    this.isOn = false,
    this.properties = const {},
    this.connectionStatus = ConnectionStatus.offline,
    this.batteryLevel = 100,
    this.lastSeen,
  }) : assert(id != '' && name != '', 'id 與 name 不可為空') {
    _validateProperties(properties);
    _validateBattery(batteryLevel);
  }

  /// 設備的唯一識別碼。
  final String id;

  /// 設備的顯示名稱。
  final String name;

  /// 設備型態,決定控制方式與可用屬性。
  final DeviceType type;

  /// 所屬房間的 ID,可為 null 表示未分配房間。
  final String? roomId;

  /// 設備開關狀態,true 表示開啟。
  final bool isOn;

  /// 動態屬性 Map,儲存設備特定的狀態值。
  ///
  /// 常見屬性鍵:
  /// - 'brightness' (num): 亮度 0-100 ([DeviceType.light])
  /// - 'temperature' (num): 溫度 10-35 度 ([DeviceType.thermostat])
  /// - 'humidity' (num): 濕度 0-100%
  /// - 'mode' (String): 模式 (如 'heat', 'cool', 'auto')
  final Map<String, Object?> properties;

  /// 設備連線狀態。
  final ConnectionStatus connectionStatus;

  /// 設備電量百分比,範圍 0-100。
  final int batteryLevel;

  /// 最後一次接收到設備狀態更新的時間。
  final DateTime? lastSeen;

  /// 切換設備的開關狀態。
  ///
  /// 返回一個新的 [Device] 實例,其 [isOn] 狀態已反轉 (開 → 關, 關 → 開)。
  ///
  /// 範例:
  /// ```dart
  /// final light = Device(id: '1', name: '燈', type: DeviceType.light, isOn: true);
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
  /// final light = Device(id: '1', name: '燈', type: DeviceType.light);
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
  /// final light = Device(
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

  /// 建立設備的副本,並可選擇性覆蓋特定欄位。
  ///
  /// 此方法是不可變類別的標準模式,用於創建部分修改的新實例。
  /// 所有參數都是可選的,未提供的參數會使用當前實例的值。
  ///
  /// 參數:
  /// - [id] 新的設備 ID
  /// - [name] 新的設備名稱
  /// - [type] 新的設備型態
  /// - [roomId] 新的房間 ID
  /// - [isOn] 新的開關狀態
  /// - [properties] 新的屬性 Map
  /// - [connectionStatus] 新的連線狀態
  /// - [batteryLevel] 新的電量
  /// - [lastSeen] 新的最後查看時間
  ///
  /// 返回一個新的 [Device] 實例。
  ///
  /// 範例:
  /// ```dart
  /// final device = Device(id: '1', name: '燈', type: DeviceType.light);
  ///
  /// // 只更新開關狀態
  /// final deviceOn = device.copyWith(isOn: true);
  ///
  /// // 更新多個欄位
  /// final movedDevice = device.copyWith(
  ///   roomId: 'bedroom',
  ///   connectionStatus: ConnectionStatus.online,
  /// );
  /// ```
  Device copyWith({
    String? id,
    String? name,
    DeviceType? type,
    String? roomId,
    bool? isOn,
    Map<String, Object?>? properties,
    ConnectionStatus? connectionStatus,
    int? batteryLevel,
    DateTime? lastSeen,
  }) {
    return Device(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      roomId: roomId ?? this.roomId,
      isOn: isOn ?? this.isOn,
      properties: properties ?? this.properties,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    roomId,
    isOn,
    connectionStatus,
    batteryLevel,
    lastSeen,
    _hashMap(properties),
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Device &&
        other.id == id &&
        other.name == name &&
        other.type == type &&
        other.roomId == roomId &&
        other.isOn == isOn &&
        other.connectionStatus == connectionStatus &&
        other.batteryLevel == batteryLevel &&
        _mapsEqual(other.properties, properties) &&
        other.lastSeen == lastSeen;
  }

  @override
  String toString() =>
      'Device($id, $name, $type, isOn=$isOn, connection=$connectionStatus)';

  /// 驗證電量值是否在有效範圍內。
  ///
  /// 參數:
  /// - [level] 電量百分比
  ///
  /// 拋出:
  /// - [ValidationException] 當電量不在 0-100 範圍內時
  void _validateBattery(int level) {
    if (level < 0 || level > 100) {
      throw ValidationException('電量需介於 0-100 之間');
    }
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

  /// 比較兩個 Map 是否相等。
  ///
  /// 此方法用於 [operator ==] 實作中,逐一比較兩個 Map 的鍵值對。
  ///
  /// 參數:
  /// - [left] 第一個 Map
  /// - [right] 第二個 Map
  ///
  /// 返回 true 若兩個 Map 完全相等 (鍵值對完全相同)。
  bool _mapsEqual(Map<String, Object?> left, Map<String, Object?> right) {
    if (identical(left, right)) return true;
    if (left.length != right.length) return false;

    for (final entry in left.entries) {
      if (right[entry.key] != entry.value) return false;
    }

    return true;
  }

  /// 計算 Map 的雜湊值。
  ///
  /// 此方法用於 [hashCode] 實作中,確保 properties Map 的雜湊值計算穩定且可重現。
  /// 透過排序鍵值對並使用 [Object.hashAll] 組合雜湊值。
  ///
  /// 參數:
  /// - [map] 要計算雜湊的 Map
  ///
  /// 返回 Map 的穩定雜湊值。
  int _hashMap(Map<String, Object?> map) {
    if (map.isEmpty) return 0;
    final entries = map.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return Object.hashAll(entries.map((e) => Object.hash(e.key, e.value)));
  }
}
