import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/models/report.dart';

void main() {
  final now = DateTime(2026, 6, 10, 12);

  Map<String, dynamic> serverJson() => {
    'id': 'r1',
    'category': 'hatch',
    'description': 'Открытый люк',
    'address': 'улица Манаса, 34',
    'lat': 43.2354,
    'lng': 76.9112,
    'accuracy': 6.2,
    'created_hours_ago': 30,
    'status': 'inProgress',
    'fixed_hours_ago': null,
    'author_name': 'Айгерим',
    'supporters': 87,
  };

  group('Report.fromJson', () {
    test('формат сервера: возраст в часах переводится в дату', () {
      final r = Report.fromJson(serverJson(), now: now);
      expect(r.id, 'r1');
      expect(r.category, ReportCategory.hatch);
      expect(r.status, ReportStatus.inProgress);
      expect(r.createdAt, now.subtract(const Duration(hours: 30)));
      expect(r.fixedAt, isNull);
      expect(r.supporters, 87);
      expect(r.isMine, isFalse);
    });

    test('fixed_hours_ago даёт fixedAt', () {
      final json = serverJson()
        ..['status'] = 'fixed'
        ..['fixed_hours_ago'] = 5;
      final r = Report.fromJson(json, now: now);
      expect(r.fixedAt, now.subtract(const Duration(hours: 5)));
    });

    test('формат хранилища: ISO-даты', () {
      final json = serverJson()
        ..remove('created_hours_ago')
        ..['created_at'] = '2026-06-01T10:00:00.000'
        ..['fixed_at'] = '2026-06-03T10:00:00.000';
      final r = Report.fromJson(json, now: now);
      expect(r.createdAt, DateTime(2026, 6, 1, 10));
      expect(r.fixedAt, DateTime(2026, 6, 3, 10));
    });

    test('координаты int и double одинаково читаются как double', () {
      final json = serverJson()
        ..['lat'] = 43
        ..['lng'] = 76.5;
      final r = Report.fromJson(json, now: now);
      expect(r.lat, 43.0);
      expect(r.lat, isA<double>());
      expect(r.lng, 76.5);
    });

    test('неизвестная категория и статус -> значения по умолчанию', () {
      final json = serverJson()
        ..['category'] = 'unknown'
        ..['status'] = 'strange';
      final r = Report.fromJson(json, now: now);
      expect(r.category, ReportCategory.other);
      expect(r.status, ReportStatus.accepted);
    });

    test('нет даты -> FormatException', () {
      final json = serverJson()..remove('created_hours_ago');
      expect(() => Report.fromJson(json, now: now), throwsFormatException);
    });

    test('нет обязательного поля -> TypeError', () {
      final json = serverJson()..remove('lat');
      expect(() => Report.fromJson(json, now: now), throwsA(isA<TypeError>()));
    });
  });

  test('toJson -> fromJson возвращает то же обращение', () {
    final original = Report(
      id: 'my_1',
      category: ReportCategory.lighting,
      description: 'Не горит фонарь',
      address: 'улица Абая, 5',
      lat: 43.25,
      lng: 76.92,
      accuracy: 12.5,
      createdAt: DateTime(2026, 6, 1, 10),
      status: ReportStatus.fixed,
      fixedAt: DateTime(2026, 6, 6, 10),
      authorName: 'Даниэл',
      supporters: 3,
      photoPath: '/data/photo.jpg',
      isMine: true,
    );
    final copy = Report.fromJson(original.toJson(), now: now);
    expect(copy.toJson(), original.toJson());
    expect(copy.photoPath, '/data/photo.jpg');
    expect(copy.isMine, isTrue);
    expect(copy.createdAt, original.createdAt);
  });

  group('срок исправления', () {
    final created = DateTime(2026, 6, 1, 12);
    final report = Report.fromJson({
      'id': 'x',
      'category': 'road',
      'description': 'd',
      'address': 'a',
      'lat': 43.2,
      'lng': 76.9,
      'created_at': created.toIso8601String(),
    });

    test('deadline = createdAt + 7 дней', () {
      expect(report.deadline, DateTime(2026, 6, 8, 12));
    });

    test('daysLeft округляется вверх', () {
      expect(report.daysLeftAt(DateTime(2026, 6, 1, 12)), 7);
      expect(report.daysLeftAt(DateTime(2026, 6, 3, 13)), 5);
      expect(report.daysLeftAt(DateTime(2026, 6, 8, 11)), 1);
    });

    test('после срока daysLeft = 0 и isOverdue = true', () {
      final late = DateTime(2026, 6, 9);
      expect(report.daysLeftAt(late), 0);
      expect(report.isOverdueAt(late), isTrue);
      expect(report.isOverdueAt(DateTime(2026, 6, 5)), isFalse);
    });

    test('исправленное обращение не бывает просроченным', () {
      final fixed = report.copyWith(status: ReportStatus.fixed);
      expect(fixed.isActive, isFalse);
      expect(fixed.isOverdueAt(DateTime(2026, 7, 1)), isFalse);
    });
  });

  group('Report.number и daysOverdueAt', () {
    Report make(String id, {bool mine = false}) => Report(
      id: id,
      category: ReportCategory.road,
      description: 'd',
      address: 'a',
      lat: 0,
      lng: 0,
      createdAt: now,
      isMine: mine,
    );

    test('городские: r001 -> 1001, r1 -> 1001, r024 -> 1024', () {
      expect(make('r001').number, 1001);
      expect(make('r1').number, 1001);
      expect(make('r024').number, 1024);
    });

    test('свои: стабильное 6-значное число', () {
      final r = make('my1781234567890', mine: true);
      expect(r.number, make('my1781234567890', mine: true).number);
      expect(r.number, inInclusiveRange(100000, 999999));
      expect(make('my1781234567891', mine: true).number, isNot(r.number));
    });

    test('id без цифр даёт стабильное число', () {
      expect(make('abc').number, make('abc').number);
      expect(make('abc').number, inInclusiveRange(100000, 999999));
    });

    test('daysOverdueAt: минимум 1, дальше считает дни', () {
      final r = make('r1');
      expect(r.daysOverdueAt(r.deadline.add(const Duration(hours: 3))), 1);
      expect(
        r.daysOverdueAt(r.deadline.add(const Duration(days: 3, hours: 2))),
        3,
      );
    });
  });
}
