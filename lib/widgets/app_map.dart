import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/report.dart';
import 'status_chip.dart';

// Карта OpenStreetMap, общая для экрана карты и мини-карты в деталях.
class AppMap extends StatelessWidget {
  // В widget-тестах ставим false: плитки не грузятся из сети.
  static bool loadTiles = true;

  final LatLng center;
  final double zoom;
  final List<Marker> markers;
  final bool interactive;
  final VoidCallback? onTap;
  final Alignment attributionAlignment;

  const AppMap({
    super.key,
    required this.center,
    this.zoom = 13,
    this.markers = const [],
    this.interactive = true,
    this.onTap,
    this.attributionAlignment = Alignment.bottomRight,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        onTap: onTap == null ? null : (_, _) => onTap!(),
        interactionOptions: InteractionOptions(
          flags: interactive ? InteractiveFlag.all : InteractiveFlag.none,
        ),
      ),
      children: [
        if (loadTiles)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'kz.soobshi.soobshi',
          ),
        MarkerLayer(markers: markers),
        // Атрибуция OpenStreetMap обязательна по лицензии.
        SafeArea(
          child: SimpleAttributionLayer(
            alignment: attributionAlignment,
            builder: (_) => const Text('© OpenStreetMap'),
          ),
        ),
      ],
    );
  }
}

// Метка обращения на карте: цвет зависит от статуса.
Marker reportMarker(
  Report report, {
  bool selected = false,
  VoidCallback? onTap,
}) {
  final size = selected ? 48.0 : 38.0;
  return Marker(
    point: LatLng(report.lat, report.lng),
    width: size,
    height: size,
    // Остриё метки — в точке координат.
    alignment: Alignment.topCenter,
    child: GestureDetector(
      onTap: onTap,
      child: Icon(
        Icons.location_on,
        size: size,
        color: reportStatusColor(report),
        shadows: const [Shadow(color: Colors.black38, blurRadius: 4)],
      ),
    ),
  );
}
