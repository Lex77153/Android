import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/services/version_utils.dart';

void main() {
  test('версии сравниваются по числам, а не по тексту', () {
    expect(compareVersions('0.10.0', '0.9.0'), greaterThan(0));
    expect(compareVersions('0.9.0', '0.10.0'), lessThan(0));
    expect(compareVersions('1.0.0', '0.99.99'), greaterThan(0));
    expect(compareVersions('0.4.0', '0.4.0'), 0);
  });

  test('номер сборки и разная длина не мешают', () {
    expect(compareVersions('0.4.0+4', '0.4.0'), 0);
    expect(compareVersions('0.4', '0.4.0'), 0);
    expect(compareVersions('0.4.1', '0.4'), greaterThan(0));
  });

  test('мусор считается нулями', () {
    expect(compareVersions('abc', '0.0.0'), 0);
  });
}
