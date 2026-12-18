import 'dart:io';

import 'package:flutter/services.dart' show PlatformException;
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

// Снимок: путь к файлу в папке приложения и время съёмки.
class CapturedPhoto {
  final String path;
  final DateTime takenAt;

  const CapturedPhoto({required this.path, required this.takenAt});
}

enum PhotoState {
  ok, // снимок сделан
  cancelled, // пользователь закрыл камеру
  permissionDenied, // нет доступа к камере
  error, // другая ошибка (камера, копирование файла)
}

// Результат съёмки: состояние и, при ok, снимок. Текст подбирает интерфейс.
class PhotoResult {
  final PhotoState state;
  final CapturedPhoto? photo;

  const PhotoResult.ok(CapturedPhoto this.photo) : state = PhotoState.ok;
  const PhotoResult.failure(this.state) : photo = null;
}

// Интерфейс камеры: в тестах подставляется фейк.
// Галереи в приложении нет — только съёмка «здесь и сейчас».
abstract class CameraService {
  Future<PhotoResult> takePhoto();

  // Открыть настройки приложения (кнопка «Открыть настройки»).
  Future<void> openSettings();
}

class DeviceCameraService implements CameraService {
  final ImagePicker _picker = ImagePicker();

  @override
  Future<PhotoResult> takePhoto() async {
    try {
      // ImageSource.camera — только камера, выбрать из галереи нельзя.
      final shot = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (shot == null) return const PhotoResult.failure(PhotoState.cancelled);

      // Копируем снимок в папку приложения: кэш камеры могут очистить.
      final dir = await getApplicationDocumentsDirectory();
      final takenAt = DateTime.now();
      final target = '${dir.path}/report_${takenAt.millisecondsSinceEpoch}.jpg';
      await File(shot.path).copy(target);
      return PhotoResult.ok(CapturedPhoto(path: target, takenAt: takenAt));
    } on PlatformException catch (e) {
      return PhotoResult.failure(photoStateForCode(e.code));
    } catch (_) {
      return const PhotoResult.failure(PhotoState.error);
    }
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}

// Код ошибки image_picker -> состояние результата.
PhotoState photoStateForCode(String code) =>
    code == 'camera_access_denied' ||
        code == 'camera_access_denied_without_prompt'
    ? PhotoState.permissionDenied
    : PhotoState.error;

// Удаляет файл снимка (переснять / выйти без отправки). Ошибки гасим.
void deletePhotoFile(String path) {
  try {
    final file = File(path);
    if (file.existsSync()) file.deleteSync();
  } catch (_) {}
}
