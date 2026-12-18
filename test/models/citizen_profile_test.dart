import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/models/citizen_profile.dart';

void main() {
  test('toJson и fromJson', () {
    const p = CitizenProfile(
      name: 'Даниэл',
      phone: '+77011234567',
      city: 'Астана',
      email: 'a@b.kz',
    );
    final copy = CitizenProfile.fromJson(p.toJson());
    expect(copy.name, 'Даниэл');
    expect(copy.phone, '+77011234567');
    expect(copy.city, 'Астана');
    expect(copy.email, 'a@b.kz');
  });

  test('отсутствующие поля получают значения по умолчанию', () {
    final p = CitizenProfile.fromJson({'name': 'Иван'});
    expect(p.phone, '');
    expect(p.city, 'Алматы');
  });

  test('canReport: нужно непустое имя', () {
    expect(const CitizenProfile(name: 'Иван').canReport, isTrue);
    expect(const CitizenProfile(name: '  ').canReport, isFalse);
  });

  test('copyWith меняет только указанное поле', () {
    const p = CitizenProfile(name: 'Иван', phone: '+77010000000');
    final c = p.copyWith(name: 'Пётр');
    expect(c.name, 'Пётр');
    expect(c.phone, '+77010000000');
  });
}
