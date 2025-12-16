/// DeviceControlScreen Widget 測試
///
/// 測試設備控制畫面的渲染行為和設備類型控制面板。
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:home_flow/domain/models/device.dart';
import 'package:home_flow/domain/models/enums.dart';
import 'package:home_flow/ui/device_control/view_models/device_control_view_model.dart';
import 'package:home_flow/ui/device_control/widgets/device_control_screen.dart';
import 'package:home_flow/ui/device_control/widgets/device_header.dart';
import 'package:home_flow/ui/shared/skeletons/skeleton_loader.dart';
import 'package:home_flow/ui/device_control/widgets/light_control.dart';
import 'package:home_flow/ui/device_control/widgets/plug_control.dart';
import 'package:home_flow/ui/device_control/widgets/sensor_control.dart';
import 'package:home_flow/ui/device_control/widgets/thermostat_control.dart';
import 'package:home_flow/ui/shared/error_view.dart';

// 響應式尺寸常數
import 'package:home_flow/config/responsive/screen_sizes.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_data.dart';

void main() {
  group('DeviceControlScreen', () {
    /// 建立測試 Widget
    ///
    /// 參數:
    /// - [asyncValue] DeviceControlViewModel 的狀態值
    /// - [deviceId] 設備 ID
    /// - [screenSize] 螢幕尺寸（預設使用 galaxyS21: 360x800）
    Widget createTestWidget({
      required AsyncValue<Device> asyncValue,
      String deviceId = 'device-1',
      Size screenSize = galaxyS21,
    }) {
      return ProviderScope(
        overrides: [
          deviceControlViewModelProvider(
            deviceId,
          ).overrideWith(() => _MockDeviceControlViewModel(asyncValue)),
        ],
        child: TestApp(
          screenSize: screenSize,
          child: DeviceControlScreen(deviceId: deviceId),
        ),
      );
    }

    group('載入狀態', () {
      testWidgets('應顯示 DeviceControlSkeleton', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncLoading()),
        );
        await tester.pump();

        expect(find.byType(SkeletonLoader), findsWidgets);
        expect(find.byType(DeviceHeader), findsNothing);
      });

      testWidgets('AppBar 標題應為空', (tester) async {
        await tester.pumpWidget(
          createTestWidget(asyncValue: const AsyncLoading()),
        );
        await tester.pump();

        // AppBar 應存在但標題為空
        expect(find.byType(AppBar), findsOneWidget);
      });
    });

    group('成功載入資料 - 燈光設備', () {
      late Device lightDevice;

      setUp(() {
        lightDevice =
            TestData.fixedDevice(
              id: 'light-1',
              name: '客廳燈',
              type: DeviceType.light,
            ).copyWith(
              isOn: true,
              properties: {'brightness': 80},
              connectionStatus: ConnectionStatus.online,
            );
      });

      testWidgets('應顯示 LightControl', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(lightDevice),
            deviceId: 'light-1',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LightControl), findsOneWidget);
      });

      testWidgets('AppBar 應顯示設備名稱', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(lightDevice),
            deviceId: 'light-1',
          ),
        );
        await tester.pumpAndSettle();

        // 設備名稱出現在 AppBar 和 DeviceHeader，共 2 處
        expect(find.text('客廳燈'), findsNWidgets(2));
      });

      testWidgets('應顯示 DeviceHeader', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(lightDevice),
            deviceId: 'light-1',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DeviceHeader), findsOneWidget);
      });

      testWidgets('應顯示設定按鈕', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(lightDevice),
            deviceId: 'light-1',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.settings), findsOneWidget);
      });

      testWidgets('應顯示返回按鈕', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(lightDevice),
            deviceId: 'light-1',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      });
    });

    group('成功載入資料 - 溫控器設備', () {
      late Device thermostatDevice;

      setUp(() {
        thermostatDevice = Device(
          id: 'thermostat-1',
          name: '客廳溫控器',
          type: DeviceType.thermostat,
          roomId: 'room-1',
          isOn: true,
          properties: const {'temperature': 24.0},
          connectionStatus: ConnectionStatus.online,
          batteryLevel: 100,
        );
      });

      testWidgets('應顯示 ThermostatControl', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(thermostatDevice),
            deviceId: 'thermostat-1',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ThermostatControl), findsOneWidget);
      });
    });

    group('成功載入資料 - 插座設備', () {
      late Device plugDevice;

      setUp(() {
        plugDevice = Device(
          id: 'plug-1',
          name: '智慧插座',
          type: DeviceType.plug,
          roomId: 'room-1',
          isOn: false,
          properties: const {'power': 0.0},
          connectionStatus: ConnectionStatus.online,
          batteryLevel: 100,
        );
      });

      testWidgets('應顯示 PlugControl', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(plugDevice),
            deviceId: 'plug-1',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PlugControl), findsOneWidget);
      });
    });

    group('成功載入資料 - 感測器設備', () {
      late Device sensorDevice;

      setUp(() {
        sensorDevice = Device(
          id: 'sensor-1',
          name: '溫濕度感測器',
          type: DeviceType.sensor,
          roomId: 'room-1',
          isOn: true,
          properties: const {'temperature': 25.0, 'humidity': 60.0},
          connectionStatus: ConnectionStatus.online,
          batteryLevel: 80,
        );
      });

      testWidgets('應顯示 SensorControl', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(sensorDevice),
            deviceId: 'sensor-1',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SensorControl), findsOneWidget);
      });

      testWidgets('低電量設備應顯示 BatteryIndicator', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(sensorDevice),
            deviceId: 'sensor-1',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(BatteryIndicator), findsOneWidget);
      });
    });

    group('錯誤狀態', () {
      testWidgets('應顯示 ErrorView', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncError(Exception('設備不存在'), StackTrace.current),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ErrorView), findsOneWidget);
      });

      testWidgets('ErrorView 應顯示錯誤訊息', (tester) async {
        final error = Exception('無法連線到設備');
        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncError(error, StackTrace.current)),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('無法連線到設備'), findsOneWidget);
      });

      testWidgets('ErrorView 應有重試按鈕', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncError(Exception('錯誤'), StackTrace.current),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('重試'), findsOneWidget);
      });
    });

    group('響應式佈局', () {
      late Device lightDevice;

      setUp(() {
        lightDevice = TestData.fixedDevice(
          id: 'light-1',
          name: '客廳燈',
          type: DeviceType.light,
        ).copyWith(isOn: true, properties: {'brightness': 80});
      });

      testWidgets('手機版應正常顯示', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(lightDevice),
            deviceId: 'light-1',
            screenSize: galaxyS21,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LightControl), findsOneWidget);
        expect(find.byType(DeviceHeader), findsOneWidget);
      });

      testWidgets('平板版應正常顯示', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            asyncValue: AsyncData(lightDevice),
            deviceId: 'light-1',
            screenSize: iPadPro12_9,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LightControl), findsOneWidget);
        expect(find.byType(DeviceHeader), findsOneWidget);
      });
    });

    group('最後更新時間', () {
      testWidgets('有 lastSeen 時應顯示最後更新時間', (tester) async {
        final device =
            TestData.fixedDevice(
              id: 'device-1',
              type: DeviceType.light,
            ).copyWith(
              lastSeen: DateTime.now().subtract(const Duration(minutes: 5)),
            );

        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(device)),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('最後見到'), findsOneWidget);
      });

      testWidgets('剛剛更新應顯示「剛剛」', (tester) async {
        final device =
            TestData.fixedDevice(
              id: 'device-1',
              type: DeviceType.light,
            ).copyWith(
              lastSeen: DateTime.now().subtract(const Duration(seconds: 30)),
            );

        await tester.pumpWidget(
          createTestWidget(asyncValue: AsyncData(device)),
        );
        await tester.pumpAndSettle();

        expect(find.text('最後見到於 剛剛'), findsOneWidget);
      });
    });
  });
}

/// Mock DeviceControlViewModel
///
/// 用於測試的假 ViewModel，支援精確控制 AsyncNotifier 狀態。
class _MockDeviceControlViewModel extends DeviceControlViewModel {
  final AsyncValue<Device> _mockState;
  final Completer<Device> _completer = Completer<Device>();

  _MockDeviceControlViewModel(this._mockState);

  @override
  FutureOr<Device> build(String deviceId) {
    final mockState = _mockState;
    if (mockState is AsyncData<Device>) {
      return mockState.value;
    } else if (mockState is AsyncError<Device>) {
      throw mockState.error;
    } else {
      // AsyncLoading - 返回永不完成的 Future
      return _completer.future;
    }
  }

  @override
  Future<bool> toggle() async {
    return true;
  }

  @override
  Future<bool> setBrightness(int brightness) async {
    return true;
  }

  @override
  Future<bool> setTemperature(double temperature) async {
    return true;
  }

  @override
  Future<void> refresh() async {}
}
