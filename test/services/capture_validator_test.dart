import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/services/capture_validator.dart';
import 'package:soobshi/services/location_service.dart';

import '../fakes.dart';

void main() {
  final now = DateTime(2026, 6, 1, 12);

  test('GPS выключен', () {
    final c = CaptureValidator.checkLocation(
      const LocationResult.failure(LocationStatus.serviceDisabled),
    );
    expect(c.problem, CaptureProblem.serviceDisabled);
    expect(c.message, contains('Геолокация выключена'));
  });

  test('нет разрешения', () {
    final c = CaptureValidator.checkLocation(
      const LocationResult.failure(LocationStatus.permissionDenied),
    );
    expect(c.problem, CaptureProblem.permissionDenied);
  });

  test('не удалось определить местоположение', () {
    final c = CaptureValidator.checkLocation(
      const LocationResult.failure(LocationStatus.unavailable),
    );
    expect(c.isOk, isFalse);
  });

  test('подменённая геолокация', () {
    final c = CaptureValidator.checkLocation(
      const LocationResult(
        status: LocationStatus.ok,
        accuracy: 5,
        isMocked: true,
      ),
    );
    expect(c.problem, CaptureProblem.mocked);
    expect(c.message, 'Обнаружена подменённая геолокация');
  });

  test('точность хуже 100 м', () {
    final c = CaptureValidator.checkLocation(
      const LocationResult(status: LocationStatus.ok, accuracy: 100.5),
    );
    expect(c.problem, CaptureProblem.inaccurate);
    expect(c.message, contains('неточное'));
  });

  test('ровно 100 м — допустимо', () {
    final c = CaptureValidator.checkLocation(
      const LocationResult(status: LocationStatus.ok, accuracy: 100),
    );
    expect(c.isOk, isTrue);
  });

  test('снимок старше 5 минут', () {
    final c = CaptureValidator.checkPhotoAge(
      now.subtract(const Duration(minutes: 5, seconds: 1)),
      now,
    );
    expect(c.problem, CaptureProblem.photoStale);
    expect(c.message, contains('устарел'));
  });

  test('свежий снимок', () {
    expect(
      CaptureValidator.checkPhotoAge(
        now.subtract(const Duration(minutes: 4)),
        now,
      ).isOk,
      isTrue,
    );
  });

  test('validate: успех', () {
    final c = CaptureValidator.validate(
      location: goodLocation,
      photoTakenAt: now.subtract(const Duration(minutes: 1)),
      now: now,
    );
    expect(c.isOk, isTrue);
    expect(c.message, isNull);
  });

  test('validate: сначала ошибка места, потом возраста снимка', () {
    final c = CaptureValidator.validate(
      location: const LocationResult.failure(LocationStatus.serviceDisabled),
      photoTakenAt: now.subtract(const Duration(hours: 1)),
      now: now,
    );
    expect(c.problem, CaptureProblem.serviceDisabled);
  });

  test('validate: старый снимок при хорошем месте', () {
    final c = CaptureValidator.validate(
      location: goodLocation,
      photoTakenAt: now.subtract(const Duration(hours: 1)),
      now: now,
    );
    expect(c.problem, CaptureProblem.photoStale);
  });
}
