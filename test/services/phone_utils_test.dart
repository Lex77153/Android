import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/services/phone_utils.dart';

void main() {
  group('normalizePhone', () {
    test('все допустимые записи дают 77011234567', () {
      for (final input in [
        '+77011234567',
        '87011234567',
        '7011234567',
        '77011234567',
        '+7 (701) 123-45-67',
        '8 701 123 45 67',
        '  +7(701)123-45-67 ',
        '701-123-45-67',
      ]) {
        expect(normalizePhone(input), '77011234567', reason: input);
      }
    });

    test('не мобильный номер Казахстана — null', () {
      for (final input in [
        '',
        '   ',
        '+71234567890', // после кода страны не 7
        '+7 (495) 123-45-67',
        '+380501234567', // другая страна
        '+770112345', // слишком короткий
        '+770112345678', // слишком длинный
        '7011234',
        '+7 (701) 123-45-6a', // буква
        'abc',
        '+7/701/123/45/67', // чужие разделители
      ]) {
        expect(normalizePhone(input), isNull, reason: input);
      }
    });
  });

  group('formatPhone', () {
    test('нормализованный номер -> с маской', () {
      expect(formatPhone('77011234567'), '+7 (701) 123-45-67');
      expect(formatPhone('+77027654321'), '+7 (702) 765-43-21');
    });

    test('не номер возвращается как есть', () {
      expect(formatPhone('abc'), 'abc');
    });
  });
}
