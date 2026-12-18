import 'dart:async';

import 'package:flutter/widgets.dart' show Locale;

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum LocationStatus {
  ok,
  serviceDisabled, // GPS выключен
  permissionDenied, // нет разрешения
  unavailable, // не удалось определить (таймаут, ошибка)
}

// Местоположение в момент съёмки.
class LocationResult {
  final LocationStatus status;
  final double lat;
  final double lng;
  final double accuracy; // метры
  final bool isMocked; // подменённая геолокация
  final String? address; // null — адрес не найден, покажем координаты

  const LocationResult({
    required this.status,
    this.lat = 0,
    this.lng = 0,
    this.accuracy = 0,
    this.isMocked = false,
    this.address,
  });

  const LocationResult.failure(this.status)
    : lat = 0,
      lng = 0,
      accuracy = 0,
      isMocked = false,
      address = null;
}

// Интерфейс GPS: в тестах подставляется фейк.
abstract class LocationService {
  Future<LocationResult> getCurrent();

  // Открыть настройки геолокации или приложения (кнопка «Открыть настройки»).
  Future<void> openSettings(LocationStatus status);
}

// Настоящая реализация на geolocator и geocoding.
class GeoLocationService implements LocationService {
  @override
  Future<LocationResult> getCurrent() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.failure(LocationStatus.serviceDisabled);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult.failure(LocationStatus.permissionDenied);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      return LocationResult(
        status: LocationStatus.ok,
        lat: position.latitude,
        lng: position.longitude,
        accuracy: position.accuracy,
        isMocked: position.isMocked,
        address: await _addressFor(position.latitude, position.longitude),
      );
    } on TimeoutException {
      return const LocationResult.failure(LocationStatus.unavailable);
    } catch (_) {
      return const LocationResult.failure(LocationStatus.unavailable);
    }
  }

  // Адрес по координатам; не вышло — null (покажем координаты).
  Future<String?> _addressFor(double lat, double lng) async {
    try {
      final places = await Geocoding().placemarkFromCoordinates(
        lat,
        lng,
        locale: const Locale('ru'),
      );
      if (places.isEmpty) return null;
      final p = places.first;
      final parts = [
        p.street,
        p.subLocality,
        p.locality,
      ].whereType<String>().where((s) => s.trim().isNotEmpty).toList();
      return parts.isEmpty ? null : parts.join(', ');
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> openSettings(LocationStatus status) async {
    if (status == LocationStatus.serviceDisabled) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
