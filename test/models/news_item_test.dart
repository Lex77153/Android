import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/models/news_item.dart';

void main() {
  group('parseRfc822', () {
    test('учитывает часовой пояс +0500', () {
      final d = NewsItem.parseRfc822('Fri, 18 Dec 2026 21:49:25 +0500');
      expect(d, DateTime.utc(2026, 12, 18, 16, 49, 25));
      expect(d!.isUtc, isTrue);
    });

    test('GMT, UT и Z — это UTC', () {
      final want = DateTime.utc(2026, 12, 18, 15, 30, 10);
      expect(NewsItem.parseRfc822('Fri, 18 Dec 2026 15:30:10 GMT'), want);
      expect(NewsItem.parseRfc822('Fri, 18 Dec 2026 15:30:10 UT'), want);
      expect(NewsItem.parseRfc822('Fri, 18 Dec 2026 15:30:10 Z'), want);
    });

    test('отрицательный пояс и переход через полночь', () {
      expect(
        NewsItem.parseRfc822('Sat, 19 Dec 2026 01:15:00 -0300'),
        DateTime.utc(2026, 12, 19, 4, 15),
      );
      expect(
        NewsItem.parseRfc822('Fri, 1 Jan 2027 00:30:00 +0500'),
        DateTime.utc(2026, 12, 31, 19, 30),
      );
    });

    test('без дня недели и секунд', () {
      expect(
        NewsItem.parseRfc822('18 Dec 2026 21:49 +0500'),
        DateTime.utc(2026, 12, 18, 16, 49),
      );
    });

    test('мусор и null -> null', () {
      expect(NewsItem.parseRfc822(null), isNull);
      expect(NewsItem.parseRfc822(''), isNull);
      expect(NewsItem.parseRfc822('вчера вечером'), isNull);
      expect(NewsItem.parseRfc822('Fri, 18 Foo 2026 21:49:25 +0500'), isNull);
    });
  });

  group('cleanSummary', () {
    test('убирает теги и сущности', () {
      expect(
        NewsItem.cleanSummary(
          '<p>Привет, <b>мир</b>!&nbsp;&laquo;Да&raquo; &amp; &#8470;5 &#x41;</p>',
        ),
        'Привет, мир ! «Да» & №5 A',
      );
    });

    test('схлопывает пробелы и переводы строк', () {
      expect(NewsItem.cleanSummary('  а \n\n  б\t в  '), 'а б в');
    });

    test('обрезает до ~200 символов с многоточием', () {
      final s = NewsItem.cleanSummary('слово ' * 100);
      expect(s.length, lessThanOrEqualTo(NewsItem.maxSummaryLength + 1));
      expect(s.endsWith('…'), isTrue);
    });

    test('короткий текст не трогает, неизвестную сущность оставляет', () {
      expect(NewsItem.cleanSummary('Коротко &foo; тут'), 'Коротко &foo; тут');
    });
  });
}
