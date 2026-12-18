import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';
import '../providers/reports_provider.dart';
import '../providers/profile_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/category_tile.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/featured_card.dart';
import '../widgets/layout.dart';
import '../widgets/offline_banner.dart';
import '../widgets/report_card.dart';
import '../widgets/section_header.dart';

// Лента города: поиск, категории, карусель «Недавно исправлено», список.
// Три состояния: загрузка -> список -> ошибка с кнопкой «Повторить».
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: экран перестраивается при любом изменении ленты.
    final reports = context.watch<ReportsProvider>();
    // Поиск по категории идёт по её подписи на текущем языке.
    final l = context.l10n;
    reports.categoryLabel = (c) => c.label(l);
    final pad = sidePadding(context);

    final theme = Theme.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle(theme.brightness),
      child: Scaffold(
        body: Column(
          children: [
            // Сплошная полоса под строкой состояния: часы и значки всегда на
            // ровном фоне, а лента прокручивается ниже неё.
            Container(
              height: MediaQuery.paddingOf(context).top,
              color: theme.colorScheme.surface,
            ),
            Expanded(
              // Верхний отступ уже занят полосой выше.
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: RefreshIndicator(
                  // Потянули вниз — загрузили ленту заново.
                  onRefresh: () => context.read<ReportsProvider>().load(),
                  // Все три состояния — внутри прокручиваемого списка,
                  // поэтому «потянуть для обновления» работает и при ошибке.
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      const SliverToBoxAdapter(child: _Header()),
                      ..._body(context, reports, pad),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    ReportsProvider reports,
    double pad,
  ) {
    switch (reports.status) {
      case LoadStatus.loading:
        return const [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          ),
        ];
      case LoadStatus.error:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: ErrorView(
              message: reports.error?.text(context.l10n) ?? '',
              // read: обработчик нажатия.
              onRetry: () => context.read<ReportsProvider>().load(),
            ),
          ),
        ];
      case LoadStatus.success:
        break;
    }

    final offline = reports.offlineSince;
    final list = reports.visible;
    return [
      if (offline != null)
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, 12, pad, 0),
          sliver: SliverToBoxAdapter(
            child: OfflineBanner(
              since: offline,
              onRetry: () => context.read<ReportsProvider>().load(),
            ),
          ),
        ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(pad, 20, pad, 0),
        sliver: const SliverToBoxAdapter(child: _Categories()),
      ),
      if (reports.featured.isNotEmpty)
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad - 6, 20, pad - 6, 0),
          sliver: SliverToBoxAdapter(
            child: _FeaturedCarousel(reports: reports.featured),
          ),
        ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(pad, 20, pad, 8),
        sliver: const SliverToBoxAdapter(child: _StatusFilter()),
      ),
      if (list.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyView(
            icon: Icons.search_off,
            message: context.l10n.nothingFound,
          ),
        )
      else
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, 4, pad, 96),
          sliver: SliverList.separated(
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (_, i) => ReportCard(report: list[i]),
          ),
        ),
    ];
  }
}

// Верх главной: белая панель с приветствием и полем поиска (без баннера).
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final pad = sidePadding(context);
    final theme = Theme.of(context);
    // watch: имя обновляется после редактирования профиля.
    final profile = context.watch<ProfileProvider>().profile;
    final firstName = profile.greetingName;
    final city = profile.city.trim();
    final l = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.borderColor(theme.brightness)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(pad, 16, pad, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                firstName.isEmpty ? l.greetingNoName : l.greeting(firstName),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 2),
              Text(
                city.isEmpty ? l.homeSubtitleNoCity : l.homeSubtitle(city),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('search_field'),
                // Поиск с задержкой 400 мс запускает провайдер.
                onChanged: (text) =>
                    context.read<ReportsProvider>().onSearchChanged(text),
                decoration: InputDecoration(
                  hintText: l.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  fillColor: theme.scaffoldBackgroundColor,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Плитки категорий: повторное нажатие снимает фильтр.
class _Categories extends StatelessWidget {
  const _Categories();

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<ReportsProvider>().category;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: context.l10n.categoriesTitle),
        const SizedBox(height: 12),
        // Высота плиток по тексту (без фиксированной), чтобы крупный шрифт
        // не вызывал переполнения; список категорий прокручивается вбок.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final c in ReportCategory.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: CategoryTile(
                    category: c,
                    selected: selected == c,
                    onTap: () =>
                        context.read<ReportsProvider>().toggleCategory(c),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// Карусель на PageView: недавно исправленные обращения.
class _FeaturedCarousel extends StatefulWidget {
  final List<Report> reports;

  const _FeaturedCarousel({required this.reports});

  @override
  State<_FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<_FeaturedCarousel> {
  final _controller = PageController(viewportFraction: 0.9);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: SectionHeader(title: context.l10n.recentlyFixed),
        ),
        const SizedBox(height: 12),
        SizedBox(
          // Выше при крупном шрифте: тексту под фото нужно больше места.
          height: 232 + (MediaQuery.textScalerOf(context).scale(100) - 100),
          child: PageView.builder(
            key: const Key('featured_carousel'),
            controller: _controller,
            itemCount: widget.reports.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => FeaturedCard(report: widget.reports[i]),
          ),
        ),
        const SizedBox(height: 10),
        // Точки-индикаторы страниц.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.reports.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _page
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).disabledColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// Чипы статуса: Все / Принято / В работе / Исправлено.
class _StatusFilter extends StatelessWidget {
  const _StatusFilter();

  @override
  Widget build(BuildContext context) {
    final current = context.watch<ReportsProvider>().statusFilter;
    final options = <ReportStatus?>[null, ...ReportStatus.values];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final s in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                showCheckmark: false,
                side: current == s
                    ? BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 1.5,
                      )
                    : null,
                label: Text(s?.label(context.l10n) ?? context.l10n.filterAll),
                selected: current == s,
                onSelected: (_) =>
                    context.read<ReportsProvider>().setStatusFilter(s),
              ),
            ),
        ],
      ),
    );
  }
}
