// Сравнение версий по числам: 0.10.0 > 0.9.0. Номер сборки («+4») отбрасывается.
List<int> _parts(String version) => version
    .split('+')
    .first
    .split('.')
    .map((p) => int.tryParse(p.trim()) ?? 0)
    .toList();

// <0, если a < b; 0 — равны; >0, если a > b.
int compareVersions(String a, String b) {
  final x = _parts(a);
  final y = _parts(b);
  final n = x.length > y.length ? x.length : y.length;
  for (var i = 0; i < n; i++) {
    final p = i < x.length ? x[i] : 0;
    final q = i < y.length ? y[i] : 0;
    if (p != q) return p.compareTo(q);
  }
  return 0;
}
