import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';
import '../providers/supports_provider.dart';
import '../screens/report_details_screen.dart';
import '../theme/app_theme.dart';
import 'formatters.dart';
import 'report_photo.dart';
import 'status_badge.dart';

// Сколько граждан поддержали: данные сервера + наш голос, если мы поддержали.
int shownSupporters(Report report, SupportsProvider supports) =>
    report.supporters + (supports.isSupported(report.id) ? 1 : 0);

// Открыть экран обращения.
void openReportDetails(BuildContext context, Report report) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ReportDetailsScreen(report: report)),
  );
}

// Карточка обращения в списке: слева миниатюра, справа текст,
// снизу бейдж статуса, срок и число поддержавших.
// Статус лежит на белой части карточки, а не на фото.
class ReportCard extends StatelessWidget {
  final Report report;
  // false — без Hero (на экране «Мои» тот же тег, что и в ленте).
  final bool hero;

  const ReportCard({super.key, required this.report, this.hero = true});

  @override
  Widget build(BuildContext context) {
    // watch: счётчик поддержавших обновляется сразу после нажатия «Поддержать».
    final supporters = shownSupporters(
      report,
      context.watch<SupportsProvider>(),
    );
    final theme = Theme.of(context);
    final grey = theme.colorScheme.onSurfaceVariant;
    final small = theme.textTheme.bodySmall?.copyWith(color: grey);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openReportDetails(context, report),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Миниатюра: Hero летит отсюда на экран обращения.
              ReportPhoto(
                report: report,
                width: 80,
                height: 80,
                borderRadius: 10,
                iconSize: 32,
                hero: hero,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(report.category.icon, size: 14, color: grey),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            report.category.label(context.l10n),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: small,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            context.l10n.reportNumberShort(report.number),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: small,
                          ),
                        ),
                        if (report.isMine) ...[
                          const SizedBox(width: 8),
                          const _MineMark(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      report.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.place_outlined, size: 14, color: grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            report.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: small,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge.of(report),
                        Text(deadlineText(report, context.l10n), style: small),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.thumb_up_alt_outlined,
                              size: 14,
                              color: grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$supporters',
                              style: small?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Пометка «Моё» у своих обращений: спокойный синий текст на светло-синем.
class _MineMark extends StatelessWidget {
  const _MineMark();

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.tileColor(brightness),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        context.l10n.mineMark,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }
}
