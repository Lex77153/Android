import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soobshi/providers/auth_provider.dart';
import 'package:soobshi/services/storage_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('вход, неверный пароль и выход', () async {
    final storage = await StorageService.create();
    final auth = AuthProvider(storage);
    expect(auth.account, isNull);

    expect(auth.login('don4ik@mail.kz', 'wrong'), isFalse);
    expect(auth.account, isNull);

    var notified = 0;
    auth.addListener(() => notified++);
    expect(auth.login('don4ik@mail.kz', '123'), isTrue);
    expect(auth.account!.id, 'daniel');
    expect(notified, 1);

    auth.logout();
    expect(auth.account, isNull);
    expect(storage.loadCurrentUser(), isNull);
  });

  test('вход переживает перезапуск', () async {
    final storage = await StorageService.create();
    AuthProvider(storage).login('almassbb@mail.kz', '456');

    final restarted = AuthProvider(await StorageService.create());
    expect(restarted.account!.id, 'almazbek');
  });
}
