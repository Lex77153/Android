import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/models/citizen_profile.dart';

void main() {
  test('toJson и fromJson', () {
    const p = CitizenProfile(
      name: 'Мейрам Даниял',
      firstName: 'Даниял',
      phone: '+77077777777',
      city: 'Астана',
      email: 'a@b.kz',
    );
    final copy = CitizenProfile.fromJson(p.toJson());
    expect(copy.name, 'Мейрам Даниял');
    expect(copy.firstName, 'Даниял');
    expect(copy.phone, '+77077777777');
    expect(copy.city, 'Астана');
    expect(copy.email, 'a@b.kz');
  });

  test('отсутствующие поля получают значения по умолчанию', () {
    final p = CitizenProfile.fromJson({'name': 'Иван'});
    expect(p.phone, '');
    expect(p.city, '');
    expect(p.firstName, '');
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

  test('greetingName: заданное имя или первое слово ФИО', () {
    expect(
      const CitizenProfile(
        name: 'Мейрам Даниял',
        firstName: 'Даниял',
      ).greetingName,
      'Даниял',
    );
    expect(const CitizenProfile(name: 'Иван Петров').greetingName, 'Иван');
    expect(const CitizenProfile(name: '  ').greetingName, '');
  });
}
