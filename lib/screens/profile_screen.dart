import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/my_reports_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/supports_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_header.dart';
import '../widgets/layout.dart';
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
    final pad = sidePadding(context, maxWidth: 560);
    final initial = profile.name.trim().isEmpty
        ? '?'
        : profile.name.trim()[0].toUpperCase();

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          GradientHeader(
            padding: EdgeInsets.fromLTRB(pad, 16, pad, 28),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.gold,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontFamily: AppTheme.headingFont,
                      fontSize: 30,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  profile.name.isEmpty ? 'Имя не указано' : profile.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTheme.headingFont,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
                if (profile.email.isNotEmpty)
                  Text(
                    profile.email,
                    style: const TextStyle(color: Colors.white70),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(pad, 16, pad, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _Stat(label: 'Отправлено', value: mine.reports.length),
                    const SizedBox(width: 8),
                    _Stat(label: 'Исправлено', value: mine.fixedCount),
                    const SizedBox(width: 8),
                    _Stat(label: 'Поддержано', value: supports.count),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.phone_outlined),
                        title: Text(
                          profile.phone.isEmpty ? 'Не указан' : profile.phone,
                        ),
                        subtitle: const Text('Телефон'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.location_city),
                        title: Text(profile.city),
                        subtitle: const Text('Город'),
                      ),
                      ListTile(
                        key: const Key('edit_profile_button'),
                        leading: const Icon(Icons.edit_outlined),
                        title: const Text('Редактировать профиль'),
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
                Card(
                  child: SwitchListTile(
                    key: const Key('theme_switch'),
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text('Тёмная тема'),
                    value: theme.isDark,
                    onChanged: (_) =>
                        context.read<ThemeProvider>().toggleTheme(),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('logout_button'),
                  onPressed: () => context.read<AuthProvider>().logout(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Выйти'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: AppColors.overdue,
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
                  fontFamily: AppTheme.headingFont,
                  fontWeight: FontWeight.w700,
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
