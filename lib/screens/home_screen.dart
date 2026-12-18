import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/report.dart';
import '../providers/reports_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/category_tile.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/featured_card.dart';
import '../widgets/gradient_header.dart';
import '../widgets/layout.dart';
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
    final pad = sidePadding(context);

    return Scaffold(
      body: RefreshIndicator(
        // Потянули вниз — загрузили ленту заново.
        onRefresh: () => context.read<ReportsProvider>().load(),
        edgeOffset: MediaQuery.paddingOf(context).top,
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
              message: reports.error,
              // read: обработчик нажатия.
              onRetry: () => context.read<ReportsProvider>().load(),
            ),
          ),
        ];
      case LoadStatus.success:
        break;
    }

    final list = reports.visible;
    return [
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
        const SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyView(
            icon: Icons.search_off,
            message: 'Ничего не найдено',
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

// Шапка: градиент, название и поиск.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final pad = sidePadding(context);
    return GradientHeader(
      padding: EdgeInsets.fromLTRB(pad, 12, pad, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Сообщи',
            style: TextStyle(
              fontFamily: AppTheme.headingFont,
              fontWeight: FontWeight.w700,
              fontSize: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Проблемы Алматы — под контролем жителей',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('search_field'),
            // Поиск с задержкой 400 мс запускает провайдер.
            onChanged: (text) =>
                context.read<ReportsProvider>().onSearchChanged(text),
            decoration: const InputDecoration(
              hintText: 'Поиск по описанию, адресу, категории',
              prefixIcon: Icon(Icons.search),
              contentPadding: EdgeInsets.symmetric(vertical: 0),
            ),
          ),
        ],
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
        const SectionHeader(title: 'Категории'),
        const SizedBox(height: 12),
        SizedBox(
          height: 94,
          child: ListView(
            scrollDirection: Axis.horizontal,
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
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: SectionHeader(title: 'Недавно исправлено'),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 170,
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
                      ? AppColors.primary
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
                label: Text(s?.label ?? 'Все'),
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
