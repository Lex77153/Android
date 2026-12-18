import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/widgets/phone_formatter.dart';

TextEditingValue _type(String old, String text) =>
    const PhoneInputFormatter().formatEditUpdate(
      TextEditingValue(text: old),
      TextEditingValue(text: text),
    );

void main() {
  test('набор цифр по одной расставляет маску', () {
    var text = '';
    for (final digit in '7011234567'.split('')) {
      text = _type(text, text + digit).text;
    }
    // Первая «7» — код страны, дальше идут цифры номера.
    expect(text, '+7 (011) 234-56-7');
  });

  test('первая цифра 7 или 8 даёт префикс', () {
    expect(_type('', '7').text, '+7 (');
    expect(_type('', '8').text, '+7 (');
  });

  test('номер целиком в разных записях', () {
    for (final input in [
      '+77011234567',
      '87011234567',
      '7011234567',
      '+7 (701) 123-45-67',
    ]) {
      expect(_type('', input).text, '+7 (701) 123-45-67', reason: input);
    }
  });

  test('промежуточные состояния', () {
    expect(_type('+7 (', '+7 (7').text, '+7 (7');
    expect(_type('+7 (70', '+7 (701').text, '+7 (701');
    expect(_type('+7 (701', '+7 (7011').text, '+7 (701) 1');
    expect(_type('+7 (701) 123', '+7 (701) 1234').text, '+7 (701) 123-4');
    expect(
      _type('+7 (701) 123-45', '+7 (701) 123-456').text,
      '+7 (701) 123-45-6',
    );
  });

  test('лишние цифры отбрасываются', () {
    expect(
      _type('+7 (701) 123-45-67', '+7 (701) 123-45-678').text,
      '+7 (701) 123-45-67',
    );
  });

  test('буквы и знаки не попадают в поле', () {
    expect(_type('', 'abc').text, '');
    expect(_type('+7 (701', '+7 (701x').text, '+7 (701');
  });

  test('стирание: убирает цифры и в конце очищает поле', () {
    expect(_type('+7 (701) 1', '+7 (701) ').text, '+7 (701');
    expect(_type('+7 (7', '+7 (').text, '');
  });

  test('курсор всегда в конце', () {
    final v = _type('', '87011234567');
    expect(v.selection.baseOffset, v.text.length);
  });
}
