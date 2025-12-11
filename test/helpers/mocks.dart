import 'package:mockito/annotations.dart';
import 'package:home_flow/data/services/api/api_service.dart';
import 'package:home_flow/data/services/mqtt/mqtt_service.dart';
import 'package:home_flow/data/services/local/cache_service.dart';
import 'package:home_flow/data/services/local/token_storage_service.dart';
import 'package:home_flow/domain/repositories/device_repository.dart';
import 'package:home_flow/domain/repositories/room_repository.dart';
import 'package:home_flow/domain/repositories/scene_repository.dart';
import 'package:home_flow/domain/repositories/automation_repository.dart';
import 'package:home_flow/domain/repositories/auth_repository.dart';

/// 集中管理所有 Mock 生成
///
/// 使用方式：
/// 1. 在此檔案定義所有需要 mock 的類別
/// 2. 執行: `flutter pub run build_runner build --delete-conflicting-outputs`
/// 3. 在測試中導入: `import 'package:home_flow/test/helpers/mocks.mocks.dart';`
///
/// 範例：
/// ```dart
/// import 'package:home_flow/test/helpers/mocks.mocks.dart';
///
/// void main() {
///   late MockDeviceRepository mockRepository;
///
///   setUp(() {
///     mockRepository = MockDeviceRepository();
///   });
///
///   test('example', () async {
///     when(mockRepository.getDevices())
///         .thenAnswer((_) async => [testDevice]);
///
///     final devices = await mockRepository.getDevices();
///     expect(devices, hasLength(1));
///   });
/// }
/// ```
@GenerateMocks([
  // ============================================
  // Services (Data Layer)
  // ============================================
  /// API HTTP 服務
  ApiService,

  /// MQTT 即時通訊服務
  MqttService,

  /// 本地快取服務
  CacheService,

  /// Token 儲存服務
  TokenStorageService,

  // ============================================
  // Repositories (Domain Layer Interfaces)
  // ============================================
  /// 設備儲存庫介面
  DeviceRepository,

  /// 房間儲存庫介面
  RoomRepository,

  /// 場景儲存庫介面
  SceneRepository,

  /// 自動化儲存庫介面
  AutomationRepository,

  /// 認證儲存庫介面
  AuthRepository,
])
void main() {
  // 此檔案用於生成 Mock 類別，無需實際執行
  // 執行 `flutter pub run build_runner build` 後會自動生成 mocks.mocks.dart
}
