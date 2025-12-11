import 'package:faker/faker.dart';
import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/domain/models/scene.dart';
import 'package:home_flow/domain/models/automation.dart';
import 'package:home_flow/domain/models/enums.dart';

/// 測試資料生成器
///
/// 提供統一的測試資料生成函數，確保測試資料多樣性且易於維護。
/// 使用 Faker 套件產生隨機資料，適用於各種測試場景。
class TestData {
  static final faker = Faker();

  /// 產生隨機設備
  ///
  /// 可指定特定欄位值，未指定的欄位使用隨機值。
  ///
  /// 範例：
  /// ```dart
  /// final device = TestData.randomDevice(type: DeviceType.light);
  /// ```
  static Device randomDevice({
    String? id,
    String? name,
    DeviceType? type,
    String? roomId,
    bool? isOn,
    Map<String, dynamic>? properties,
    ConnectionStatus? connectionStatus,
    int? batteryLevel,
    DateTime? lastSeen,
  }) {
    return Device(
      id: id ?? faker.guid.guid(),
      name: name ?? faker.lorem.words(2).join(' '),
      type: type ?? DeviceType.light,
      roomId: roomId ?? faker.guid.guid(),
      isOn: isOn ?? faker.randomGenerator.boolean(),
      properties:
          properties ?? {'brightness': faker.randomGenerator.integer(100)},
      connectionStatus: connectionStatus ?? ConnectionStatus.online,
      batteryLevel: batteryLevel ?? faker.randomGenerator.integer(100, min: 50),
      lastSeen: lastSeen ?? DateTime.now(),
    );
  }

  /// 產生設備列表
  ///
  /// 產生指定數量的隨機設備。
  ///
  /// 範例：
  /// ```dart
  /// final devices = TestData.deviceList(count: 10);
  /// ```
  static List<Device> deviceList({int count = 5}) {
    return List.generate(count, (_) => randomDevice());
  }

  /// 建立簡單的預設設備清單。
  ///
  /// 此方法會依序產生 ID 與名稱遞增的設備，並固定連線與屬性，使測試可取得穩定資料。
  ///
  /// 參數:
  /// - [count] 要產生的設備數量，預設 1。
  ///
  /// 返回說明: 回傳指定數量的預設 [Device] 清單。
  ///
  /// 拋出:
  /// - 無
  ///
  /// 範例:
  /// ```
  /// final devices = TestData.defaultDeviceList(count: 3);
  /// ```
  static List<Device> defaultDeviceList({int count = 1}) {
    return List<Device>.generate(
      count,
      (index) => Device(
        id: 'device-${index + 1}',
        name: '測試設備 ${index + 1}',
        type: DeviceType.light,
        roomId: 'room-${index + 1}',
        isOn: false,
        properties: const {'brightness': 50},
        connectionStatus: ConnectionStatus.online,
        batteryLevel: 80,
      ),
    );
  }

  /// 產生隨機房間
  ///
  /// 可指定房間內的設備數量。
  ///
  /// 範例：
  /// ```dart
  /// final room = TestData.randomRoom(deviceCount: 5);
  /// ```
  static Room randomRoom({
    String? id,
    String? name,
    int deviceCount = 3,
    bool? favorite,
    String? iconKey,
  }) {
    final deviceIds = List.generate(deviceCount, (_) => faker.guid.guid());

    return Room(
      id: id ?? faker.guid.guid(),
      name: name ?? faker.lorem.word(),
      deviceIds: deviceIds,
      favorite: favorite ?? faker.randomGenerator.boolean(),
      iconKey: iconKey,
      activeCount: faker.randomGenerator.integer(deviceCount),
      offlineCount: faker.randomGenerator.integer(deviceCount),
    );
  }

  /// 產生房間列表
  static List<Room> roomList({int count = 3}) {
    return List.generate(count, (_) => randomRoom());
  }

  /// 產生隨機場景
  ///
  /// 可指定場景內的動作數量。
  ///
  /// 範例：
  /// ```dart
  /// final scene = TestData.randomScene(actionCount: 5);
  /// ```
  static Scene randomScene({
    String? id,
    String? name,
    String? description,
    int actionCount = 3,
  }) {
    final actions = List.generate(
      actionCount,
      (index) => SceneAction(
        deviceId: faker.guid.guid(),
        command: CommandType.toggle,
        order: index,
        delayMs: faker.randomGenerator.integer(1000),
      ),
    );

    return Scene.create(
      id: id ?? faker.guid.guid(),
      name: name ?? faker.lorem.words(2).join(' '),
      description: description ?? faker.lorem.sentence(),
      actions: actions,
    );
  }

  /// 產生場景列表
  static List<Scene> sceneList({int count = 3}) {
    return List.generate(count, (_) => randomScene());
  }

  /// 產生隨機自動化
  ///
  /// 預設使用 TimeTrigger，可自訂觸發器。
  ///
  /// 範例：
  /// ```dart
  /// final automation = TestData.randomAutomation();
  /// ```
  static Automation randomAutomation({
    String? id,
    String? name,
    List<Trigger>? triggers,
    List<SceneAction>? actions,
    bool? enabled,
  }) {
    return Automation(
      id: id ?? faker.guid.guid(),
      name: name ?? faker.lorem.words(2).join(' '),
      triggers:
          triggers ??
          [
            Trigger.time(timeOfDay: '07:00', weekdays: [1, 2, 3, 4, 5]),
          ],
      actions:
          actions ??
          [
            SceneAction(
              deviceId: faker.guid.guid(),
              command: CommandType.toggle,
            ),
          ],
      enabled: enabled ?? true,
    );
  }

