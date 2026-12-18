import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';
import 'formatters.dart';
import 'report_card.dart';
import 'report_photo.dart';
import 'status_badge.dart';

// Карточка карусели «Недавно исправлено»: сверху фото (или светло-синяя
// область с иконкой категории), снизу белая часть с текстом и зелёным бейджем.
// Без Hero: в ленте ниже уже есть то же обращение с таким же тегом.
class FeaturedCard extends StatelessWidget {
  final Report report;

  const FeaturedCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openReportDetails(context, report),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ReportPhoto(
                  report: report,
                  borderRadius: 0,
                  iconSize: 44,
                  hero: false,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${report.address} · ${formatDate(report.fixedAt ?? report.createdAt, context.l10n.localeName)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    StatusBadge(
                      status: DisplayStatus.fixed,
                      label: context.l10n.fixedInCapital(report.daysToFix),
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
