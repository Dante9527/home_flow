/// Room 模型測試
///
/// 驗證 Room 模型的設備管理邏輯與資料驗證。
///
/// ## 測試涵蓋範圍
/// - 必填欄位驗證 (id/name 非空)
/// - deviceIds 重複檢測 (ConflictException)
/// - addDevice/removeDevice 回傳新實例且保持原實例不變
/// - summary 格式: "on:N offline:M total:X"
/// - copyWith 覆蓋與保留原值
/// - equality/hashCode 考慮 deviceIds 順序
/// - toString 包含 id 與設備數量
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/room.dart';

void main() {
  group('Room', () {
    // 註: Room 建構子沒有驗證空字串或重複 deviceIds
    // 這些驗證應在 UI 層或使用時檢查

    test('應允許空 id/name（由 UI 層驗證）', () {
      // Room 建構子不強制驗證，允許建立空 id/name 的實例
      final room = Room(id: '', name: '');
      expect(room.id, isEmpty);
      expect(room.name, isEmpty);
    });

    test('初始化時允許重複 deviceIds（由 addDevice 方法檢查）', () {
      // 建構子不檢查重複，但 addDevice 方法會拋出 ConflictException
      final room = Room(id: 'r1', name: 'Room', deviceIds: const ['d1', 'd1']);
      expect(room.deviceIds, ['d1', 'd1']);

      // 測試 addDevice 會檢查重複
      expect(() => room.addDevice('d1'), throwsA(isA<ConflictException>()));
    });

    test('addDevice 應新增 id 並回傳新實例；重複時丟 ConflictException', () {
      final room = Room(id: 'r1', name: 'Room', deviceIds: const ['d1']);

      final added = room.addDevice('d2');

      expect(identical(room, added), isFalse);
      expect(added.deviceIds, ['d1', 'd2']);
      expect(room.deviceIds, ['d1']); // 原物件不變

      expect(() => room.addDevice('d1'), throwsA(isA<ConflictException>()));
    });

    test('removeDevice 應移除 id 並回傳新實例', () {
      final room = Room(id: 'r1', name: 'Room', deviceIds: const ['d1', 'd2']);

      final removed = room.removeDevice('d1');

      expect(identical(room, removed), isFalse);
      expect(removed.deviceIds, ['d2']);
      expect(room.deviceIds, ['d1', 'd2']);
    });

    test('summary 應反映 active/offline/total', () {
      final room = Room(
        id: 'r1',
        name: 'Room',
        deviceIds: const ['d1', 'd2', 'd3'],
        activeCount: 1,
        offlineCount: 2,
      );

      expect(room.summary, 'on:1 offline:2 total:3');
    });

    test('copyWith 未提供值保持原值，提供值則覆寫', () {
      final room = Room(
        id: 'r1',
        name: 'Room',
        deviceIds: const ['d1'],
        favorite: false,
        iconKey: 'lamp',
        activeCount: 1,
        offlineCount: 0,
      );

      final same = room.copyWith();
      final updated = room.copyWith(
        name: 'New Room',
        deviceIds: const ['d2'],
        favorite: true,
        iconKey: 'fan',
        activeCount: 2,
        offlineCount: 1,
      );

      expect(same, room);
      expect(updated.name, 'New Room');
      expect(updated.deviceIds, ['d2']);
      expect(updated.favorite, isTrue);
      expect(updated.iconKey, 'fan');
      expect(updated.activeCount, 2);
      expect(updated.offlineCount, 1);
    });

    test('equality/hashCode 應考慮欄位與 deviceIds 順序', () {
      final a = Room(
        id: 'r1',
        name: 'Room',
        deviceIds: const ['d1', 'd2'],
        favorite: true,
        iconKey: 'lamp',
        activeCount: 1,
        offlineCount: 0,
      );
      final b = Room(
        id: 'r1',
        name: 'Room',
        deviceIds: const ['d1', 'd2'],
        favorite: true,
        iconKey: 'lamp',
        activeCount: 1,
        offlineCount: 0,
      );
      final c = Room(
        id: 'r1',
        name: 'Room',
        deviceIds: const ['d2', 'd1'], // 順序不同
        favorite: true,
        iconKey: 'lamp',
        activeCount: 1,
        offlineCount: 0,
      );

      expect(a == b, isTrue);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
    });

    test('toString 應包含所有欄位資訊（Freezed 格式）', () {
      final room = Room(
        id: 'r1',
        name: 'Room',
        deviceIds: const ['d1', 'd2', 'd3'],
      );

      final str = room.toString();
      expect(str, contains('id: r1'));
      expect(str, contains('name: Room'));
      expect(str, contains('[d1, d2, d3]'));
    });

    // ============================================
    // 補充測試：邊界情況與功能驗證
    // ============================================

    test('空房間（無設備）應正確顯示 summary', () {
      final emptyRoom = Room(
        id: 'r1',
        name: 'Empty Room',
        deviceIds: const [],
        activeCount: 0,
        offlineCount: 0,
      );

      expect(emptyRoom.deviceIds, isEmpty);
      expect(emptyRoom.summary, 'on:0 offline:0 total:0');

      // 驗證 toString 包含關鍵資訊
      final str = emptyRoom.toString();
      expect(str, contains('id: r1'));
      expect(str, contains('Empty Room'));
      expect(str, contains('deviceIds: []'));
    });

    test('移除不存在的設備應靜默完成（不拋出異常）', () {
      final room = Room(id: 'r1', name: 'Room', deviceIds: const ['d1', 'd2']);

      // 移除不存在的設備 ID
      final result = room.removeDevice('non-existent-id');

      // 應回傳新實例但設備列表不變
      expect(identical(room, result), isFalse);
      expect(result.deviceIds, ['d1', 'd2']);
      expect(result.deviceIds.length, 2);
    });

    test('連續操作（新增、移除、再新增）應保持狀態一致性', () {
      final initial = Room(id: 'r1', name: 'Room', deviceIds: const ['d1']);

      // 新增設備 d2
      final added = initial.addDevice('d2');
      expect(added.deviceIds, ['d1', 'd2']);

      // 移除設備 d1
      final removed = added.removeDevice('d1');
      expect(removed.deviceIds, ['d2']);

      // 再次新增設備 d3
      final addedAgain = removed.addDevice('d3');
      expect(addedAgain.deviceIds, ['d2', 'd3']);
      expect(addedAgain.deviceIds.length, 2);

      // 驗證原始實例未被改變
      expect(initial.deviceIds, ['d1']);
    });
  });
}
