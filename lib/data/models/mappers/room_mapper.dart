/// 房間 DTO 與 Domain Model 轉換器
///
/// 提供 RoomDto 與 Room 之間的雙向轉換，所有欄位為 1:1 簡單對應。
library;

import 'package:home_flow/data/models/dto/room_dto.dart';
import 'package:home_flow/domain/models/room.dart';

/// 房間 DTO 與 Domain Model 轉換器
///
/// 提供 RoomDto 與 Room 之間的雙向轉換。
/// 所有欄位為 1:1 簡單對應，無複雜轉換邏輯。
class RoomMapper {
  /// 將 RoomDto 轉換為 Room 領域模型
  ///
  /// 參數:
  /// - [dto] 資料傳輸物件
  ///
  /// 返回:
  /// - Room 領域模型
  ///
  /// 範例:
  /// ```dart
  /// final dto = RoomDto(
  ///   id: 'r1',
  ///   name: '客廳',
  ///   deviceIds: ['d1', 'd2'],
  ///   favorite: true,
  ///   activeCount: 2,
  ///   offlineCount: 0,
  /// );
  /// final room = RoomMapper.toDomain(dto);
  /// ```
  static Room toDomain(RoomDto dto) {
    return Room(
      id: dto.id,
      name: dto.name,
      deviceIds: List<String>.from(dto.deviceIds),
      favorite: dto.favorite,
      iconKey: dto.iconKey,
      activeCount: dto.activeCount,
      offlineCount: dto.offlineCount,
    );
  }

  /// 將 Room 領域模型轉換為 RoomDto
  ///
  /// 參數:
  /// - [room] Room 領域模型
  ///
  /// 返回:
  /// - RoomDto 資料傳輸物件
  ///
  /// 範例:
  /// ```dart
  /// final room = Room(
  ///   id: 'r1',
  ///   name: '客廳',
  ///   deviceIds: ['d1', 'd2'],
  ///   favorite: true,
  ///   activeCount: 2,
  ///   offlineCount: 0,
  /// );
  /// final dto = RoomMapper.fromDomain(room);
  /// ```
  static RoomDto fromDomain(Room room) {
    return RoomDto(
      id: room.id,
      name: room.name,
      deviceIds: List<String>.from(room.deviceIds),
      favorite: room.favorite,
      iconKey: room.iconKey,
      activeCount: room.activeCount,
      offlineCount: room.offlineCount,
    );
  }

  /// 批量轉換 DTO 列表為 Domain Model 列表
  ///
  /// 參數:
  /// - [dtos] RoomDto 列表
  ///
  /// 返回:
  /// - Room 列表
  ///
  /// 範例:
  /// ```dart
  /// final dtos = [dto1, dto2, dto3];
  /// final rooms = RoomMapper.toDomainList(dtos);
  /// ```
  static List<Room> toDomainList(List<RoomDto> dtos) {
    return dtos.map((dto) => toDomain(dto)).toList();
  }

  /// 批量轉換 Domain Model 列表為 DTO 列表
  ///
  /// 參數:
  /// - [rooms] Room 列表
  ///
  /// 返回:
  /// - RoomDto 列表
  ///
  /// 範例:
  /// ```dart
  /// final rooms = [room1, room2, room3];
  /// final dtos = RoomMapper.fromDomainList(rooms);
  /// ```
  static List<RoomDto> fromDomainList(List<Room> rooms) {
    return rooms.map((room) => fromDomain(room)).toList();
  }
}
