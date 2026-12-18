import 'location_service.dart';

// Что именно не так со съёмкой (для подсказки и кнопки «Открыть настройки»).
// Текст по коду подбирает интерфейс (l10n), сервис язык не знает.
enum CaptureProblem {
  serviceDisabled,
  permissionDenied,
  unavailable,
  mocked,
  inaccurate,
  photoStale,
}

// Результат проверки: всё хорошо либо код проблемы.
class CaptureCheck {
  final CaptureProblem? problem;

  const CaptureCheck.ok() : problem = null;

  const CaptureCheck.fail(CaptureProblem this.problem);

  bool get isOk => problem == null;
}

// Защита от фейков: чистые функции без камеры и GPS, поэтому легко тестируются.
class CaptureValidator {
  // Хуже этой точности местоположение не принимаем (метры).
  static const double maxAccuracy = 100;
  // Снимок должен быть свежим (на момент отправки).
  static const Duration maxPhotoAge = Duration(minutes: 5);

  // Проверка местоположения.
  static CaptureCheck checkLocation(LocationResult location) {
    switch (location.status) {
      case LocationStatus.serviceDisabled:
        return const CaptureCheck.fail(CaptureProblem.serviceDisabled);
      case LocationStatus.permissionDenied:
        return const CaptureCheck.fail(CaptureProblem.permissionDenied);
      case LocationStatus.unavailable:
        return const CaptureCheck.fail(CaptureProblem.unavailable);
      case LocationStatus.ok:
        break;
    }
    if (location.isMocked) {
      return const CaptureCheck.fail(CaptureProblem.mocked);
    }
    if (location.accuracy > maxAccuracy) {
      return const CaptureCheck.fail(CaptureProblem.inaccurate);
    }
    return const CaptureCheck.ok();
  }

  // Проверка возраста снимка на момент отправки.
  static CaptureCheck checkPhotoAge(DateTime takenAt, DateTime now) {
    if (now.difference(takenAt) > maxPhotoAge) {
      return const CaptureCheck.fail(CaptureProblem.photoStale);
    }
    return const CaptureCheck.ok();
  }

  // Полная проверка перед отправкой: сначала место, потом возраст снимка.
  static CaptureCheck validate({
    required LocationResult location,
    required DateTime photoTakenAt,
    required DateTime now,
  }) {
    final place = checkLocation(location);
    if (!place.isOk) return place;
    return checkPhotoAge(photoTakenAt, now);
  }
}
