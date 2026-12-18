import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/report.dart';
import '../providers/reports_provider.dart';
import '../providers/supports_provider.dart';
import '../widgets/app_map.dart';
import '../widgets/deadline_bar.dart';
import '../widgets/formatters.dart';
import '../widgets/layout.dart';
import '../widgets/report_card.dart';
import '../widgets/report_photo.dart';
import '../widgets/section_header.dart';
import '../widgets/status_chip.dart';
import '../widgets/status_timeline.dart';

// Экран обращения: фото (Hero), статус, срок, описание, место, карта, «Поддержать».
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

    return Scaffold(
      appBar: AppBar(title: Text('Обращение №${reportNumber(r)}')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
        children: [
          ReportPhoto(report: r, height: 220, borderRadius: 20),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(r.category.icon, color: r.category.color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  r.category.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontSize: 18),
                ),
              ),
              StatusChip(report: r),
            ],
          ),
          const SizedBox(height: 16),
          _Section(child: StatusTimeline(status: r.status)),
          const SizedBox(height: 12),
          _Section(child: DeadlineBar(report: r)),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Описание'),
          const SizedBox(height: 6),
          Text(r.description),
          if (r.authorName.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Автор: ${r.authorName}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 16),
          const SectionHeader(title: 'Место и время'),
          const SizedBox(height: 8),
          _InfoRow(icon: Icons.place_outlined, text: r.address),
          _InfoRow(
            icon: Icons.my_location,
            text: r.accuracy > 0
                ? '${formatCoords(r.lat, r.lng)} (точность ±${r.accuracy.round()} м)'
                : formatCoords(r.lat, r.lng),
          ),
          _InfoRow(
            icon: Icons.photo_camera_outlined,
            text: 'Снято: ${formatDateTime(r.createdAt)}',
          ),
          _InfoRow(
            icon: Icons.event,
            text: 'Срок исправления: ${formatDate(r.deadline)}',
          ),
          const SizedBox(height: 12),
          // Мини-карта: только смотреть, двигать нельзя.
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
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
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.thumb_up_alt_outlined),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Поддержали: ${shownSupporters(r, supports)}',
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
                  label: const Text('Вы поддержали'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                )
              : FilledButton.icon(
                  key: const Key('support_button'),
                  onPressed: () =>
                      context.read<SupportsProvider>().toggle(r.id),
                  icon: const Icon(Icons.thumb_up_alt_outlined),
                  label: const Text('Поддержать'),
                ),
        ],
      ),
    );
  }
}

// Белая карточка-подложка для блока.
class _Section extends StatelessWidget {
  final Widget child;

  const _Section({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(padding: const EdgeInsets.all(16), child: child),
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
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
