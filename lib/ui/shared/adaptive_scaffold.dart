/// 響應式主框架
///
/// 根據設備類型自動切換導航模式,提供統一的應用程式框架
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/constants/app_constants.dart';
import '../../config/tokens/ui_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'responsive_builder.dart';

/// 響應式主框架
///
/// 根據設備類型和螢幕方向自動切換導航模式:
/// - 手機: BottomNavigationBar
/// - 平板橫向: NavigationRail
/// - 平板直向: BottomNavigationBar
/// - 桌面: NavigationDrawer
///
/// 參數:
/// - [currentPath] 當前路由路徑,用於高亮導航項
/// - [child] 主內容區域的子元件
///
/// 範例:
/// ```dart
/// ShellRoute(
///   builder: (context, state, child) {
///     return AdaptiveScaffold(
///       currentPath: state.uri.path,
///       child: child,
///     );
///   },
///   routes: [...],
/// )
/// ```
class AdaptiveScaffold extends StatelessWidget {
  /// 當前路由路徑
  final String currentPath;

  /// 主內容區域的子元件
  final Widget child;

  const AdaptiveScaffold({
    super.key,
    required this.currentPath,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobile: (context) =>
          _MobileScaffold(currentPath: currentPath, child: child),
      tablet: (context) =>
          _TabletScaffold(currentPath: currentPath, child: child),
      desktop: (context) =>
          _DesktopScaffold(currentPath: currentPath, child: child),
    );
  }
}

/// 導航目的地定義
class _NavigationDestination {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String path;

  const _NavigationDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.path,
  });
}

/// 導航目的地列表（基礎資料，不包含標籤）
const _baseDestinations = [
  _NavigationDestination(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    label: 'navHome',
    path: '/',
  ),
  _NavigationDestination(
    icon: Icons.lightbulb_outline,
    selectedIcon: Icons.lightbulb,
    label: 'navScenes',
    path: '/scenes',
  ),
  _NavigationDestination(
    icon: Icons.auto_awesome_outlined,
    selectedIcon: Icons.auto_awesome,
    label: 'navAutomations',
    path: '/automations',
  ),
  _NavigationDestination(
    icon: Icons.analytics_outlined,
    selectedIcon: Icons.analytics,
    label: 'navAnalytics',
    path: '/analytics',
  ),
  _NavigationDestination(
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    label: 'navSettings',
    path: '/settings',
  ),
];

/// 取得當前選中的導航索引
///
/// 參數:
/// - [path] 當前路由路徑
///
/// 返回:
/// - 對應的導航索引，若無匹配則返回 0（首頁）
int _getSelectedIndex(String path) {
  // 精確匹配優先
  for (var i = 0; i < _baseDestinations.length; i++) {
    if (path == _baseDestinations[i].path) {
      return i;
    }
  }

  // 前綴匹配（用於子路由，反向遍歷優先匹配更長的路徑）
  for (var i = _baseDestinations.length - 1; i >= 0; i--) {
    if (path.startsWith(_baseDestinations[i].path) &&
        _baseDestinations[i].path != '/') {
      return i;
    }
  }

  // 預設返回首頁
  return 0;
}

/// 取得本地化的導航目的地列表
///
/// 參數:
/// - [context] BuildContext
///
/// 返回:
/// - 本地化後的導航目的地列表
List<_NavigationDestination> _getLocalizedDestinations(BuildContext context) {
  final s = AppLocalizations.of(context);

  return [
    _NavigationDestination(
      icon: _baseDestinations[0].icon,
      selectedIcon: _baseDestinations[0].selectedIcon,
      label: s.navHome,
      path: _baseDestinations[0].path,
    ),
    _NavigationDestination(
      icon: _baseDestinations[1].icon,
      selectedIcon: _baseDestinations[1].selectedIcon,
      label: s.navScenes,
      path: _baseDestinations[1].path,
    ),
    _NavigationDestination(
      icon: _baseDestinations[2].icon,
      selectedIcon: _baseDestinations[2].selectedIcon,
      label: s.navAutomations,
      path: _baseDestinations[2].path,
    ),
    _NavigationDestination(
      icon: _baseDestinations[3].icon,
      selectedIcon: _baseDestinations[3].selectedIcon,
      label: s.navAnalytics,
      path: _baseDestinations[3].path,
    ),
    _NavigationDestination(
      icon: _baseDestinations[4].icon,
      selectedIcon: _baseDestinations[4].selectedIcon,
      label: s.navSettings,
      path: _baseDestinations[4].path,
    ),
  ];
}

