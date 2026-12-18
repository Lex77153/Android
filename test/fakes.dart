import 'package:eskert/models/report.dart';
import 'package:eskert/services/camera_service.dart';
import 'package:eskert/services/location_service.dart';

// Фейковая камера: возвращает заданный результат. photo: null — отмена съёмки;
// state — любое другое состояние (отказ в доступе, ошибка).
class FakeCameraService implements CameraService {
  CapturedPhoto? photo;
  PhotoState? state;
  int calls = 0;
  int settingsOpened = 0;

  FakeCameraService({this.photo, this.state});

  @override
  Future<PhotoResult> takePhoto() async {
    calls++;
    final s = state;
    if (s != null && s != PhotoState.ok) return PhotoResult.failure(s);
    final p = photo;
    return p == null
        ? const PhotoResult.failure(PhotoState.cancelled)
        : PhotoResult.ok(p);
  }

  @override
  Future<void> openSettings() async {
    settingsOpened++;
  }
}

// Фейковый GPS: возвращает заранее заданное местоположение.
class FakeLocationService implements LocationService {
  LocationResult result;
  LocationStatus? openedSettingsFor;
  String? lastLanguageCode;

  FakeLocationService(this.result);

  @override
  Future<LocationResult> getCurrent({String languageCode = 'ru'}) async {
    lastLanguageCode = languageCode;
    return result;
  }

  @override
  Future<void> openSettings(LocationStatus status) async {
    openedSettingsFor = status;
  }
}

// Нормальное местоположение в центре Алматы.
const LocationResult goodLocation = LocationResult(
  status: LocationStatus.ok,
  lat: 43.25,
  lng: 76.92,
  accuracy: 10,
  address: 'проспект Абая, 1',
);

// Короткий конструктор обращения для тестов.
Report makeReport({
  String id = 'r1',
  ReportCategory category = ReportCategory.road,
  String description = 'Яма на дороге',
  String address = 'улица Абая, 1',
  ReportStatus status = ReportStatus.accepted,
  DateTime? createdAt,
  DateTime? fixedAt,
  bool isMine = false,
}) {
  return Report(
    id: id,
    category: category,
    description: description,
    address: address,
    lat: 43.25,
    lng: 76.92,
    accuracy: 10,
    createdAt: createdAt ?? DateTime(2026, 1, 1, 12),
    status: status,
    fixedAt: fixedAt,
    isMine: isMine,
  );
}
