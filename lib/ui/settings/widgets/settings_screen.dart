/// 設定頁面
///
/// 提供應用程式設定選項，包含主題切換、通知設定、帳號管理等功能
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_flow/ui/settings/providers/theme_mode_provider.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/tokens/ui_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/route_paths.dart';
import '../../shared/adaptive_scaffold.dart';
import '../../shared/confirm_dialog.dart';
import '../../shared/section_header.dart';
import '../providers/locale_provider.dart';
import '../view_models/settings_view_model.dart';

/// 設定頁面
///
/// 使用 [AdaptiveScaffold] 包裝以支援響應式導航。
class SettingsScreen extends ConsumerWidget {
  /// 建立設定頁面
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AdaptiveScaffold(
      currentPath: RoutePaths.settings,
      child: const _SettingsContent(),
    );
  }
}

/// 設定頁面內容
class _SettingsContent extends ConsumerWidget {
  const _SettingsContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsViewModelProvider);
    final s = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.settingsTitle)),
      body: ListView(
        children: [
          // 外觀設定區塊
          SectionHeader(title: s.settingsAppearance),
          _ThemeSettingsSection(),

          // 語言設定區塊
          SectionHeader(title: s.settingsLanguage),
          _LanguageSettingsSection(),

          // 通知設定區塊
          SectionHeader(title: s.settingsNotifications),
          _NotificationSettingsSection(settings: settings),

          // 帳號設定區塊
          SectionHeader(title: s.settingsAccount),
          _AccountSettingsSection(),

          // 關於區塊
          SectionHeader(title: s.settingsAboutTitle),
          _AboutSection(),
        ],
      ),
    );
  }
}

/// 主題設定區塊
class _ThemeSettingsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final s = AppLocalizations.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: spacingBase,
        vertical: spacingSmall,
      ),
      child: RadioGroup<ThemeMode>(
        groupValue: themeMode,
        onChanged: (value) {
          if (value != null) {
            ref.read(themeModeProvider.notifier).setThemeMode(value);
          }
        },
        child: Column(
          children: [
            RadioListTile<ThemeMode>(
              title: Text(s.settingsAutoTheme),
              subtitle: Text(s.settingsAutoThemeDescription),
              value: ThemeMode.system,
              secondary: const Icon(Icons.settings_suggest_outlined),
            ),
            const Divider(height: dividerHeightThin),
            RadioListTile<ThemeMode>(
              title: Text(s.settingsThemeLight),
              subtitle: Text(s.settingsThemeLightDescription),
              value: ThemeMode.light,
              secondary: const Icon(Icons.light_mode_outlined),
            ),
            const Divider(height: dividerHeightThin),
            RadioListTile<ThemeMode>(
              title: Text(s.settingsDark),
              subtitle: Text(s.settingsThemeDarkDescription),
              value: ThemeMode.dark,
              secondary: const Icon(Icons.dark_mode_outlined),
            ),
          ],
        ),
      ),
    );
  }
}