/// 處理導航項選擇
void _onDestinationSelected(BuildContext context, int index) {
  if (index < _baseDestinations.length) {
    context.go(_baseDestinations[index].path);
  }
}

/// 手機版框架
///
/// 使用 BottomNavigationBar 作為導航。
class _MobileScaffold extends StatelessWidget {
  final String currentPath;
  final Widget child;

  const _MobileScaffold({required this.currentPath, required this.child});

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _getSelectedIndex(currentPath);
    final destinations = _getLocalizedDestinations(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) =>
            _onDestinationSelected(context, index),
        destinations: destinations
            .map(
              (dest) => NavigationDestination(
                icon: Icon(dest.icon),
                selectedIcon: Icon(dest.selectedIcon),
                label: dest.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

/// 平板版框架
///
/// 橫向時使用 NavigationRail,直向時使用 BottomNavigationBar。
class _TabletScaffold extends StatelessWidget {
  final String currentPath;
  final Widget child;

  const _TabletScaffold({required this.currentPath, required this.child});

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;

    if (isLandscape) {
      return _buildRailLayout(context);
    } else {
      return _MobileScaffold(currentPath: currentPath, child: child);
    }
  }

  Widget _buildRailLayout(BuildContext context) {
    final selectedIndex = _getSelectedIndex(currentPath);
    final destinations = _getLocalizedDestinations(context);

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) =>
                _onDestinationSelected(context, index),
            labelType: NavigationRailLabelType.all,
            destinations: destinations
                .map(
                  (dest) => NavigationRailDestination(
                    icon: Icon(dest.icon),
                    selectedIcon: Icon(dest.selectedIcon),
                    label: Text(dest.label),
                  ),
                )
                .toList(),
          ),
          VerticalDivider(thickness: borderWidthThin, width: borderWidthThin),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// 桌面版框架
///
/// 使用 NavigationDrawer 作為側邊導航。
class _DesktopScaffold extends StatelessWidget {
  final String currentPath;
  final Widget child;

  const _DesktopScaffold({required this.currentPath, required this.child});

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _getSelectedIndex(currentPath);
    final theme = Theme.of(context);
    final destinations = _getLocalizedDestinations(context);

    return Scaffold(
      body: Row(
        children: [
          // 側邊導航
          SizedBox(
            width: navigationDrawerWidth,
            child: Column(
              children: [
                // 標題區域
                Container(
                  height: headerHeight,
                  padding: const EdgeInsets.symmetric(horizontal: spacingBase),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    appName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: fontWeightBold,
                    ),
                  ),
                ),
                const Divider(height: dividerHeightThin),
                // 導航項目
                Expanded(
                  child: ListView.builder(
                    itemCount: destinations.length,
                    itemBuilder: (context, index) {
                      final dest = destinations[index];
                      final isSelected = index == selectedIndex;

                      return ListTile(
                        leading: Icon(
                          isSelected ? dest.selectedIcon : dest.icon,
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                        ),
                        title: Text(
                          dest.label,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                        selected: isSelected,
                        selectedTileColor: theme.colorScheme.primaryContainer
                            .withValues(alpha: opacityMedium),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(radiusMedium),
                        ),
                        onTap: () => _onDestinationSelected(context, index),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          VerticalDivider(thickness: borderWidthThin, width: borderWidthThin),
          // 主內容區域
          Expanded(child: child),
        ],
      ),
    );
  }
}
