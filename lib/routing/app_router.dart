/// GoRouter 路由配置
///
/// 定義應用程式的路由結構,支援認證守衛和頁面轉場動畫
///
/// 使用 [AuthStateNotifier] 的 refreshListenable 實現響應式路由守衛
library;

import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/services/auth/auth_state_notifier.dart';
import '../ui/analytics/widgets/analytics_screen.dart';
import '../ui/auth/widgets/login_screen.dart';
import '../ui/automation/widgets/automation_create_edit_screen.dart';
import '../ui/automation/widgets/automation_detail_screen.dart';
import '../ui/automation/widgets/automation_list_screen.dart';
import '../ui/device_control/widgets/device_control_screen.dart';
import '../ui/device_control/widgets/device_settings_screen.dart';
import '../ui/home/widgets/home_screen.dart';
import '../ui/room/widgets/room_detail_screen.dart';
import '../ui/scene/widgets/scene_create_edit_screen.dart';
import '../ui/scene/widgets/scene_detail_screen.dart';
import '../ui/scene/widgets/scene_list_screen.dart';
import '../ui/settings/widgets/settings_screen.dart';
import '../ui/splash/widgets/splash_screen.dart';
import 'route_guards.dart';
import 'route_paths.dart';
import 'route_transitions.dart';

part 'app_router.g.dart';

/// GoRouter Provider
///
/// 提供應用程式的路由配置實例。
/// 使用 @riverpod 註解自動生成 Provider
///
/// 特性：
/// - 使用 [AuthStateNotifier] 作為 refreshListenable，認證狀態變更時自動重新評估路由
/// - 使用同步的 [RouteGuards.authGuard] 避免阻塞主執行緒
/// - 初始位置設為 Splash 頁面，由 SplashScreen 處理初始化和導航
///
/// 範例:
/// ```dart
/// final router = ref.watch(appRouterProvider);
/// return MaterialApp.router(routerConfig: router);
/// ```
@riverpod
Raw<GoRouter> appRouter(Ref ref) {
  // 監聽 AuthStateNotifier 的變化
  final authStateNotifier = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: true,

    // 使用 refreshListenable 監聽認證狀態變化
    refreshListenable: authStateNotifier,

    // 認證守衛（同步版本）
    redirect: (context, state) => RouteGuards.authGuard(ref, state),

    // 路由配置
    routes: [
      // 啟動畫面
      GoRoute(
        path: RoutePaths.splash,
        name: 'splash',
        pageBuilder: (context, state) =>
            _buildPage(key: 'splash', child: const SplashScreen()),
      ),

      // 登入頁面
      GoRoute(
        path: RoutePaths.login,
        name: 'login',
        pageBuilder: (context, state) =>
            _buildPage(key: 'login', child: const LoginScreen()),
      ),

      // 首頁
      GoRoute(
        path: RoutePaths.home,
        name: 'home',
        pageBuilder: (context, state) =>
            _buildPage(key: 'home', child: const HomeScreen()),
      ),

      // 設備控制頁面 (詳情頁)
      GoRoute(
        path: RoutePaths.deviceControl,
        name: 'deviceControl',
        pageBuilder: (context, state) {
          final deviceId = state.pathParameters[RoutePaths.deviceIdParam]!;
          return _buildPage(
            key: 'device-$deviceId',
            child: DeviceControlScreen(deviceId: deviceId),
            transitionType: RouteType.detail,
          );
        },
      ),

      // 設備設定頁面 (模態頁)
      GoRoute(
        path: RoutePaths.deviceSettings,
        name: 'deviceSettings',
        pageBuilder: (context, state) {
          final deviceId = state.pathParameters[RoutePaths.deviceIdParam]!;
          return _buildPage(
            key: 'device-settings-$deviceId',
            child: DeviceSettingsScreen(deviceId: deviceId),
            transitionType: RouteType.modal,
          );
        },
      ),

      // 房間詳情頁面 (詳情頁)
      GoRoute(
        path: RoutePaths.roomDetail,
        name: 'roomDetail',
        pageBuilder: (context, state) {
          final roomId = state.pathParameters[RoutePaths.roomIdParam]!;
          return _buildPage(
            key: 'room-$roomId',
            child: RoomDetailScreen(roomId: roomId),
            transitionType: RouteType.detail,
          );
        },
      ),

      // 設定頁面 (設定頁)
      GoRoute(
        path: RoutePaths.settings,
        name: 'settings',
        pageBuilder: (context, state) => _buildPage(
          key: 'settings',
          child: const SettingsScreen(),
          transitionType: RouteType.settings,
        ),
      ),

      // 場景列表頁面
      GoRoute(
        path: RoutePaths.scenes,
        name: 'scenes',
        pageBuilder: (context, state) =>
            _buildPage(key: 'scenes', child: const SceneListScreen()),
      ),

      // 場景建立頁面 (必須在 sceneDetail 之前,避免路由衝突)
      GoRoute(
        path: RoutePaths.sceneCreate,
        name: 'sceneCreate',
        pageBuilder: (context, state) => _buildPage(
          key: 'scene-create',
          child: const SceneCreateEditScreen(),
          transitionType: RouteType.modal,
        ),
      ),

      // 場景編輯頁面
      GoRoute(
        path: RoutePaths.sceneEdit,
        name: 'sceneEdit',
        pageBuilder: (context, state) {
          final sceneId = state.pathParameters[RoutePaths.sceneIdParam]!;
          return _buildPage(
            key: 'scene-edit-$sceneId',
            child: SceneCreateEditScreen(sceneId: sceneId),
            transitionType: RouteType.modal,
          );
        },
      ),

      // 場景詳情頁面
      GoRoute(
        path: RoutePaths.sceneDetail,
        name: 'sceneDetail',
        pageBuilder: (context, state) {
          final sceneId = state.pathParameters[RoutePaths.sceneIdParam]!;
          return _buildPage(
            key: 'scene-$sceneId',
            child: SceneDetailScreen(sceneId: sceneId),
            transitionType: RouteType.detail,
          );
        },
      ),

      // 自動化列表頁面
      GoRoute(
        path: RoutePaths.automations,
        name: 'automations',
        pageBuilder: (context, state) =>
            _buildPage(key: 'automations', child: const AutomationListScreen()),
      ),

      // 自動化建立頁面 (必須在 automationDetail 之前,避免路由衝突)
      GoRoute(
        path: RoutePaths.automationCreate,
        name: 'automationCreate',
        pageBuilder: (context, state) => _buildPage(
          key: 'automation-create',
          child: const AutomationCreateEditScreen(),
          transitionType: RouteType.modal,
        ),
      ),

      // 自動化編輯頁面
      GoRoute(
        path: RoutePaths.automationEdit,
        name: 'automationEdit',
        pageBuilder: (context, state) {
          final automationId =
              state.pathParameters[RoutePaths.automationIdParam]!;
          return _buildPage(
            key: 'automation-edit-$automationId',
            child: AutomationCreateEditScreen(automationId: automationId),
            transitionType: RouteType.modal,
          );
        },
      ),

      // 自動化詳情頁面
      GoRoute(
        path: RoutePaths.automationDetail,
        name: 'automationDetail',
        pageBuilder: (context, state) {
          final automationId =
              state.pathParameters[RoutePaths.automationIdParam]!;
          return _buildPage(
            key: 'automation-$automationId',
            child: AutomationDetailScreen(automationId: automationId),
            transitionType: RouteType.detail,
          );
        },
      ),

      // 資料分析頁面
      GoRoute(
        path: RoutePaths.analytics,
        name: 'analytics',
        pageBuilder: (context, state) =>
            _buildPage(key: 'analytics', child: const AnalyticsScreen()),
      ),
    ],

    // 錯誤頁面
    errorPageBuilder: (context, state) => _buildPage(
      key: 'error',
      child: _ErrorPage(error: state.error),
    ),
  );
}

