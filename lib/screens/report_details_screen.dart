import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';
import '../providers/reports_provider.dart';
import '../providers/supports_provider.dart';
import '../widgets/app_map.dart';
import '../widgets/deadline_bar.dart';
import '../widgets/formatters.dart';
import '../widgets/layout.dart';
import '../widgets/report_card.dart';
import '../widgets/report_photo.dart';
import '../widgets/status_badge.dart';
import '../widgets/status_timeline.dart';

// Экран обращения: фото (Hero), затем белые блоки-секции как в госуслугах:
// «Статус обращения», «Срок», «Место», «Описание», «Заявитель», «Поддержать».
class ReportDetailsScreen extends StatelessWidget {
  final Report report;

  const ReportDetailsScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    // Берём свежую версию обращения: у своих статус меняется со временем.
    final fresh = context.watch<ReportsProvider>().all.where(
      (r) => r.id == report.id,
    );
    final r = fresh.isEmpty ? report : fresh.first;
    final supports = context.watch<SupportsProvider>();
    final supported = supports.isSupported(r.id);
    final pad = sidePadding(context);
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l.reportNumberTitle(r.number))),
      body: ListView(
        padding: EdgeInsets.fromLTRB(pad, 16, pad, 24),
        children: [
          ReportPhoto(report: r, height: 220, borderRadius: 12, iconSize: 64),
          const SizedBox(height: 12),
          _Section(
            title: l.sectionStatus,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge.of(r),
                const SizedBox(height: 16),
                StatusTimeline(status: r.status),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: l.sectionDeadline,
            child: DeadlineBar(report: r),
          ),
          const SizedBox(height: 12),
          _Section(
            title: l.sectionPlace,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(icon: Icons.place_outlined, text: r.address),
                _InfoRow(
                  icon: Icons.my_location,
                  text: r.accuracy > 0
                      ? l.coordsWithAccuracy(
                          formatCoords(r.lat, r.lng),
                          r.accuracy.round(),
                        )
                      : formatCoords(r.lat, r.lng),
                ),
                _InfoRow(
                  icon: Icons.photo_camera_outlined,
                  text: l.shotAt(formatDateTime(r.createdAt, l.localeName)),
                ),
                _InfoRow(
                  icon: Icons.event,
                  text: l.fixDeadline(formatDate(r.deadline, l.localeName)),
                ),
                const SizedBox(height: 12),
                // Мини-карта: только смотреть, двигать нельзя.
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 180,
                    child: AppMap(
                      center: LatLng(r.lat, r.lng),
                      zoom: 16,
                      interactive: false,
                      markers: [reportMarker(r, selected: true)],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: l.sectionDescription,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(icon: r.category.icon, text: r.category.label(l)),
                const SizedBox(height: 4),
                Text(r.description),
              ],
            ),
          ),
          if (r.authorName.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Section(
              title: l.sectionApplicant,
              child: _InfoRow(icon: Icons.person_outline, text: r.authorName),
            ),
          ],
          const SizedBox(height: 12),
          _Section(
            title: l.sectionSupport,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.thumb_up_alt_outlined),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.supportedCount(shownSupporters(r, supports)),
                        key: const Key('supporters_count'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // read в обработчике: нажатие меняет данные, а не рисует экран.
                supported
                    ? OutlinedButton.icon(
                        key: const Key('support_button'),
                        onPressed: () =>
                            context.read<SupportsProvider>().toggle(r.id),
                        icon: const Icon(Icons.check),
                        label: Text(l.supportedButton),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      )
                    : FilledButton.icon(
                        key: const Key('support_button'),
                        onPressed: () =>
                            context.read<SupportsProvider>().toggle(r.id),
                        icon: const Icon(Icons.thumb_up_alt_outlined),
                        label: Text(l.supportButton),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Белый блок с заголовком (как раздел в госуслугах).
class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
