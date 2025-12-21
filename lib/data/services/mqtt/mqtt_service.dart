/// MQTT 即時通訊服務
///
/// 提供 MQTT broker 連線管理、訊息訂閱/發佈與自動重連功能
library;

import 'dart:async';
import 'dart:math';

import 'package:home_flow/config/constants/mqtt_topics.dart' as mqtt_topics;
import 'package:home_flow/data/services/mqtt/mqtt_message.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/utils/result.dart';
import 'package:logger/logger.dart';
import 'package:meta/meta.dart';
import 'package:mqtt_client/mqtt_client.dart' as mqtt hide MqttMessage;
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'mqtt_service.g.dart';

/// MQTT 連線狀態
enum MqttConnectionState {
  /// 已斷線
  disconnected,

  /// 連線中
  connecting,

  /// 已連線
  connected,

  /// 重連中
  reconnecting,
}

/// 提供 MQTT 客戶端實例
///
/// 返回:
/// - MQTT Service 實例，用於連線和通訊
@riverpod
MqttService mqttService(Ref ref) {
  return MqttService(
    broker: mqtt_topics.broker,
    port: mqtt_topics.port,
    clientId: 'homeflow_${DateTime.now().millisecondsSinceEpoch}',
  );
}

/// MQTT 即時通訊服務
///
/// 管理 MQTT Broker 連線,提供訊息訂閱/發布功能
class MqttService {
  final String _broker;
  final int _port;
  final String _clientId;

  late MqttServerClient _client;
  final StreamController<MqttMessage> _messageController;
  final Future<void> Function(Duration) _sleep;

  MqttConnectionState _connectionState = MqttConnectionState.disconnected;
  int _retryCount = 0;
  static const int _maxRetries = 3;

  /// 已訂閱的主題集合（用於去重）
  final Set<String> _subscribedTopics = {};

  final Logger _logger;

  MqttService({
    required String broker,
    required int port,
    required String clientId,
    MqttServerClient? client,
    StreamController<MqttMessage>? messageController,
    Future<void> Function(Duration)? sleep,
    Logger? logger,
  }) : _broker = broker,
       _port = port,
       _clientId = clientId,
       _messageController =
           messageController ?? StreamController<MqttMessage>.broadcast(),
       _sleep = sleep ?? Future.delayed,
       _logger = logger ?? Logger() {
    _initializeClient(client);
  }

  /// 訊息 Stream (廣播)
  ///
  /// 所有訂閱的 MQTT 訊息都會通過此 Stream 推送
  Stream<MqttMessage> get messages => _messageController.stream;

  /// 當前連線狀態
  MqttConnectionState get connectionState => _connectionState;

  /// 是否已連線
  bool get isConnected => _connectionState == MqttConnectionState.connected;

  @visibleForTesting
  set testClient(MqttServerClient client) => _client = client;

  @visibleForTesting
  void setConnectionStateForTest(MqttConnectionState state) {
    _connectionState = state;
  }

  @visibleForTesting
  StreamController<MqttMessage> get messageController => _messageController;

  /// 初始化 MQTT 客戶端
  void _initializeClient(MqttServerClient? provided) {
    _client = provided ?? MqttServerClient(_broker, _clientId);
    _client.port = _port;
    _client.logging(on: false);
    _client.keepAlivePeriod = 60;
    _client.autoReconnect = false; // 我們自己管理重連邏輯

    // 設定連線訊息
    final connMessage = mqtt.MqttConnectMessage()
        .withClientIdentifier(_clientId)
        .startClean()
        .withWillQos(mqtt.MqttQos.atLeastOnce);
    _client.connectionMessage = connMessage;

    // 設定回調
    _client.onDisconnected = _onDisconnected;
    _client.onConnected = _onConnected;
    _client.onSubscribed = _onSubscribed;
  }