/// 建立帶有轉場動畫的頁面
///
/// 使用 [CustomTransitionPage] 實現不同類型的轉場效果。
///
/// 參數:
/// - [key] 頁面的唯一識別符
/// - [child] 頁面的子 Widget
/// - [transitionType] 轉場類型 (default: primary)
CustomTransitionPage<void> _buildPage({
  required String key,
  required Widget child,
  RouteType transitionType = RouteType.primary,
}) {
  return CustomTransitionPage<void>(
    key: ValueKey(key),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, childWidget) {
      // 委託給 route_transitions.dart 中定義的方法
      return _buildAnimationTransition(
        childWidget: childWidget,
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        transitionType: transitionType,
      );
    },
    transitionDuration: _getAnimationDuration(transitionType),
    reverseTransitionDuration: _getAnimationDuration(transitionType),
  );
}

/// 取得轉場動畫時長
Duration _getAnimationDuration(RouteType type) {
  return switch (type) {
    RouteType.primary => const Duration(milliseconds: 200),
    RouteType.detail => const Duration(milliseconds: 300),
    RouteType.modal => const Duration(milliseconds: 400),
    RouteType.settings => const Duration(milliseconds: 350),
  };
}

/// 構建轉場動畫 Widget
Widget _buildAnimationTransition({
  required Widget childWidget,
  required Animation<double> animation,
  required Animation<double> secondaryAnimation,
  required RouteType transitionType,
}) {
  return switch (transitionType) {
    RouteType.primary => SharedAxisTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      transitionType: SharedAxisTransitionType.horizontal,
      child: childWidget,
    ),
    RouteType.detail => FadeThroughTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: childWidget,
    ),
    RouteType.modal => FadeScaleTransition(
      animation: animation,
      child: childWidget,
    ),
    RouteType.settings => SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: FadeTransition(opacity: animation, child: childWidget),
    ),
  };
}

/// 錯誤頁面
class _ErrorPage extends StatelessWidget {
  final Exception? error;

  const _ErrorPage({this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('錯誤')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('頁面不存在', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            if (error != null)
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go(RoutePaths.home),
              child: const Text('返回首頁'),
            ),
          ],
        ),
      ),
    );
  }
}
