// Одна новость из RSS-ленты Tengrinews.kz. Полный текст статьи не храним:
// только заголовок, анонс и ссылку (уважаем авторские права).
class NewsItem {
  final String title;
  final String link;
  final String summary; // анонс без HTML, до ~200 символов
  final DateTime? publishedAt; // в UTC; null, если дата не разобралась
  final String? imageUrl;

  const NewsItem({
    required this.title,
    required this.link,
    required this.summary,
    this.publishedAt,
    this.imageUrl,
  });

  static const int maxSummaryLength = 200;

  // Убирает HTML-теги и сущности, схлопывает пробелы, обрезает до ~200 символов.
  static String cleanSummary(String html) {
    var text = html.replaceAll(RegExp(r'<[^>]*>'), ' ');
    text = _decodeEntities(text);
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.length > maxSummaryLength) {
      text = '${text.substring(0, maxSummaryLength).trimRight()}…';
    }
    return text;
  }

  static const Map<String, String> _named = {
    'amp': '&',
    'lt': '<',
    'gt': '>',
    'quot': '"',
    'apos': "'",
    'nbsp': ' ',
    'laquo': '«',
    'raquo': '»',
    'ndash': '–',
    'mdash': '—',
    'hellip': '…',
  };

  static String _decodeEntities(String text) {
    return text.replaceAllMapped(RegExp(r'&(#x[0-9a-fA-F]+|#\d+|[a-zA-Z]+);'), (
      m,
    ) {
      final body = m.group(1)!;
      if (body.startsWith('#x') || body.startsWith('#X')) {
        final code = int.tryParse(body.substring(2), radix: 16);
        return code == null ? m.group(0)! : String.fromCharCode(code);
      }
      if (body.startsWith('#')) {
        final code = int.tryParse(body.substring(1));
        return code == null ? m.group(0)! : String.fromCharCode(code);
      }
      return _named[body] ?? m.group(0)!;
    });
  }

  static const List<String> _months = [
    'jan', 'feb', 'mar', 'apr', 'may', 'jun',
    'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
  ];

  // RFC-822: «Fri, 18 Dec 2026 21:49:25 +0500» -> момент времени в UTC.
  // День недели и секунды необязательны; зона: +hhmm, -hhmm, GMT, UT, Z.
  static DateTime? parseRfc822(String? text) {
    if (text == null) return null;
    final m = RegExp(
      r'^\s*(?:[A-Za-z]{3},\s*)?(\d{1,2})\s+([A-Za-z]{3})[a-z]*\s+(\d{4})'
      r'\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|GMT|UT|Z)?\s*$',
    ).firstMatch(text);
    if (m == null) return null;
    final month = _months.indexOf(m.group(2)!.toLowerCase());
    if (month < 0) return null;
    var utc = DateTime.utc(
      int.parse(m.group(3)!),
      month + 1,
      int.parse(m.group(1)!),
      int.parse(m.group(4)!),
      int.parse(m.group(5)!),
      int.tryParse(m.group(6) ?? '0') ?? 0,
    );
    final zone = m.group(7);
    if (zone != null && (zone.startsWith('+') || zone.startsWith('-'))) {
      final sign = zone.startsWith('-') ? -1 : 1;
      final offset = Duration(
        hours: int.parse(zone.substring(1, 3)),
        minutes: int.parse(zone.substring(3, 5)),
      );
      // Местное время минус смещение зоны = UTC.
      utc = sign > 0 ? utc.subtract(offset) : utc.add(offset);
    }
    return utc;
  }
}
