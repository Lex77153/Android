import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soobshi/models/citizen_profile.dart';
import 'package:soobshi/providers/profile_provider.dart';
import 'package:soobshi/services/storage_service.dart';

void main() {
  const initial = CitizenProfile(name: 'Иван');
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('сначала профиль по умолчанию', () async {
    final p = ProfileProvider(
      await StorageService.create(),
      'a',
      initial: initial,
    );
    expect(p.profile.name, 'Иван');
    expect(p.canReport, isTrue);
  });

  test('обновление сохраняется и читается после перезапуска', () async {
    final s = await StorageService.create();
    final p = ProfileProvider(s, 'a', initial: initial);
    p.update(const CitizenProfile(name: 'Пётр', phone: '+77011112233'));

    final again = ProfileProvider(
      await StorageService.create(),
      'a',
      initial: initial,
    );
    expect(again.profile.name, 'Пётр');
    expect(again.profile.phone, '+77011112233');
    // У другого аккаунта профиль не изменился.
    expect(ProfileProvider(s, 'b', initial: initial).profile.name, 'Иван');
  });

  test('пустое имя -> отправлять обращения нельзя', () async {
    final p = ProfileProvider(
      await StorageService.create(),
      'a',
      initial: initial,
    );
    p.update(const CitizenProfile(name: ''));
    expect(p.canReport, isFalse);
  });
}