  /// 連線到 MQTT Broker
  ///
  /// 如果已連線則直接返回成功。連線失敗時採用指數退避策略自動重試,最多 3 次
  ///
  /// 返回:
  /// - [Result.ok] 當連線成功或已連線時
  /// - [Result.error] 包含 [ConnectivityException] 當重試次數達到上限時
  Future<Result<void>> connect() async {
    if (_connectionState == MqttConnectionState.connected) {
      _logger.i('MQTT 已連線,跳過連線請求');
      return const Result.ok(null);
    }

    _connectionState = MqttConnectionState.connecting;
    _logger.i('正在連線到 MQTT Broker: $_broker:$_port');

    try {
      await _client.connect();

      if (_client.connectionStatus?.state ==
          mqtt.MqttConnectionState.connected) {
        _connectionState = MqttConnectionState.connected;
        _retryCount = 0;
        _logger.i('MQTT 連線成功');

        // 設定訊息監聽
        _setupMessageListener();
        return const Result.ok(null);
      } else {
        return Result.error(
          ConnectivityException(
            'MQTT 連線失敗: ${_client.connectionStatus?.returnCode}',
          ),
        );
      }
    } on Exception catch (e) {
      _logger.e('MQTT 連線失敗: $e');
      return _handleConnectionFailure();
    }
  }

  /// 斷開 MQTT 連線
  ///
  /// 返回:
  /// - [Result.ok] 當斷線完成時
  Future<Result<void>> disconnect() async {
    _logger.i('正在斷開 MQTT 連線');
    _client.disconnect();
    _connectionState = MqttConnectionState.disconnected;
    return const Result.ok(null);
  }

  /// 訂閱指定的 MQTT 主題
  ///
  /// 若未連線則記錄警告並返回。若主題已訂閱則跳過（去重機制）。
  /// 訂閱成功時會觸發 [_onSubscribed] 回調
  ///
  /// 參數:
  /// - [topic] MQTT 主題,支援通配符 `+` (單層) 和 `#` (多層)
  /// - [qos] QoS 等級 (0=最多一次, 1=至少一次, 2=確保一次)
  void subscribe(String topic, int qos) {
    if (!isConnected) {
      _logger.w('MQTT 未連線,無法訂閱主題: $topic');
      return;
    }

    // 去重：如果已訂閱則跳過
    if (_subscribedTopics.contains(topic)) {
      _logger.d('主題已訂閱,跳過: $topic');
      return;
    }

    final mqttQos = _mapQos(qos);
    _client.subscribe(topic, mqttQos);
    _subscribedTopics.add(topic);
    _logger.i('訂閱 MQTT 主題: $topic (QoS: $qos)');
  }

  /// 取消訂閱指定的 MQTT 主題
  ///
  /// 若未連線則記錄警告並返回
  ///
  /// 參數:
  /// - [topic] MQTT 主題
  void unsubscribe(String topic) {
    if (!isConnected) {
      _logger.w('MQTT 未連線,無法取消訂閱: $topic');
      return;
    }

    _client.unsubscribe(topic);
    _subscribedTopics.remove(topic);
    _logger.i('取消訂閱 MQTT 主題: $topic');
  }

  /// 發布訊息到指定的 MQTT 主題
  ///
  /// 若未連線則記錄警告並返回。訊息將使用指定的 QoS 等級發送
  ///
  /// 參數:
  /// - [topic] MQTT 主題
  /// - [payload] 訊息內容 (字串格式,通常為 JSON)
  /// - [qos] QoS 等級 (0=最多一次, 1=至少一次, 2=確保一次)
  void publish(String topic, String payload, int qos) {
    if (!isConnected) {
      _logger.w('MQTT 未連線,無法發布訊息到: $topic');
      return;
    }

    final mqttQos = _mapQos(qos);
    final builder = mqtt.MqttClientPayloadBuilder();
    builder.addString(payload);

    _client.publishMessage(topic, mqttQos, builder.payload!);
    _logger.d('發布 MQTT 訊息: $topic');
  }

