/// 場景 DTO 與 Domain Model 轉換器
///
/// 提供 SceneDto 與 Scene 之間的雙向轉換，包含動作和命令類型的轉換。
library;

import 'package:home_flow/data/models/dto/scene_dto.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/domain/models/scene.dart';

/// 場景 DTO 與 Domain Model 轉換器
///
/// 提供 SceneDto 與 Scene 之間的雙向轉換，包含：
/// - SceneActionDto ↔ SceneAction 轉換
/// - CommandType 枚舉轉換 (String ↔ CommandType)
/// - 巢狀結構處理
class SceneMapper {
  /// 將 SceneActionDto 轉換為 SceneAction 領域模型
  ///
  /// 參數:
  /// - [dto] 場景動作 DTO
  ///
  /// 返回:
  /// - SceneAction 領域模型
  ///
  /// 拋出:
  /// - [ValidationException] 當 command 字串無法轉換為 CommandType 時
  ///
  /// 範例:
  /// ```dart
  /// final dto = SceneActionDto(
  ///   deviceId: 'light-1',
  ///   command: 'toggle',
  ///   payload: {},
  ///   order: 0,
  ///   delayMs: 0,
  /// );
  /// final action = SceneMapper.actionToDomain(dto);
  /// ```
  static SceneAction actionToDomain(SceneActionDto dto) {
    return SceneAction(
      deviceId: dto.deviceId,
      command: _mapCommandType(dto.command),
      payload: Map<String, Object?>.from(dto.payload),
      order: dto.order,
      delayMs: dto.delayMs,
    );
  }

  /// 將 SceneAction 領域模型轉換為 SceneActionDto
  ///
  /// 參數:
  /// - [action] SceneAction 領域模型
  ///
  /// 返回;
  /// - SceneActionDto 資料傳輸物件
  ///
  /// 範例:
  /// ```dart
  /// final action = SceneAction(
  ///   deviceId: 'light-1',
  ///   command: CommandType.toggle,
  ///   order: 0,
  /// );
  /// final dto = SceneMapper.actionFromDomain(action);
  /// ```
  static SceneActionDto actionFromDomain(SceneAction action) {
    return SceneActionDto(
      deviceId: action.deviceId,
      command: action.command.name,
      payload: Map<String, dynamic>.from(action.payload),
      order: action.order,
      delayMs: action.delayMs,
    );
  }

  /// 將 SceneDto 轉換為 Scene 領域模型
  ///
  /// 參數:
  /// - [dto] 場景 DTO
  ///
  /// 返回:
  /// - Scene 領域模型
  ///
  /// 範例:
  /// ```dart
  /// final dto = SceneDto(
  ///   id: 'morning',
  ///   name: '早安模式',
  ///   actions: [actionDto1, actionDto2],
  /// );
  /// final scene = SceneMapper.toDomain(dto);
  /// ```
  static Scene toDomain(SceneDto dto) {
    final actions = dto.actions.map((a) => actionToDomain(a)).toList();

    return Scene(
      id: dto.id,
      name: dto.name,
      description: dto.description,
      actions: actions,
    );
  }

  /// 將 Scene 領域模型轉換為 SceneDto
  ///
  /// 參數:
  /// - [scene] Scene 領域模型
  ///
  /// 返回:
  /// - SceneDto 資料傳輸物件
  ///
  /// 範例:
  /// ```dart
  /// final scene = Scene(
  ///   id: 'morning',
  ///   name: '早安模式',
  ///   actions: [action1, action2],
  /// );
  /// final dto = SceneMapper.fromDomain(scene);
  /// ```
  static SceneDto fromDomain(Scene scene) {
    final actionDtos = scene.actions.map((a) => actionFromDomain(a)).toList();

    return SceneDto(
      id: scene.id,
      name: scene.name,
      description: scene.description,
      actions: actionDtos,
    );
  }

  /// 批量轉換 DTO 列表為 Domain Model 列表
  ///
  /// 參數:
  /// - [dtos] SceneDto 列表
  ///
  /// 返回:
  /// - Scene 列表
  static List<Scene> toDomainList(List<SceneDto> dtos) {
    return dtos.map((dto) => toDomain(dto)).toList();
  }

  /// 批量轉換 Domain Model 列表為 DTO 列表
  ///
  /// 參數:
  /// - [scenes] Scene 列表
  ///
  /// 返回:
  /// - SceneDto 列表
  static List<SceneDto> fromDomainList(List<Scene> scenes) {
    return scenes.map((scene) => fromDomain(scene)).toList();
  }

  /// 將字串轉換為 CommandType 枚舉
  ///
  /// 參數:
  /// - [command] 指令類型字串 (toggle, setLevel, setMode)
  ///
  /// 返回:
  /// - 對應的 CommandType 枚舉
  ///
  /// 拋出:
  /// - [ValidationException] 當遇到未知的指令類型時
  static CommandType _mapCommandType(String command) {
    try {
      return CommandType.values.firstWhere((e) => e.name == command);
    } catch (_) {
      throw ValidationException('未知的指令類型: $command');
    }
  }
}
