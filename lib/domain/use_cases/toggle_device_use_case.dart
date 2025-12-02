/// 切換設備狀態用例
///
/// 封裝設備開關切換的業務邏輯,包含離線檢查及錯誤處理。
///
library;

import 'package:home_flow/utils/result.dart';

import '../exceptions/domain_exception.dart';
import '../models/enums.dart';
import '../models/device.dart';
import '../repositories/device_repository.dart';

/// 切換設備開關狀態的業務邏輯用例。
///
/// 此 Use Case 封裝了切換設備開關的完整流程,包括:
/// 1. 檢查設備是否存在
/// 2. 驗證設備連線狀態 (離線設備無法操作)
/// 3. 執行切換操作 (開 → 關, 關 → 開)
/// 4. 統一錯誤處理,返回 [Result] 包裝的結果
///
/// 使用 [Result] 型態而非直接拋出例外,使呼叫端能更優雅地處理錯誤。
class ToggleDeviceUseCase {
  /// 建立 [ToggleDeviceUseCase] 實例。
  ///
  /// 參數:
  /// - [_repository] 設備資料儲存庫,用於存取設備資料與執行操作
  ToggleDeviceUseCase(this._repository);

  final DeviceRepository _repository;

  /// 執行設備開關切換。
  ///
  /// 此方法會先檢查設備的連線狀態,只有在線的設備才能被操作。
  /// 離線設備會返回 [ConnectivityException] 錯誤。
  ///
  /// 參數:
  /// - [deviceId] 要切換的設備 ID
  ///
  /// 返回 [Result<Device>]:
  /// - Success: 包含更新後的設備物件,其 [Device.isOn] 狀態已反轉
  /// - Failure: 包含錯誤原因 ([DomainException] 子類別)
  ///
  /// 可能的錯誤:
  /// - [NotFoundException] 設備不存在
  /// - [ConnectivityException] 設備離線或操作失敗
  /// - [ValidationException] 其他驗證錯誤
  ///
  /// 範例:
  /// ```dart
  /// // 在 ViewModel 中使用
  /// final useCase = ref.read(toggleDeviceUseCaseProvider);
  /// final result = await useCase.execute('device-123');
  ///
  /// result.fold(
  ///   onOk: (device) {
  ///     print('設備${device.isOn ? "開啟" : "關閉"}成功');
  ///     state = AsyncValue.data(device);
  ///   },
  ///   onError: (error) {
  ///     if (error is ConnectivityException) {
  ///       showSnackbar('設備離線,無法操作');
  ///     } else {
  ///       showSnackbar('操作失敗: ${error.message}');
  ///     }
  ///   },
  /// );
  /// ```
  Future<Result<Device>> execute(String deviceId) async {
    try {
      final device = await _repository.getDevice(deviceId);
      if (device.connectionStatus == ConnectionStatus.offline) {
        return Result.error(const ConnectivityException('設備離線，無法切換'));
      }
      final updated = await _repository.toggleDevice(deviceId);
      return Result.ok(updated);
    } on DomainException catch (e) {
      return Result.error(e);
    } on Exception catch (e) {
      return Result.error(ValidationException('切換設備失敗', cause: e));
    }
  }
}
