import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/report.dart';
import '../providers/supports_provider.dart';
import '../screens/report_details_screen.dart';
import '../theme/app_theme.dart';
import 'formatters.dart';
import 'report_photo.dart';
import 'status_chip.dart';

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

// Карточка обращения в списке: фото, статус, текст, адрес, поддержавшие.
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

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openReportDetails(context, report),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ReportPhoto(
                  report: report,
                  height: 140,
                  borderRadius: 0,
                  hero: hero,
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: StatusChip(report: report),
                ),
                if (report.isMine)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Моё',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        report.category.icon,
                        size: 18,
                        color: report.category.color,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          report.category.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    report.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          report.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          timeAgo(report.createdAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      const Icon(Icons.thumb_up_alt_outlined, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '$supporters',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
