import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';

// Дата по правилам языка интерфейса: 31.12.2026 (ru, kk), 12/31/2026 (en).
// locale — код языка: context.l10n.localeName.
String formatDate(DateTime d, String locale) =>
    DateFormat.yMd(locale).format(d);

// Дата и время: 31.12.2026 14:05
String formatDateTime(DateTime d, String locale) =>
    DateFormat.yMd(locale).add_Hm().format(d);

// Координаты одной строкой.
String formatCoords(double lat, double lng) =>
    '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

// Подпись срока: «осталось 3 дня» / «на 2 дня» (просрочено; слово «Просрочено»
// уже есть в бейдже) / «исправлено за 2 дня». Склонение — ICU-плюралы в ARB.
String deadlineText(Report r, AppLocalizations l) {
  if (!r.isActive) return l.fixedInLower(r.daysToFix);
  if (r.isOverdue) return l.overdueByLower(r.daysOverdue);
  return l.daysLeftLower(r.daysLeft);
}

// Короткая дата и время для плашки «нет интернета»: 18.12 21:40.
String formatShortDateTime(DateTime d, String locale) =>
    DateFormat.Md(locale).add_Hm().format(d);
