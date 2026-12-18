import '../models/report.dart';

String _two(int n) => n.toString().padLeft(2, '0');

// Дата: 31.12.2026
String formatDate(DateTime d) => '${_two(d.day)}.${_two(d.month)}.${d.year}';

// Дата и время: 31.12.2026 14:05
String formatDateTime(DateTime d) =>
    '${formatDate(d)} ${_two(d.hour)}:${_two(d.minute)}';

// «5 мин. назад», «3 ч. назад», «2 дн. назад».
String timeAgo(DateTime d, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(d);
  if (diff.inMinutes < 1) return 'только что';
  if (diff.inMinutes < 60) return '${diff.inMinutes} мин. назад';
  if (diff.inHours < 24) return '${diff.inHours} ч. назад';
  return '${diff.inDays} дн. назад';
}

// Номер обращения: у своих — последние 6 цифр id, у городских — сам id.
String reportNumber(Report r) {
  final digits = r.id.replaceAll(RegExp(r'\D'), '');
  if (r.isMine && digits.length > 6) return digits.substring(digits.length - 6);
  return r.id;
}

// Координаты одной строкой.
String formatCoords(double lat, double lng) =>
    '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

// Подпись срока: «осталось 3 дн.» / «просрочено» / «исправлено за 2 дн.».
String deadlineText(Report r) {
  if (!r.isActive) return 'исправлено за ${r.daysToFix} дн.';
  if (r.isOverdue) return 'просрочено';
  return 'осталось ${r.daysLeft} дн.';
}