  /// 產生自動化列表
  static List<Automation> automationList({int count = 3}) {
    return List.generate(count, (_) => randomAutomation());
  }

  // ============================================
  // 固定測試資料（方便斷言）
  // ============================================

  /// 產生固定測試設備
  ///
  /// 用於需要精確斷言的測試場景，所有欄位值都是固定的。
  ///
  /// 範例：
  /// ```dart
  /// final device = TestData.fixedDevice();
  /// expect(device.id, 'test-device-1');
  /// ```
  static Device fixedDevice({
    String id = 'test-device-1',
    String name = '測試設備',
    DeviceType type = DeviceType.light,
    String roomId = 'test-room-1',
  }) {
    return Device(
      id: id,
      name: name,
      type: type,
      roomId: roomId,
      isOn: false,
      properties: const {'brightness': 50},
      connectionStatus: ConnectionStatus.online,
      batteryLevel: 100,
      lastSeen: DateTime(2024, 1, 15, 10, 0),
    );
  }

  /// 產生固定測試房間
  static Room fixedRoom({
    String id = 'test-room-1',
    String name = '測試房間',
    List<String>? deviceIds,
  }) {
    return Room(
      id: id,
      name: name,
      deviceIds: deviceIds ?? const ['device-1', 'device-2', 'device-3'],
      favorite: true,
      activeCount: 2,
      offlineCount: 1,
    );
  }

  /// 產生固定測試場景
  static Scene fixedScene({
    String id = 'test-scene-1',
    String name = '測試場景',
    int actionCount = 3,
  }) {
    final actions = List.generate(
      actionCount,
      (index) => SceneAction(
        deviceId: 'device-$index',
        command: CommandType.toggle,
        order: index,
        delayMs: index * 100,
      ),
    );

    return Scene.create(
      id: id,
      name: name,
      description: '測試場景描述',
      actions: actions,
    );
  }

  /// 產生固定測試自動化
  static Automation fixedAutomation({
    String id = 'test-automation-1',
    String name = '測試自動化',
  }) {
    return Automation(
      id: id,
      name: name,
      triggers: [
        Trigger.time(timeOfDay: '07:00', weekdays: const [1, 2, 3, 4, 5]),
      ],
      actions: [SceneAction(deviceId: 'device-1', command: CommandType.toggle)],
      enabled: true,
    );
  }

  // ============================================
  // 特定測試場景資料
  // ============================================

  /// 產生離線設備
  static Device offlineDevice({String? id}) {
    return randomDevice(
      id: id,
      connectionStatus: ConnectionStatus.offline,
      isOn: false,
    );
  }

  /// 產生低電量設備
  static Device lowBatteryDevice({String? id, int? batteryLevel}) {
    return randomDevice(id: id, batteryLevel: batteryLevel ?? 10);
  }

  /// 產生錯誤狀態設備
  static Device errorDevice({String? id}) {
    return randomDevice(id: id, connectionStatus: ConnectionStatus.error);
  }

  /// 產生不同類型的設備列表
  static List<Device> deviceListByTypes() {
    return [
      randomDevice(type: DeviceType.light),
      randomDevice(type: DeviceType.thermostat),
      randomDevice(type: DeviceType.sensor),
      randomDevice(type: DeviceType.camera),
      randomDevice(type: DeviceType.plug),
    ];
  }

  /// 產生空房間（無設備）
  static Room emptyRoom({String? id}) {
    return randomRoom(id: id, deviceCount: 0);
  }

  /// 產生完整房間（包含多個設備）
  static Room fullRoom({String? id, int deviceCount = 10}) {
    return randomRoom(id: id, deviceCount: deviceCount);
  }

  /// 產生簡單場景（單一動作）
  static Scene simpleScene({String? id}) {
    return randomScene(id: id, actionCount: 1);
  }

  /// 產生複雜場景（多個動作）
  static Scene complexScene({String? id, int actionCount = 10}) {
    return randomScene(id: id, actionCount: actionCount);
  }

  /// 產生 Cron 觸發器自動化
  static Automation cronAutomation({String? id}) {
    return Automation(
      id: id ?? faker.guid.guid(),
      name: 'Cron 自動化',
      triggers: [Trigger.cron(expression: '0 */2 * * *')],
      actions: [SceneAction(deviceId: 'device-1', command: CommandType.toggle)],
      enabled: true,
    );
  }

  /// 產生感測器觸發器自動化
  static Automation sensorAutomation({String? id}) {
    return Automation(
      id: id ?? faker.guid.guid(),
      name: '感測器自動化',
      triggers: [
        Trigger.sensorThreshold(
          sensorKey: 'temperature',
          operator: '>',
          value: 30,
        ),
      ],
      actions: [SceneAction(deviceId: 'device-1', command: CommandType.toggle)],
      enabled: true,
    );
  }
}
