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

// Координаты одной строкой.
String formatCoords(double lat, double lng) =>
    '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

// Подпись срока: «осталось 3 дн.» / «на 2 дн.» (просрочено; слово «Просрочено»
// уже есть в бейдже) / «исправлено за 2 дн.».
String deadlineText(Report r) {
  if (!r.isActive) return 'исправлено за ${r.daysToFix} дн.';
  if (r.isOverdue) return 'на ${r.daysOverdue} дн.';
  return 'осталось ${r.daysLeft} дн.';
}
