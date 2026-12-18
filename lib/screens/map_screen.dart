import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/report.dart';
import '../providers/reports_provider.dart';
import '../widgets/app_map.dart';
import '../widgets/report_card.dart';
import '../widgets/report_photo.dart';
import '../widgets/status_chip.dart';

// Карта города: метки цвета статуса, нажатие — карточка внизу, затем детали.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // Центр Алматы.
  static const _almaty = LatLng(43.2565, 76.9285);
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final reports = context.watch<ReportsProvider>().all;
    Report? selected;
    for (final r in reports) {
      if (r.id == _selectedId) selected = r;
    }

    return Scaffold(
      body: Stack(
        children: [
          AppMap(
            center: _almaty,
            zoom: 12,
            // Внизу — карточка обращения, поэтому подпись наверху.
            attributionAlignment: Alignment.topRight,
            onTap: () => setState(() => _selectedId = null),
            markers: [
              for (final r in reports)
                reportMarker(
                  r,
                  selected: r.id == _selectedId,
                  onTap: () => setState(() => _selectedId = r.id),
                ),
            ],
          ),
          if (selected != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: _MapCard(report: selected),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Нижняя карточка выбранного обращения.
class _MapCard extends StatelessWidget {
  final Report report;

  const _MapCard({required this.report});

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const Key('map_card'),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => openReportDetails(context, report),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: ReportPhoto(
                  report: report,
                  height: 64,
                  borderRadius: 12,
                  hero: false,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusChip(report: report),
                    const SizedBox(height: 4),
                    Text(
                      report.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      report.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
