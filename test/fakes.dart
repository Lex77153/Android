import 'package:soobshi/models/report.dart';
import 'package:soobshi/services/camera_service.dart';
import 'package:soobshi/services/location_service.dart';

// Фейковая камера: возвращает заранее заданный снимок (или null — отмена).
class FakeCameraService implements CameraService {
  CapturedPhoto? photo;
  int calls = 0;

  FakeCameraService({this.photo});

  @override
  Future<CapturedPhoto?> takePhoto() async {
    calls++;
    return photo;
  }
}

// Фейковый GPS: возвращает заранее заданное местоположение.
class FakeLocationService implements LocationService {
  LocationResult result;
  LocationStatus? openedSettingsFor;

  FakeLocationService(this.result);

  @override
  Future<LocationResult> getCurrent() async => result;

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