  /// 設定 MQTT 訊息監聽器
  ///
  /// 監聽來自 broker 的所有訊息,將其轉換為 [MqttMessage] 並推送到 [messages] stream
  void _setupMessageListener() {
    _client.updates?.listen((messages) {
      for (final receivedMessage in messages) {
        final topic = receivedMessage.topic;
        final mqttPublishMessage =
            receivedMessage.payload as mqtt.MqttPublishMessage;

        final payload = mqtt.MqttPublishPayload.bytesToStringAsString(
          mqttPublishMessage.payload.message,
        );

        final message = MqttMessage(topic: topic, payload: payload);

        _logger.d('收到 MQTT 訊息: $topic');
        _messageController.add(message);
      }
    });
  }

  /// 處理連線失敗,執行自動重試
  ///
  /// 採用指數退避策略進行重試 (1秒, 2秒, 4秒)。重試次數達到上限後回傳錯誤
  ///
  /// 返回:
  /// - [Result.ok] 當重試成功時
  /// - [Result.error] 包含 [ConnectivityException] 當重試次數達到最大值時
  Future<Result<void>> _handleConnectionFailure() async {
    if (_retryCount < _maxRetries) {
      _connectionState = MqttConnectionState.reconnecting;

      // 指數退避策略: 1s, 2s, 4s
      final delay = Duration(seconds: pow(2, _retryCount).toInt());
      _logger.i(
        '將在 ${delay.inSeconds} 秒後重試連線 (第 ${_retryCount + 1}/$_maxRetries 次)',
      );

      await _sleep(delay);
      _retryCount++;

      return connect();
    } else {
      _connectionState = MqttConnectionState.disconnected;
      _logger.e('MQTT 連線失敗,已達最大重試次數 ($_maxRetries)');

      return const Result.error(ConnectivityException('MQTT 連線失敗,已達最大重試次數'));
    }
  }

  /// MQTT 連線斷開時的回調
  ///
  /// 更新連線狀態並觸發自動重連邏輯
  void _onDisconnected() {
    _logger.w('MQTT 連線已斷開');
    _connectionState = MqttConnectionState.disconnected;

    // 自動重連
    if (_retryCount < _maxRetries) {
      _logger.i('嘗試自動重連...');
      _handleConnectionFailure();
    }
  }

  /// MQTT 連線成功時的回調
  ///
  /// 更新連線狀態並重置重試計數器
  void _onConnected() {
    _logger.i('MQTT 連線成功回調');
    _connectionState = MqttConnectionState.connected;
    _retryCount = 0;
  }

  /// 成功訂閱主題時的回調
  ///
  /// 參數:
  /// - [topic] 訂閱成功的主題名稱
  void _onSubscribed(String topic) {
    _logger.i('成功訂閱主題: $topic');
  }

  /// 將整數 QoS 值轉換為 MQTT QoS 枚舉
  ///
  /// 參數:
  /// - [qos] QoS 等級整數 (0, 1, 2)
  ///
  /// 返回:
  /// - 對應的 [mqtt.MqttQos] 列舉值,預設為 [atLeastOnce]
  mqtt.MqttQos _mapQos(int qos) {
    switch (qos) {
      case 0:
        return mqtt.MqttQos.atMostOnce;
      case 1:
        return mqtt.MqttQos.atLeastOnce;
      case 2:
        return mqtt.MqttQos.exactlyOnce;
      default:
        return mqtt.MqttQos.atLeastOnce;
    }
  }

  /// 釋放 MQTT Service 的所有資源
  ///
  /// 斷開連線並關閉訊息 controller。應在應用程式關閉時呼叫
  ///
  /// 返回:
  /// - [Result.ok] 當所有清理操作完成時
  Future<Result<void>> dispose() async {
    await disconnect();
    await _messageController.close();
    return const Result.ok(null);
  }
}
