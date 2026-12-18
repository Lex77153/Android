import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

// Снимок: путь к файлу в папке приложения и время съёмки.
class CapturedPhoto {
  final String path;
  final DateTime takenAt;

  const CapturedPhoto({required this.path, required this.takenAt});
}

// Интерфейс камеры: в тестах подставляется фейк.
// Галереи в приложении нет — только съёмка «здесь и сейчас».
abstract class CameraService {
  // null — пользователь отменил съёмку.
  Future<CapturedPhoto?> takePhoto();
}

class DeviceCameraService implements CameraService {
  final ImagePicker _picker = ImagePicker();

  @override
  Future<CapturedPhoto?> takePhoto() async {
    // ImageSource.camera — только камера, выбрать из галереи нельзя.
    final shot = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (shot == null) return null;

    // Копируем снимок в папку приложения: кэш камеры могут очистить.
    final dir = await getApplicationDocumentsDirectory();
    final takenAt = DateTime.now();
    final target = '${dir.path}/report_${takenAt.millisecondsSinceEpoch}.jpg';
    await File(shot.path).copy(target);
    return CapturedPhoto(path: target, takenAt: takenAt);
  }
}
