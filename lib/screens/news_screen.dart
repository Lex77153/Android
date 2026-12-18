import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../providers/news_provider.dart';
import '../providers/reports_provider.dart' show LoadStatus;
import '../theme/app_theme.dart';
import '../widgets/changelog_view.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/layout.dart';
import '../widgets/news_card.dart';
import '../widgets/offline_banner.dart';

// Вкладка «Новости»: переключатель «Новости Казахстана» / «Что нового в приложении».
// Лента новостей — три состояния: загрузка -> список -> ошибка с «Повторить».
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  int _segment = 0; // 0 — новости, 1 — что нового

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Первая загрузка и перезагрузка при смене языка интерфейса.
    final language = context.l10n.localeName;
    final news = context.read<NewsProvider>();
    if (news.language != language) {
      // Не во время build: уведомление слушателей откладываем на после кадра.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) news.load(language);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final pad = sidePadding(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle(theme.brightness),
      child: Scaffold(
        body: Column(
          children: [
            // Белая панель с заголовком и переключателем.
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.borderColor(theme.brightness),
                  ),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(pad, 16, pad, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l.newsTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _Segments(
                        key: const Key('news_segments'),
                        labels: [l.newsTabNews, l.newsTabChangelog],
                        selected: _segment,
                        onChanged: (i) => setState(() => _segment = i),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: _segment == 0 ? const _NewsList() : const ChangelogView(),
            ),
          ],
        ),
      ),
    );
  }
}

// Переключатель из двух частей. Своя вёрстка вместо SegmentedButton: высота
// растёт вместе с текстом, поэтому подписи не обрезаются при крупном шрифте.
class _Segments extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  const _Segments({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(24);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.borderColor(scheme.brightness)),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == selected,
                    excludeSemantics: true,
                    label: labels[i],
                    child: Material(
                      color: i == selected
                          ? AppColors.tileColor(scheme.brightness)
                          : Colors.transparent,
                      child: InkWell(
                        onTap: () => onChanged(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          child: Center(
                            child: Text(
                              labels[i],
                              maxLines: 3,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.15,
                                fontWeight: i == selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: i == selected
                                    ? scheme.primary
                                    : scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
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

class _NewsList extends StatelessWidget {
  const _NewsList();

  @override
  Widget build(BuildContext context) {
    final news = context.watch<NewsProvider>();
    final pad = sidePadding(context);
    final l = context.l10n;

    return RefreshIndicator(
      // Потянули вниз — загрузили ленту заново.
      onRefresh: () => context.read<NewsProvider>().reload(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: switch (news.status) {
          LoadStatus.loading => const [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          LoadStatus.error => [
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(
                message: news.error?.text(l) ?? '',
                onRetry: () => context.read<NewsProvider>().reload(),
              ),
            ),
          ],
          LoadStatus.success => [
            if (news.offlineSince != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(pad, 12, pad, 0),
                  child: OfflineBanner(
                    since: news.offlineSince!,
                    onRetry: () => context.read<NewsProvider>().reload(),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(pad, 12, pad, 4),
                child: Text(
                  l.newsSource,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
            if (news.items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyView(
                  icon: Icons.newspaper_outlined,
                  message: l.newsEmpty,
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 96),
                sliver: SliverList.separated(
                  itemCount: news.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => NewsCard(item: news.items[i]),
                ),
              ),
          ],
        },
      ),
    );
  }
}
