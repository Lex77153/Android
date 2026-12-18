import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:soobshi/l10n/app_localizations.dart';
import 'package:soobshi/models/report.dart';
import 'package:soobshi/widgets/formatters.dart';

import '../fakes.dart';

AppLocalizations _l(String code) => lookupAppLocalizations(Locale(code));

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ru');
    await initializeDateFormatting('kk');
    await initializeDateFormatting('en');
  });

  test('ru: дни склоняются (1 день, 2 дня, 5 дней, 11 дней, 21 день)', () {
    final l = _l('ru');
    expect(l.daysLeftLower(1), 'осталось 1 день');
    expect(l.daysLeftLower(2), 'осталось 2 дня');
    expect(l.daysLeftLower(5), 'осталось 5 дней');
    expect(l.daysLeftLower(11), 'осталось 11 дней');
    expect(l.daysLeftLower(21), 'осталось 21 день');
    expect(l.daysLeftLower(0), 'осталось 0 дней');
    expect(l.fixedInCapital(3), 'Исправлено за 3 дня');
    expect(l.daysLeftOfTotal(5, 7), 'Осталось 5 дней из 7');
  });

  test('en: one / other', () {
    final l = _l('en');
    expect(l.daysLeftLower(1), '1 day left');
    expect(l.daysLeftLower(3), '3 days left');
    expect(l.fixedInCapital(1), 'Fixed in 1 day');
    expect(l.fixedInCapital(2), 'Fixed in 2 days');
  });

  test('kk: после числительного слово не меняется', () {
    final l = _l('kk');
    expect(l.daysLeftLower(1), '1 күн қалды');
    expect(l.daysLeftLower(5), '5 күн қалды');
    expect(l.overdueAgo(2), 'Мерзімі 2 күн бұрын өтті');
  });

  test('deadlineText: осталось / исправлено / просрочено', () {
    final l = _l('ru');
    final active = makeReport(
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    );
    expect(deadlineText(active, l), startsWith('осталось '));
    final overdue = makeReport(
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    );
    expect(deadlineText(overdue, l), startsWith('на '));
    final fixed = makeReport(
      status: ReportStatus.fixed,
      createdAt: DateTime(2026, 1, 1),
      fixedAt: DateTime(2026, 1, 4),
    );
    expect(deadlineText(fixed, l), 'исправлено за 3 дня');
  });

  test('даты форматируются по языку интерфейса', () {
    final d = DateTime(2026, 12, 31, 14, 5);
    expect(formatDate(d, 'ru'), '31.12.2026');
    expect(formatDate(d, 'en'), '12/31/2026');
    expect(formatDateTime(d, 'ru'), contains('14:05'));
  });
}
