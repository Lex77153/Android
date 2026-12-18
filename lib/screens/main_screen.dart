import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../providers/my_reports_provider.dart';
import '../services/changelog_service.dart';
import '../services/storage_service.dart';
import '../services/whats_new.dart';
import '../widgets/whats_new_sheet.dart';
import 'home_screen.dart';
import 'news_screen.dart';
import 'my_reports_screen.dart';
import 'new_report_screen.dart';
import 'profile_screen.dart';

// Номера вкладок нижнего меню.
class MainTab {
  static const int feed = 0;
  static const int news = 1;
  static const int mine = 2;
  static const int profile = 3;
}

// Главный экран: нижнее меню Лента · Новости · [Сообщить] · Мои · Профиль.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = MainTab.feed;
  // Новости создаём только при первом открытии: не грузим ленту зря.
  bool _newsOpened = false;

  @override
  void initState() {
    super.initState();
    // После входа: если приложение обновилось, один раз покажем «Что нового».
    WidgetsBinding.instance.addPostFrameCallback((_) => _showWhatsNew());
  }

  Future<void> _showWhatsNew() async {
    if (!mounted) return;
    final entry = await WhatsNew.pending(
      storage: context.read<StorageService>(),
      currentVersion: context.read<AppInfo>().version,
      changelog: context.read<ChangelogService>(),
    );
    if (entry != null && mounted) await showWhatsNewSheet(context, entry);
  }

  void _goTo(int index) {
    setState(() {
      _index = index;
      if (index == MainTab.news) _newsOpened = true;
    });
  }

  // Открыть экран нового обращения; после отправки — вкладка «Мои».
  Future<void> _openNewReport() async {
    final sent = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const NewReportScreen()),
    );
    if (sent == true && mounted) _goTo(MainTab.mine);
  }

  @override
  Widget build(BuildContext context) {
    // watch: значок на «Мои» обновляется сразу, как только меняются обращения.
    final active = context.watch<MyReportsProvider>().activeCount;

    return Scaffold(
      // IndexedStack хранит вкладки живыми: прокрутка не сбрасывается.
      body: IndexedStack(
        index: _index,
        children: [
          const HomeScreen(),
          _newsOpened ? const NewsScreen() : const SizedBox.shrink(),
          MyReportsScreen(onNewReport: _openNewReport),
          const ProfileScreen(),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        key: const Key('report_fab'),
        tooltip: context.l10n.navReport,
        onPressed: _openNewReport,
        child: const Icon(Icons.photo_camera, size: 28),
      ),
      // Подписи меню не растём дальше 1.3: у панели фиксированная высота.
      bottomNavigationBar: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: 1.3),
        ),
        child: BottomAppBar(
          height: 64,
          padding: EdgeInsets.zero,
          shape: const CircularNotchedRectangle(),
          notchMargin: 6,
          color: Theme.of(context).colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          child: Row(
            children: [
              _NavItem(
                key: const Key('tab_feed'),
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: context.l10n.navFeed,
                selected: _index == MainTab.feed,
                onTap: () => _goTo(MainTab.feed),
              ),
              _NavItem(
                key: const Key('tab_news'),
                icon: Icons.newspaper_outlined,
                selectedIcon: Icons.newspaper,
                label: context.l10n.navNews,
                selected: _index == MainTab.news,
                onTap: () => _goTo(MainTab.news),
              ),
              // Место под синюю кнопку; подпись «Сообщить» — под ней.
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        context.l10n.navReport,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _NavItem(
                key: const Key('tab_mine'),
                icon: Icons.assignment_outlined,
                selectedIcon: Icons.assignment,
                label: context.l10n.navMine,
                selected: _index == MainTab.mine,
                badge: active,
                onTap: () => _goTo(MainTab.mine),
              ),
              _NavItem(
                key: const Key('tab_profile'),
                icon: Icons.person_outline,
                selectedIcon: Icons.person,
                label: context.l10n.navProfile,
                selected: _index == MainTab.profile,
                onTap: () => _goTo(MainTab.profile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Один пункт нижнего меню; badge > 0 — показываем значок с числом.
class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  const _NavItem({
    super.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final l = context.l10n;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: badge > 0 ? '$label, ${l.semActiveReports(badge)}' : label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: badge > 0,
                label: Text('$badge'),
                child: Icon(selected ? selectedIcon : icon, color: color),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11,
                    color: color,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
