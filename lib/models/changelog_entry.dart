// Запись журнала изменений: версия, дата и пункты на трёх языках.
class ChangelogEntry {
  final String version;
  final DateTime? date;
  final Map<String, List<String>> changes;

  const ChangelogEntry({
    required this.version,
    required this.date,
    required this.changes,
  });

  factory ChangelogEntry.fromJson(Map<String, dynamic> json) {
    final raw = json['changes'] as Map<String, dynamic>;
    return ChangelogEntry(
      version: json['version'] as String,
      date: DateTime.tryParse(json['date'] as String? ?? ''),
      changes: {
        for (final e in raw.entries)
          e.key: (e.value as List).map((x) => x as String).toList(),
      },
    );
  }

  // Пункты на языке интерфейса; если перевода нет — русские, затем английские.
  List<String> changesFor(String languageCode) =>
      changes[languageCode] ?? changes['ru'] ?? changes['en'] ?? const [];
}
