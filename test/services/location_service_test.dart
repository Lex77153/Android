import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:eskert/services/location_service.dart';

Position _pos() => Position(
  latitude: 43.25,
  longitude: 76.92,
  timestamp: DateTime(2026),
  accuracy: 12,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

// Сервис с управляемыми «системными» вызовами.
class _Rig {
  final enabled = <bool>[]; // ответы isLocationServiceEnabled по очереди
  final fetches = <Object>[]; // Position или исключение по очереди
  int enabledCalls = 0;
  int fetchCalls = 0;
  String? addressLang;

  late final GeoLocationService service = GeoLocationService(
    serviceEnabled: () async {
      final i = enabledCalls++;
      return enabled[i < enabled.length ? i : enabled.length - 1];
    },
    checkPermission: () async => LocationPermission.always,
    requestPermission: () async => LocationPermission.always,
    fetchPosition: () async {
      final r = fetches[fetchCalls++];
      if (r is Position) return r;
      throw r;
    },
    address: (lat, lng, lang) async {
      addressLang = lang;
      return 'адрес';
    },
    retryDelay: Duration.zero,
  );
}

void main() {
  test('с первой попытки: ok, адрес на языке интерфейса', () async {
    final rig = _Rig()
      ..enabled.add(true)
      ..fetches.add(_pos());
    final r = await rig.service.getCurrent(languageCode: 'kk');
    expect(r.status, LocationStatus.ok);
    expect(r.address, 'адрес');
    expect(rig.addressLang, 'kk');
    expect(rig.fetchCalls, 1);
  });

  test('сбой, GPS выключен -> serviceDisabled без повтора', () async {
    final rig = _Rig()
      ..enabled.addAll([true, false])
      ..fetches.add(TimeoutException('t'));
    final r = await rig.service.getCurrent();
    expect(r.status, LocationStatus.serviceDisabled);
    expect(rig.fetchCalls, 1);
  });

  test('сбой, GPS включён -> одна повторная попытка и успех', () async {
    final rig = _Rig()
      ..enabled.add(true)
      ..fetches.addAll([TimeoutException('t'), _pos()]);
    final r = await rig.service.getCurrent();
    expect(r.status, LocationStatus.ok);
    expect(rig.fetchCalls, 2);
  });

  test('обе попытки неудачны -> unavailable', () async {
    final rig = _Rig()
      ..enabled.add(true)
      ..fetches.addAll([TimeoutException('t'), TimeoutException('t')]);
    final r = await rig.service.getCurrent();
    expect(r.status, LocationStatus.unavailable);
    expect(rig.fetchCalls, 2);
  });

  test('GPS выключен сразу -> serviceDisabled', () async {
    final rig = _Rig()..enabled.add(false);
    final r = await rig.service.getCurrent();
    expect(r.status, LocationStatus.serviceDisabled);
    expect(rig.fetchCalls, 0);
  });
}
