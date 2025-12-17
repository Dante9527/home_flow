/// HomeFlow 智慧家庭控制應用程式入口點
///
/// 初始化 Flutter 應用程式、Riverpod 狀態管理,並載入主要的 App Widget
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/automation_repository_impl.dart';
import 'data/repositories/device_repository_impl.dart';
import 'data/repositories/fake_auth_repository.dart';
import 'data/repositories/fake_automation_repository.dart';
import 'data/repositories/fake_device_repository.dart';
import 'data/repositories/fake_room_repository.dart';
import 'data/repositories/fake_scene_repository.dart';
import 'data/repositories/room_repository_impl.dart';
import 'data/repositories/scene_repository_impl.dart';
import 'data/services/local/hive_service.dart';
import 'data/services/local/sqlite_service.dart';
import 'data/services/local/token_storage_service.dart';

/// 應用程式主入口
///
/// 初始化順序:
/// 1. Flutter 綁定初始化
/// 2. Riverpod ProviderScope 包裝 (Debug 模式使用 Fake Repository)
/// 3. 載入 HomeFlowApp
///
/// 開發模式測試帳號:
/// - Email: test@example.com
/// - 密碼: password123
Future<void> main() async {
  // 確保 Flutter 綁定已初始化
  WidgetsFlutterBinding.ensureInitialized();

  // 啟動應用程式
  runApp(
    ProviderScope(
      overrides: [
        // Debug 模式使用 Fake Repository (不需要後端)
        if (kDebugMode) ...[
          // 認證（注入持久化依賴）
          authRepositoryProvider.overrideWith((ref) async {
            final tokenStorage = await ref.watch(
              tokenStorageServiceProvider.future,
            );
            final hive = await ref.watch(hiveServiceProvider.future);
            final sqlite = await ref.watch(sqliteServiceProvider.future);
            return FakeAuthRepository(tokenStorage, hive, sqlite);
          }),
          // 設備 (異步 Provider)
          deviceRepositoryProvider.overrideWith(
            (_) async => FakeDeviceRepository(),
          ),
          // 房間 (異步 Provider)
          roomRepositoryProvider.overrideWith(
            (_) async => FakeRoomRepository(),
          ),
          // 場景 (異步 Provider)
          sceneRepositoryProvider.overrideWith(
            (_) async => FakeSceneRepository(),
          ),
          // 自動化 (異步 Provider)
          automationRepositoryProvider.overrideWith(
            (_) async => FakeAutomationRepository(),
          ),
        ],
      ],
      child: const HomeFlowApp(),
    ),
  );
}
