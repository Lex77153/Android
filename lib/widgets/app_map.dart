import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/report.dart';

// Карта OpenStreetMap, мини-карта на экране обращения (место проблемы).
class AppMap extends StatelessWidget {
  // В widget-тестах ставим false: плитки не грузятся из сети.
  static bool loadTiles = true;

  final LatLng center;
  final double zoom;
  final List<Marker> markers;
  final bool interactive;

  const AppMap({
    super.key,
    required this.center,
    this.zoom = 13,
    this.markers = const [],
    this.interactive = true,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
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
            alignment: Alignment.bottomRight,
            builder: (_) => const Text('© OpenStreetMap'),
          ),
        ),
      ],
    );
  }
}

// Метка обращения на карте: тёмный цвет статуса и иконка статуса внутри.
Marker reportMarker(
  Report report, {
  bool selected = false,
  VoidCallback? onTap,
}) {
  final size = selected ? 48.0 : 38.0;
  final status = report.displayStatus;
  return Marker(
    point: LatLng(report.lat, report.lng),
    width: size,
    height: size,
    // Остриё метки — в точке координат.
    alignment: Alignment.topCenter,
    child: GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Icon(
            Icons.location_on,
            size: size,
            color: status.markerColor,
            shadows: const [Shadow(color: Colors.black38, blurRadius: 4)],
          ),
          IgnorePointer(
            child: Padding(
              padding: EdgeInsets.only(top: size * 0.16),
              child: Icon(status.icon, size: size * 0.38, color: Colors.white),
            ),
          ),
        ],
      ),
    ),
  );
}
