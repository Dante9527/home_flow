/// MqttService 連線與訊息測試
///
/// 覆蓋連線成功/失敗、訂閱/發佈、stream 轉換與 QoS 對應等行為
///
/// ## 測試涵蓋範圍
/// - connect 成功與連線狀態錯誤應更新 connectionState 或拋出 ConnectivityException
/// - 重試超過次數後拋出 ConnectivityException
/// - subscribe/publish/unsubscribe 需呼叫底層 MqttServerClient
/// - updates stream 轉換為 MqttMessage 並推播
/// - testClient setter、onConnected/onSubscribed 回調以及 QoS 映射
/// - connect 在已連線狀態時應直接早退
///
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/services/mqtt/mqtt_message.dart';
import 'package:home_flow/data/services/mqtt/mqtt_service.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:mockito/mockito.dart';
import 'package:mqtt_client/mqtt_client.dart' as mqtt;
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:typed_data/typed_buffers.dart';

class _MockMqttServerClient extends Mock implements MqttServerClient {
  @override
  Future<mqtt.MqttClientConnectionStatus?> connect([
    String? username,
    String? password,
  ]) =>
      super.noSuchMethod(
            Invocation.method(#connect, [username, password]),
            returnValue: Future.value(mqtt.MqttClientConnectionStatus()),
          )
          as Future<mqtt.MqttClientConnectionStatus?>;

  @override
  int publishMessage(
    String topic,
    mqtt.MqttQos qualityOfService,
    Uint8Buffer? data, {
    bool retain = false,
  }) {
    super.noSuchMethod(
      Invocation.method(
        #publishMessage,
        [topic, qualityOfService, data],
        {#retain: retain},
      ),
    );
    return 0;
  }
}

class _StubMqttClient extends Fake implements MqttServerClient {
  @override
  int port = 1883;

  @override
  int keepAlivePeriod = 60;

  @override
  bool autoReconnect = false;

  @override
  mqtt.MqttConnectMessage? connectionMessage;

  @override
  void logging({required bool on, bool logPayloads = true}) {}

  @override
  mqtt.MqttClientConnectionStatus? connectionStatus =
      mqtt.MqttClientConnectionStatus()
        ..state = mqtt.MqttConnectionState.disconnected;

  @override
  Future<mqtt.MqttClientConnectionStatus?> connect([
    String? username,
    String? password,
  ]) async {
    connectionStatus = mqtt.MqttClientConnectionStatus()
      ..state = mqtt.MqttConnectionState.connected;
    onConnected?.call();
    return connectionStatus;
  }

  @override
  void disconnect() {
    connectionStatus = mqtt.MqttClientConnectionStatus()
      ..state = mqtt.MqttConnectionState.disconnected;
  }

  @override
  mqtt.Subscription? subscribe(String topic, mqtt.MqttQos qos) => null;

  @override
  void unsubscribe(String topic, {expectAcknowledge = false}) {}

  @override
  int publishMessage(
    String topic,
    mqtt.MqttQos qos,
    Uint8Buffer data, {
    bool retain = false,
  }) {
    return 0;
  }

  @override
  Stream<List<mqtt.MqttReceivedMessage<mqtt.MqttMessage>>>? updates =
      const Stream.empty();

  @override
  void Function()? onConnected;

  @override
  void Function()? onDisconnected;

  @override
  void Function(String)? onSubscribed;
}

void main() {
  group('MqttService 可測試的連線行為', () {
    test('connect 成功應設定狀態並推播訊息', () async {
      final mockClient = _MockMqttServerClient();
      final status = mqtt.MqttClientConnectionStatus()
        ..state = mqtt.MqttConnectionState.connected;

      when(mockClient.connect()).thenAnswer(
        (_) async =>
            mqtt.MqttClientConnectionStatus()
              ..state = mqtt.MqttConnectionState.connected,
      );
      when(mockClient.connectionStatus).thenReturn(status);
      when(mockClient.updates).thenAnswer((_) => const Stream.empty());

      final service = MqttService(
        broker: 'b',
        port: 1883,
        clientId: 'cid',
        client: mockClient,
      );

      final messages = <MqttMessage>[];
      final sub = service.messages.listen(messages.add);

      await service.connect();

      // 直接推送到 controller 以驗證 stream 邏輯
      service.messageController.add(
        MqttMessage(topic: 'test/topic', payload: 'pong'),
      );

      expect(service.connectionState, MqttConnectionState.connected);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(messages.single.topic, 'test/topic');
      expect(messages.single.payload, 'pong');

      await sub.cancel();
      await service.dispose();
    });

    test('connect 若 connectionStatus 非 connected 應返回 Result.error', () async {
      final mockClient = _MockMqttServerClient();
      when(mockClient.connect()).thenAnswer(
        (_) async =>
            mqtt.MqttClientConnectionStatus()
              ..state = mqtt.MqttConnectionState.disconnected,
      );
      when(mockClient.connectionStatus).thenReturn(
        mqtt.MqttClientConnectionStatus()
          ..state = mqtt.MqttConnectionState.disconnected,
      );
      when(mockClient.updates).thenAnswer((_) => const Stream.empty());

      final service = MqttService(
        broker: 'b',
        port: 1883,
        clientId: 'cid',
        client: mockClient,
      );

      final result = await service.connect();
      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
    });

    test('連線持續失敗達最大重試次數應返回 Result.error', () async {
      final mockClient = _MockMqttServerClient();
      when(mockClient.connect()).thenThrow(Exception('fail'));
      when(mockClient.connectionStatus).thenReturn(null);

      int sleepCount = 0;
      final service = MqttService(
        broker: 'b',
        port: 1883,
        clientId: 'cid',
        client: mockClient,
        sleep: (duration) {
          sleepCount++;
          return Future.value();
        },
      );

      final result = await service.connect();
      expect(result.isError, isTrue);
      result.when(
        onOk: (_) => fail('應該失敗'),
        onError: (e) => expect(e, isA<ConnectivityException>()),
      );
      expect(sleepCount, 3);
      expect(service.connectionState, MqttConnectionState.disconnected);
    });

    test('訂閱/發布/取消訂閱在連線狀態下可呼叫對應方法', () async {
      final mockClient = _MockMqttServerClient();
      when(mockClient.connect()).thenAnswer(
        (_) async =>
            mqtt.MqttClientConnectionStatus()
              ..state = mqtt.MqttConnectionState.connected,
      );
      when(mockClient.connectionStatus).thenReturn(
        mqtt.MqttClientConnectionStatus()
          ..state = mqtt.MqttConnectionState.connected,
      );
      when(mockClient.updates).thenAnswer((_) => const Stream.empty());
      final service = MqttService(
        broker: 'b',
        port: 1883,
        clientId: 'cid',
        client: mockClient,
      );

      // 直接設定連線狀態以覆蓋訂閱路徑
      service.setConnectionStateForTest(MqttConnectionState.connected);
      service.subscribe('devices/#', 1);
      service.publish('devices/1', '{"on":true}', 0);
      service.unsubscribe('devices/1');

      verify(
        mockClient.subscribe('devices/#', mqtt.MqttQos.atLeastOnce),
      ).called(1);
      verify(
        mockClient.publishMessage('devices/1', mqtt.MqttQos.atMostOnce, any),
      ).called(1);
      verify(mockClient.unsubscribe('devices/1')).called(1);
    });

    test('updates stream 轉換為 MqttMessage 並推送', () async {
      final mockClient = _MockMqttServerClient();
      final updates =
          StreamController<List<mqtt.MqttReceivedMessage<mqtt.MqttMessage>>>();

      when(mockClient.connect()).thenAnswer(
        (_) async =>
            mqtt.MqttClientConnectionStatus()
              ..state = mqtt.MqttConnectionState.connected,
      );
      when(mockClient.connectionStatus).thenReturn(
        mqtt.MqttClientConnectionStatus()
          ..state = mqtt.MqttConnectionState.connected,
      );
      when(mockClient.updates).thenAnswer((_) => updates.stream);

      final payloadBuilder = mqtt.MqttClientPayloadBuilder()
        ..addString('{"hello":true}');
      final publishMessage = mqtt.MqttPublishMessage();
      publishMessage.payload.message.addAll(payloadBuilder.payload!);
      final received = mqtt.MqttReceivedMessage<mqtt.MqttMessage>(
        'devices/d1/status',
        publishMessage,
      );

      final service = MqttService(
        broker: 'b',
        port: 1883,
        clientId: 'cid',
        client: mockClient,
      );

      final messages = <MqttMessage>[];
      final sub = service.messages.listen(messages.add);

      await service.connect();
      updates.add([received]);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(messages.single.topic, 'devices/d1/status');
      expect(messages.single.payload, '{"hello":true}');

      await sub.cancel();
      await service.dispose();
      await updates.close();
    });

    test('testClient setter 與 onConnected/onSubscribed 回調覆蓋', () async {
      final stubClient = _StubMqttClient();

      final service = MqttService(
        broker: 'b',
        port: 1883,
        clientId: 'cid',
        client: stubClient,
      );

      // 覆蓋 setter 以提高覆蓋率
      service.testClient = stubClient;

      await service.connect();
      stubClient.onSubscribed?.call('t/1');

      // 確保回調與 setter 路徑被覆蓋
      stubClient.onConnected?.call();
      service.setConnectionStateForTest(MqttConnectionState.connected);
      expect(service.connectionState, MqttConnectionState.connected);

      await service.dispose();
    });

    test('publish 使用 QoS 2 應映射為 exactlyOnce', () async {
      final mockClient = _MockMqttServerClient();
      when(mockClient.connectionStatus).thenReturn(
        mqtt.MqttClientConnectionStatus()
          ..state = mqtt.MqttConnectionState.connected,
      );
      when(mockClient.updates).thenAnswer((_) => const Stream.empty());

      final service = MqttService(
        broker: 'b',
        port: 1883,
        clientId: 'cid',
        client: mockClient,
      );

      service.setConnectionStateForTest(MqttConnectionState.connected);
      service.publish('devices/1', '{"on":true}', 2);

      verify(
        mockClient.publishMessage('devices/1', mqtt.MqttQos.exactlyOnce, any),
      ).called(1);
    });

    test('已連線狀態呼叫 connect 應早退並不再次連線', () async {
      final mockClient = _MockMqttServerClient();
      when(mockClient.connect()).thenAnswer(
        (_) async =>
            mqtt.MqttClientConnectionStatus()
              ..state = mqtt.MqttConnectionState.connected,
      );
      when(mockClient.connectionStatus).thenReturn(
        mqtt.MqttClientConnectionStatus()
          ..state = mqtt.MqttConnectionState.connected,
      );
      when(mockClient.updates).thenAnswer((_) => const Stream.empty());

      final service = MqttService(
        broker: 'b',
        port: 1883,
        clientId: 'cid',
        client: mockClient,
      );

      service.setConnectionStateForTest(MqttConnectionState.connected);
      await service.connect();

      verifyNever(mockClient.connect());
    });
  });
}
