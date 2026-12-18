import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soobshi/providers/supports_provider.dart';
import 'package:soobshi/services/storage_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('поддержка включается и снимается', () async {
    final s = SupportsProvider(await StorageService.create(), 'a');
    var notified = 0;
    s.addListener(() => notified++);

    s.toggle('r1');
    expect(s.isSupported('r1'), isTrue);
    expect(s.count, 1);
    s.toggle('r1');
    expect(s.isSupported('r1'), isFalse);
    expect(s.count, 0);
    expect(notified, 2);
  });

  test('сохраняется после перезапуска, у аккаунтов раздельно', () async {
    final storage = await StorageService.create();
    SupportsProvider(storage, 'a').toggle('r1');

    final again = SupportsProvider(await StorageService.create(), 'a');
    expect(again.isSupported('r1'), isTrue);
    expect(SupportsProvider(storage, 'b').isSupported('r1'), isFalse);
  });
}
