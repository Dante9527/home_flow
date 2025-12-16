/// RoomCard Widget 測試
///
/// 測試房間卡片和房間列表項的渲染行為。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/domain/models/room.dart';
import 'package:home_flow/ui/home/widgets/room_card.dart';

import '../../helpers/test_app.dart';

void main() {
  group('RoomCard', () {
    /// 建立測試 Widget
    Widget createTestWidget({required Room room, VoidCallback? onTap}) {
      return TestApp(
        child: Scaffold(
          body: SizedBox(
            width: 300,
            height: 200,
            child: RoomCard(room: room, onTap: onTap),
          ),
        ),
      );
    }

    group('基本渲染', () {
      testWidgets('應顯示房間名稱', (tester) async {
        const room = Room(id: 'room-1', name: '客廳');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.text('客廳'), findsOneWidget);
      });

      testWidgets('應顯示設備數量', (tester) async {
        const room = Room(
          id: 'room-1',
          name: '臥室',
          deviceIds: ['device-1', 'device-2', 'device-3'],
        );
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.text('3 個設備'), findsOneWidget);
      });

      testWidgets('無設備時應顯示 0 個設備', (tester) async {
        const room = Room(id: 'room-1', name: '書房');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.text('0 個設備'), findsOneWidget);
      });

      testWidgets('應顯示 Card widget', (tester) async {
        const room = Room(id: 'room-1', name: '客廳');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byType(Card), findsOneWidget);
      });
    });

    group('設備狀態', () {
      testWidgets('應顯示啟用設備數量', (tester) async {
        const room = Room(
          id: 'room-1',
          name: '客廳',
          deviceIds: ['d1', 'd2'],
          activeCount: 2,
        );
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        // 啟用數量
        expect(find.text('2'), findsOneWidget);
        expect(find.byIcon(Icons.power_settings_new), findsOneWidget);
      });

      testWidgets('應顯示離線設備數量', (tester) async {
        const room = Room(
          id: 'room-1',
          name: '廚房',
          deviceIds: ['d1', 'd2', 'd3'],
          offlineCount: 1,
        );
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        // 離線數量
        expect(find.text('1'), findsOneWidget);
        expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      });

      testWidgets('應同時顯示啟用和離線數量', (tester) async {
        const room = Room(
          id: 'room-1',
          name: '臥室',
          deviceIds: ['d1', 'd2', 'd3'],
          activeCount: 2,
          offlineCount: 1,
        );
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.text('2'), findsOneWidget); // 啟用數
        expect(find.text('1'), findsOneWidget); // 離線數
      });
    });

    group('圖示', () {
      testWidgets('客廳應顯示沙發圖示', (tester) async {
        const room = Room(id: 'room-1', name: '客廳', iconKey: 'living_room');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.weekend), findsOneWidget);
      });

      testWidgets('臥室應顯示床圖示', (tester) async {
        const room = Room(id: 'room-1', name: '臥室', iconKey: 'bedroom');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.bed), findsOneWidget);
      });

      testWidgets('廚房應顯示廚房圖示', (tester) async {
        const room = Room(id: 'room-1', name: '廚房', iconKey: 'kitchen');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.kitchen), findsOneWidget);
      });

      testWidgets('浴室應顯示浴室圖示', (tester) async {
        const room = Room(id: 'room-1', name: '浴室', iconKey: 'bathroom');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.bathroom), findsOneWidget);
      });

      testWidgets('辦公室應顯示電腦圖示', (tester) async {
        const room = Room(id: 'room-1', name: '辦公室', iconKey: 'office');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.computer), findsOneWidget);
      });

      testWidgets('未知圖示鍵應顯示預設房屋圖示', (tester) async {
        const room = Room(id: 'room-1', name: '其他空間', iconKey: 'unknown_key');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.home), findsOneWidget);
      });

      testWidgets('空圖示鍵應顯示預設房屋圖示', (tester) async {
        const room = Room(id: 'room-1', name: '空間');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.home), findsOneWidget);
      });
    });

    group('收藏標記', () {
      testWidgets('收藏房間應顯示星星圖示', (tester) async {
        const room = Room(id: 'room-1', name: '客廳', favorite: true);
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.star), findsOneWidget);
      });

      testWidgets('非收藏房間不應顯示星星圖示', (tester) async {
        const room = Room(id: 'room-1', name: '客廳', favorite: false);
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.star), findsNothing);
      });
    });

    group('點擊互動', () {
      testWidgets('點擊卡片應觸發 onTap 回調', (tester) async {
        var tapped = false;
        const room = Room(id: 'room-1', name: '客廳');
        await tester.pumpWidget(
          createTestWidget(room: room, onTap: () => tapped = true),
        );
        await tester.pumpAndSettle();

        // Act
        await tester.tap(find.byType(Card));
        await tester.pumpAndSettle();

        expect(tapped, isTrue);
      });

      testWidgets('onTap 為 null 時點擊不應報錯', (tester) async {
        const room = Room(id: 'room-1', name: '客廳');
        await tester.pumpWidget(createTestWidget(room: room, onTap: null));
        await tester.pumpAndSettle();

        // Act & Assert - 不應拋出例外
        await tester.tap(find.byType(Card));
        await tester.pumpAndSettle();
      });
    });
  });

  group('RoomListTile', () {
    /// 建立測試 Widget
    Widget createTestWidget({required Room room, VoidCallback? onTap}) {
      return TestApp(
        child: Scaffold(
          body: RoomListTile(room: room, onTap: onTap),
        ),
      );
    }

    group('基本渲染', () {
      testWidgets('應顯示房間名稱', (tester) async {
        const room = Room(id: 'room-1', name: '客廳');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.text('客廳'), findsOneWidget);
      });

      testWidgets('應顯示設備數量和啟用數', (tester) async {
        const room = Room(
          id: 'room-1',
          name: '臥室',
          deviceIds: ['d1', 'd2', 'd3'],
          activeCount: 2,
        );
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.text('3 個設備 · 2 啟用'), findsOneWidget);
      });

      testWidgets('應顯示 ListTile widget', (tester) async {
        const room = Room(id: 'room-1', name: '客廳');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byType(ListTile), findsOneWidget);
      });

      testWidgets('應顯示箭頭圖示', (tester) async {
        const room = Room(id: 'room-1', name: '客廳');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      });
    });

    group('圖示', () {
      testWidgets('客廳應顯示沙發圖示', (tester) async {
        const room = Room(id: 'room-1', name: '客廳', iconKey: 'living_room');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.weekend), findsOneWidget);
      });

      testWidgets('車庫應顯示車庫圖示', (tester) async {
        const room = Room(id: 'room-1', name: '車庫', iconKey: 'garage');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.garage), findsOneWidget);
      });

      testWidgets('花園應顯示花園圖示', (tester) async {
        const room = Room(id: 'room-1', name: '花園', iconKey: 'garden');
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.yard), findsOneWidget);
      });
    });

    group('收藏標記', () {
      testWidgets('收藏房間應顯示星星圖示', (tester) async {
        const room = Room(id: 'room-1', name: '客廳', favorite: true);
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.star), findsOneWidget);
      });

      testWidgets('非收藏房間不應顯示星星圖示', (tester) async {
        const room = Room(id: 'room-1', name: '客廳', favorite: false);
        await tester.pumpWidget(createTestWidget(room: room));
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.star), findsNothing);
      });
    });

    group('點擊互動', () {
      testWidgets('點擊列表項應觸發 onTap 回調', (tester) async {
        var tapped = false;
        const room = Room(id: 'room-1', name: '客廳');
        await tester.pumpWidget(
          createTestWidget(room: room, onTap: () => tapped = true),
        );
        await tester.pumpAndSettle();

        // Act
        await tester.tap(find.byType(ListTile));
        await tester.pumpAndSettle();

        expect(tapped, isTrue);
      });
    });
  });
}
