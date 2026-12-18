import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:eskert/services/camera_service.dart';

import '../fakes.dart';

void main() {
  group('photoStateForCode', () {
    test('отказ в доступе', () {
      expect(
        photoStateForCode('camera_access_denied'),
        PhotoState.permissionDenied,
      );
      expect(
        photoStateForCode('camera_access_denied_without_prompt'),
        PhotoState.permissionDenied,
      );
    });

    test('прочие коды — ошибка', () {
      expect(photoStateForCode('invalid_image'), PhotoState.error);
      expect(photoStateForCode('already_active'), PhotoState.error);
    });
  });

  group('фейковая камера', () {
    test('каждое состояние возвращается как есть', () async {
      final photo = CapturedPhoto(path: 'a.jpg', takenAt: DateTime(2026));
      final ok = await FakeCameraService(photo: photo).takePhoto();
      expect(ok.state, PhotoState.ok);
      expect(ok.photo, photo);

      final cancelled = await FakeCameraService().takePhoto();
      expect(cancelled.state, PhotoState.cancelled);
      expect(cancelled.photo, isNull);

      for (final s in [PhotoState.permissionDenied, PhotoState.error]) {
        final r = await FakeCameraService(photo: photo, state: s).takePhoto();
        expect(r.state, s);
        expect(r.photo, isNull);
      }
    });
  });

  group('deletePhotoFile', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('eskert_photo'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('удаляет существующий файл', () async {
      final file = File('${dir.path}/a.jpg')..writeAsStringSync('x');
      deletePhotoFile(file.path);
      expect(file.existsSync(), isFalse);
    });

    test('несуществующий файл — не ошибка', () async {
      deletePhotoFile('${dir.path}/nope.jpg');
    });
  });
}
