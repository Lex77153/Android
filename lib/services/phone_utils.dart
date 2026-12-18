// Номера телефонов Казахстана: нормализация и красивый вывод.

// Текст ошибки для экрана входа.
const String kPhoneFormatError = 'Введите номер в формате +7 (7XX) XXX-XX-XX';

// Приводит номер к виду «77011234567» (11 цифр, код страны 7).
// Принимает +77011234567, 87011234567, 7011234567, с пробелами, скобками
// и дефисами. Если это не мобильный номер Казахстана (после кода страны
// должна идти 7), возвращает null.
String? normalizePhone(String input) {
  final text = input.trim();
  // Кроме цифр допустимы только знаки, которые ставит маска.
  if (text.isEmpty || !RegExp(r'^[\d+\s()\-]+$').hasMatch(text)) return null;
  final digits = text.replaceAll(RegExp(r'\D'), '');

  final String local; // 10 цифр без кода страны
  if (digits.length == 11 && (digits[0] == '7' || digits[0] == '8')) {
    local = digits.substring(1);
  } else if (digits.length == 10) {
    local = digits;
  } else {
    return null;
  }
  // Мобильные номера Казахстана: +7 7XX.
  if (!local.startsWith('7')) return null;
  return '7$local';
}

// «77011234567» -> «+7 (701) 123-45-67». Не номер — возвращаем как есть.
String formatPhone(String normalized) {
  final n = normalizePhone(normalized);
  if (n == null) return normalized;
  return '+7 (${n.substring(1, 4)}) ${n.substring(4, 7)}-'
      '${n.substring(7, 9)}-${n.substring(9, 11)}';
}
