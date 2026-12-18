import 'package:flutter/services.dart';

// Маска телефона «+7 (7XX) XXX-XX-XX»: пользователь вводит только цифры,
// скобки, пробелы и дефисы расставляются сами. Пакетов для этого не нужно.
class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  // Не больше 10 цифр после кода страны.
  static const int maxLocalDigits = 10;

  // Из набранного текста берём 10 цифр номера без кода страны.
  static String localDigits(String text) {
    var digits = text.replaceAll(RegExp(r'\D'), '');
    // Код страны (7 или 8) отбрасываем: в маске он уже есть.
    // «+7 (701…» и вставленное «87011234567» — это код страны;
    // первая цифра 7 или 8 при наборе с нуля — тоже.
    final hasCode = text.trimLeft().startsWith('+') || digits.length >= 11;
    final firstIsCode = digits.isNotEmpty && '78'.contains(digits[0]);
    if (firstIsCode && (hasCode || digits.length == 1)) {
      digits = digits.substring(1);
    }
    return digits.length > maxLocalDigits
        ? digits.substring(0, maxLocalDigits)
        : digits;
  }

  // «7011» -> «+7 (701) 1».
  static String format(String local) {
    final b = StringBuffer('+7 (');
    b.write(local.substring(0, local.length < 3 ? local.length : 3));
    if (local.length > 3) {
      b.write(') ');
      b.write(local.substring(3, local.length < 6 ? local.length : 6));
    }
    if (local.length > 6) {
      b.write('-');
      b.write(local.substring(6, local.length < 8 ? local.length : 8));
    }
    if (local.length > 8) {
      b.write('-');
      b.write(local.substring(8));
    }
    return b.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final local = localDigits(newValue.text);
    final deleting = newValue.text.length < oldValue.text.length;
    // Всё стёрли — поле снова пустое (без «висящего» +7).
    final String text;
    if (local.isEmpty) {
      final typedDigit = RegExp(r'\d').hasMatch(newValue.text);
      text = (deleting || !typedDigit) ? '' : '+7 (';
    } else {
      text = format(local);
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
