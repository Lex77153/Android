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
  // languageCode — язык интерфейса: на нём подбирается адрес.
  Future<LocationResult> getCurrent({String languageCode = 'ru'});

  // Открыть настройки геолокации или приложения (кнопка «Открыть настройки»).
  Future<void> openSettings(LocationStatus status);
}

// Настоящая реализация на geolocator и geocoding.
// Системные вызовы вынесены в параметры конструктора — для тестов логики.
class GeoLocationService implements LocationService {
  final Future<bool> Function() _serviceEnabled;
  final Future<LocationPermission> Function() _checkPermission;
  final Future<LocationPermission> Function() _requestPermission;
  final Future<Position> Function() _fetchPosition;
  final Future<String?> Function(double lat, double lng, String languageCode)
  _address;
  final Duration retryDelay;

  GeoLocationService({
    Future<bool> Function()? serviceEnabled,
    Future<LocationPermission> Function()? checkPermission,
    Future<LocationPermission> Function()? requestPermission,
    Future<Position> Function()? fetchPosition,
    Future<String?> Function(double lat, double lng, String languageCode)?
    address,
    this.retryDelay = const Duration(seconds: 2),
  }) : _serviceEnabled = serviceEnabled ?? Geolocator.isLocationServiceEnabled,
       _checkPermission = checkPermission ?? Geolocator.checkPermission,
       _requestPermission = requestPermission ?? Geolocator.requestPermission,
       _fetchPosition = fetchPosition ?? _defaultFetch,
       _address = address ?? _defaultAddress;

  static Future<Position> _defaultFetch() => Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: Duration(seconds: 15),
    ),
  );

  @override
  Future<LocationResult> getCurrent({String languageCode = 'ru'}) async {
    try {
      if (!await _serviceEnabled()) {
        return const LocationResult.failure(LocationStatus.serviceDisabled);
      }

      var permission = await _checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await _requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult.failure(LocationStatus.permissionDenied);
      }

      Position position;
      try {
        position = await _fetchPosition();
      } catch (_) {
        // Не вышло (таймаут, ошибка): возможно, GPS выключили по пути.
        if (!await _serviceEnabled()) {
          return const LocationResult.failure(LocationStatus.serviceDisabled);
        }
        // Одна автоматическая повторная попытка.
        await Future<void>.delayed(retryDelay);
        position = await _fetchPosition();
      }

      return LocationResult(
        status: LocationStatus.ok,
        lat: position.latitude,
        lng: position.longitude,
        accuracy: position.accuracy,
        isMocked: position.isMocked,
        address: await _address(
          position.latitude,
          position.longitude,
          languageCode,
        ),
      );
    } on TimeoutException {
      return const LocationResult.failure(LocationStatus.unavailable);
    } catch (_) {
      return const LocationResult.failure(LocationStatus.unavailable);
    }
  }

  // Адрес по координатам на языке интерфейса; не вышло — null (покажем координаты).
  static Future<String?> _defaultAddress(
    double lat,
    double lng,
    String languageCode,
  ) async {
    try {
      final places = await Geocoding().placemarkFromCoordinates(
        lat,
        lng,
        locale: Locale(languageCode),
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
