import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/my_reports_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/supports_provider.dart';
import '../providers/theme_provider.dart';
import '../services/changelog_service.dart';
import '../services/phone_utils.dart';
import '../widgets/language_sheet.dart';
import '../widgets/layout.dart';
import 'changelog_screen.dart';
import 'edit_profile_screen.dart';

// Профиль: данные, статистика, переключатель темы, выход.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final mine = context.watch<MyReportsProvider>();
    final supports = context.watch<SupportsProvider>();
    final theme = context.watch<ThemeProvider>();
    final l = context.l10n;
    final locale = context.watch<LocaleProvider>().locale;
    // Телефон = номер входа; менять его в профиле нельзя.
    final account = context.watch<AuthProvider>().account;
    final phone = account == null ? '' : formatPhone(account.phone);
    final pad = sidePadding(context, maxWidth: 560);
    final initial = profile.name.trim().isEmpty
        ? '?'
        : profile.name.trim()[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(title: Text(l.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(pad, 16, pad, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary,
                          foregroundColor: Theme.of(context)
                              .colorScheme
                              .onPrimary,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 26,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.name.isEmpty
                                    ? l.nameNotSet
                                    : profile.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                phone,
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _Stat(label: l.statSent, value: mine.reports.length),
                    const SizedBox(width: 8),
                    _Stat(label: l.statFixed, value: mine.fixedCount),
                    const SizedBox(width: 8),
                    _Stat(label: l.statSupported, value: supports.count),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.phone_outlined),
                        title: Text(phone.isEmpty ? l.phoneNotSet : phone),
                        subtitle: Text(l.phoneLoginLabel),
                      ),
                      ListTile(
                        leading: const Icon(Icons.location_city),
                        title: Text(profile.city),
                        subtitle: Text(l.cityLabel),
                      ),
                      ListTile(
                        key: const Key('edit_profile_button'),
                        leading: const Icon(Icons.edit_outlined),
                        title: Text(l.editProfile),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Настройки: язык (нижний лист) и тема.
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                  child: Text(
                    l.settingsTitle,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        key: const Key('language_tile'),
                        leading: const Icon(Icons.language),
                        title: Text(l.languageTitle),
                        subtitle: Text(LocaleProvider.nativeName(locale)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => showLanguageSheet(context),
                      ),
                      SwitchListTile(
                        key: const Key('theme_switch'),
                        secondary: const Icon(Icons.dark_mode_outlined),
                        title: Text(l.darkTheme),
                        value: theme.isDark,
                        onChanged: (_) =>
                            context.read<ThemeProvider>().toggleTheme(),
                      ),
                      ListTile(
                        key: const Key('about_tile'),
                        leading: const Icon(Icons.info_outline),
                        title: Text(
                          l.aboutApp(context.read<AppInfo>().version),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ChangelogScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('logout_button'),
                  onPressed: () => _confirmLogout(context),
                  icon: const Icon(Icons.logout),
                  label: Text(l.logout),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          child: Column(
            children: [
              Text(
                '$value',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Подтверждение выхода: случайное нажатие не должно разлогинивать.
Future<void> _confirmLogout(BuildContext context) async {
  final l = context.l10n;
  final auth = context.read<AuthProvider>();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.logoutConfirmTitle),
      actions: [
        TextButton(
          key: const Key('logout_cancel'),
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.cancel),
        ),
        TextButton(
          key: const Key('logout_confirm'),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.logout),
        ),
      ],
    ),
  );
  if (ok == true) auth.logout();
}
