/// RoomDto toString 測試
///
/// 驗證包含關鍵欄位 (name/deviceIds/count) 的描述性輸出。
///
/// ## 測試涵蓋範圍
/// - toString 包含 class 名稱
/// - toString 提及 room 名稱與包含的設備數
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/data/models/dto/room_dto.dart';

void main() {
  test('RoomDto toString 應包含名稱與設備數', () {
    final dto = RoomDto(
      id: 'r1',
      name: '客廳',
      deviceIds: const ['d1', 'd2'],
      favorite: false,
      iconKey: 'living',
      activeCount: 1,
      offlineCount: 0,
    );

    final text = dto.toString();
    expect(text, contains('RoomDto'));
    expect(text, contains('客廳'));
    expect(text, contains('2'));
  });
}
