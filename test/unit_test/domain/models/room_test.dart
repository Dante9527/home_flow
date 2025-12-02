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
///
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/exceptions/domain_exception.dart';
import 'package:home_flow/domain/models/room.dart';

void main() {
  group('Room', () {
    test('空 id/name 應觸發 AssertionError', () {
      expect(
        () => Room(id: '', name: 'Living'),
        throwsA(isA<AssertionError>()),
      );
      expect(() => Room(id: 'r1', name: ''), throwsA(isA<AssertionError>()));
    });

    test('初始化時 deviceIds 重複應丟 ConflictException', () {
      expect(
        () => Room(id: 'r1', name: 'Room', deviceIds: const ['d1', 'd1']),
        throwsA(isA<ConflictException>()),
      );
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

    test('toString 應包含 id 與設備數量', () {
      final room = Room(
        id: 'r1',
        name: 'Room',
        deviceIds: const ['d1', 'd2', 'd3'],
      );

      expect(room.toString(), 'Room(r1, 3 devices)');
    });
  });
}
