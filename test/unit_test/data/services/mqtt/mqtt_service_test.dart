/// MqttService 基礎行為測試
///
/// 確保在未連線狀態時的安全操作與 QoS 映射的 no-op 邏輯
///
/// ## 測試涵蓋範圍
/// - 初始狀態為 disconnected 且 subscribe/publish/unsubscribe 不會拋出錯誤
/// - QoS 0/1/2 以及預設值的 subscribe/publish 皆由 _mapQos 處理並回傳正常
library;

import 'package:home_flow/data/services/mqtt/mqtt_service.dart';
import 'package:test/test.dart';

void main() {
  group('MqttService', () {
    test('初始為斷線狀態並可安全呼叫基本操作', () async {
      final service = MqttService(
        broker: 'test-broker',
        port: 1883,
        clientId: 'test-client',
      );

      expect(service.connectionState, MqttConnectionState.disconnected);
      expect(service.isConnected, isFalse);

      // 未連線時應為 no-op，不應丟出例外
      expect(() => service.subscribe('devices/#', 1), returnsNormally);
      expect(
        () => service.publish('devices/1', '{"on":true}', 0),
        returnsNormally,
      );
      expect(() => service.unsubscribe('devices/1'), returnsNormally);

      await service.disconnect();
      await service.dispose();
    });

    test('QoS 映射涵蓋 0/1/2 以及預設值', () async {
      final service = MqttService(
        broker: 'test-broker',
        port: 1883,
        clientId: 'test-client',
      );

      // 不同 QoS 參數應皆為 no-op，確保 _mapQos 分支覆蓋
      expect(() => service.subscribe('devices/low', 0), returnsNormally);
      expect(() => service.subscribe('devices/normal', 1), returnsNormally);
      expect(() => service.subscribe('devices/high', 2), returnsNormally);
      expect(() => service.subscribe('devices/default', -1), returnsNormally);

      expect(() => service.publish('devices/low', '{}', 0), returnsNormally);
      expect(() => service.publish('devices/normal', '{}', 1), returnsNormally);
      expect(() => service.publish('devices/high', '{}', 2), returnsNormally);
      expect(
        () => service.publish('devices/default', '{}', 99),
        returnsNormally,
      );

      await service.disconnect();
      await service.dispose();
    });
  });
}