/// 語言設定區塊
class _LanguageSettingsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeAsync = ref.watch(localeProvider);
    final s = AppLocalizations.of(context);

    return localeAsync.when(
      data: (currentLocale) {
        return Card(
          margin: const EdgeInsets.symmetric(
            horizontal: spacingBase,
            vertical: spacingSmall,
          ),
          child: RadioGroup<Locale?>(
            groupValue: currentLocale,
            onChanged: (value) {
              ref.read(localeProvider.notifier).setLocale(value);
            },
            child: Column(
              children: [
                RadioListTile<Locale?>(
                  title: Text(s.settingsLanguageSystemDefault),
                  value: null,
                  secondary: const Icon(Icons.public),
                ),
                const Divider(height: dividerHeightThin),
                RadioListTile<Locale?>(
                  title: Text(s.settingsLanguageZhTW),
                  value: const Locale('zh', 'TW'),
                  secondary: const Icon(Icons.language),
                ),
                const Divider(height: dividerHeightThin),
                RadioListTile<Locale?>(
                  title: Text(s.settingsLanguageEnUS),
                  value: const Locale('en'),
                  secondary: const Icon(Icons.language),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Card(
        margin: EdgeInsets.symmetric(
          horizontal: spacingBase,
          vertical: spacingSmall,
        ),
        child: Padding(
          padding: EdgeInsets.all(spacingBase),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, _) => Card(
        margin: const EdgeInsets.symmetric(
          horizontal: spacingBase,
          vertical: spacingSmall,
        ),
        child: Padding(
          padding: const EdgeInsets.all(spacingBase),
          child: Text('Error loading language: $error'),
        ),
      ),
    );
  }
}

/// 通知設定區塊
class _NotificationSettingsSection extends ConsumerWidget {
  final SettingsState settings;

  const _NotificationSettingsSection({required this.settings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppLocalizations.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: spacingBase,
        vertical: spacingSmall,
      ),
      child: Column(
        children: [
          SwitchListTile(
            title: Text(s.settingsNotificationEnabled),
            subtitle: Text(s.settingsNotificationDescription),
            value: settings.notificationsEnabled,
            onChanged: (value) {
              ref
                  .read(settingsViewModelProvider.notifier)
                  .toggleNotifications();
            },
            secondary: const Icon(Icons.notifications_outlined),
          ),
          if (settings.notificationsEnabled) ...[
            const Divider(height: dividerHeightThin),
            SwitchListTile(
              title: Text(s.settingsNotificationDeviceAlerts),
              value: settings.deviceAlerts,
              onChanged: (value) {
                ref
                    .read(settingsViewModelProvider.notifier)
                    .toggleDeviceAlerts();
              },
            ),
            const Divider(height: dividerHeightThin),
            SwitchListTile(
              title: Text(s.settingsNotificationAutomationAlerts),
              value: settings.automationAlerts,
              onChanged: (value) {
                ref
                    .read(settingsViewModelProvider.notifier)
                    .toggleAutomationAlerts();
              },
            ),
            const Divider(height: dividerHeightThin),
            SwitchListTile(
              title: Text(s.settingsNotificationEnergyAlerts),
              value: settings.energyAlerts,
              onChanged: (value) {
                ref
                    .read(settingsViewModelProvider.notifier)
                    .toggleEnergyAlerts();
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// 帳號設定區塊
class _AccountSettingsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: spacingBase,
        vertical: spacingSmall,
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(s.settingsProfile),
            subtitle: Text(s.settingsProfileDescription),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showAccountInfo(context);
            },
          ),
          const Divider(height: dividerHeightThin),
          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text(
              s.settingsLogout,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: () async {
              final confirmed = await showConfirmDialog(
                context,
                title: s.settingsLogout,
                message: s.settingsLogoutConfirm,
                confirmText: s.settingsLogout,
                isDangerous: true,
              );

              if (confirmed == true && context.mounted) {
                await ref.read(settingsViewModelProvider.notifier).logout();
                if (context.mounted) {
                  context.go(RoutePaths.login);
                }
              }
            },
          ),
        ],
      ),
    );
  }

  void _showAccountInfo(BuildContext context) {
    final s = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.settingsProfile),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(s.settingsEmail, 'user@example.com'),
            const SizedBox(height: spacingMedium),
            _buildInfoRow(s.settingsAccountType, s.settingsAccountTypeStandard),
            const SizedBox(height: spacingMedium),
            _buildInfoRow(
              s.settingsRegistrationDate,
              _formatRegistrationDate(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.close),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            label,
            style: const TextStyle(fontWeight: fontWeightSemiBold),
          ),
        ),
        Expanded(child: Text(value)),
      ],
    );
  }

  /// 格式化模擬的註冊日期 (約 [cacheCleanupDays] 天前)
  String _formatRegistrationDate() {
    final registrationDate = DateTime.now().subtract(
      const Duration(days: cacheCleanupDays),
    );
    return '${registrationDate.year}-${registrationDate.month.toString().padLeft(2, '0')}-${registrationDate.day.toString().padLeft(2, '0')}';
  }
}

/// 關於區塊
class _AboutSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: spacingBase,
        vertical: spacingSmall,
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(s.settingsAbout),
            subtitle: Text('${s.settingsAppVersion} $appVersion'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showAboutDialog(context);
            },
          ),
          const Divider(height: dividerHeightThin),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(s.settingsTerms),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showTermsDialog(context);
            },
          ),
          const Divider(height: dividerHeightThin),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(s.settingsPrivacy),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              _showPrivacyDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.home, color: theme.colorScheme.primary),
            const SizedBox(width: spacingMedium),
            Text(appName),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${s.settingsAppVersion} $appVersion'),
            const SizedBox(height: spacingMedium),
            Text(s.settingsAboutDescription),
            const SizedBox(height: spacingMedium),
            Text(
              s.settingsAboutFeatures,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text('• ${s.settingsAboutFeatureDeviceControl}'),
            Text('• ${s.settingsAboutFeatureSceneAutomation}'),
            Text('• ${s.settingsAboutFeatureEnergyAnalytics}'),
            Text('• ${s.settingsAboutFeatureRealTimeNotifications}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.close),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog(BuildContext context) {
    final s = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.settingsTerms),
        content: SingleChildScrollView(
          child: Text(
            '${s.settingsTermsTitle}\n\n'
            '1. ${s.settingsTermsServiceDescription}\n'
            '${s.settingsTermsServiceDescriptionContent}\n\n'
            '2. ${s.settingsTermsUsageTerms}\n'
            '${s.settingsTermsUsageTermsContent}\n\n'
            '3. ${s.settingsTermsDisclaimer}\n'
            '${s.settingsTermsDisclaimerContent}\n\n'
            '4. ${s.settingsTermsModifications}\n'
            '${s.settingsTermsModificationsContent}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.close),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    final s = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.settingsPrivacy),
        content: SingleChildScrollView(
          child: Text(
            '${s.settingsPrivacyTitle}\n\n'
            '1. ${s.settingsPrivacyDataCollection}\n'
            '${s.settingsPrivacyDataCollectionContent}\n\n'
            '2. ${s.settingsPrivacyDataUsage}\n'
            '${s.settingsPrivacyDataUsageContent}\n\n'
            '3. ${s.settingsPrivacyDataSecurity}\n'
            '${s.settingsPrivacyDataSecurityContent}\n\n'
            '4. ${s.settingsPrivacyUserRights}\n'
            '${s.settingsPrivacyUserRightsContent}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.close),
          ),
        ],
      ),
    );
  }
}
