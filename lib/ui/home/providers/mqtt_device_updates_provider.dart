/// MQTT 設備更新 Provider
///
/// 提供設備即時更新的 Stream Provider,監聽 MQTT 設備狀態變更
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/repositories/device_repository_impl.dart';
import '../../../domain/models/device.dart';

part 'mqtt_device_updates_provider.g.dart';

/// MQTT 設備更新 Stream Provider
///
/// 監聽設備 Repository 的 MQTT 更新 Stream,提供即時設備狀態更新。
/// 此 Provider 會自動訂閱 `devices/+/status` 和 `devices/+/telemetry` 主題。
///
/// 範例:
/// ```dart
/// // 在 ViewModel 中監聽設備更新
/// ref.listen(mqttDeviceUpdatesProvider, (_, asyncDevice) {
///   asyncDevice.whenData((device) {
///     // 處理設備更新
///     _updateDeviceInList(device);
///   });
/// });
///
/// // 在 Widget 中使用
/// final deviceUpdates = ref.watch(mqttDeviceUpdatesProvider);
/// deviceUpdates.when(
///   data: (device) => Text('更新: ${device.name}'),
///   loading: () => CircularProgressIndicator(),
///   error: (e, st) => Text('錯誤: $e'),
/// );
/// ```
@riverpod
Stream<Device> mqttDeviceUpdates(Ref ref) async* {
  final deviceRepository = await ref.watch(deviceRepositoryProvider.future);
  yield* deviceRepository.watchDeviceUpdates();
}
