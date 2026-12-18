import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soobshi/models/citizen_profile.dart';
import 'package:soobshi/services/auth_service.dart';
import 'package:soobshi/services/storage_service.dart';

import '../fakes.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('данные двух аккаунтов не смешиваются', () async {
    final s = await StorageService.create();
    await s.saveMyReports('a', [makeReport(id: 'a1', isMine: true)]);
    await s.saveSupported('a', {'r1'});
    await s.saveDarkMode('a', true);

    expect(s.loadMyReports('b'), isEmpty);
    expect(s.loadSupported('b'), isEmpty);
    expect(s.loadDarkMode('b'), isNull);
    expect(s.loadMyReports('a').single.id, 'a1');
    expect(s.loadSupported('a'), {'r1'});
    expect(s.loadDarkMode('a'), isTrue);
  });

  test('профиль и текущий пользователь сохраняются', () async {
    final s = await StorageService.create();
    await s.saveProfile(
      'a',
      const CitizenProfile(name: 'Иван', city: 'Шымкент'),
    );
    await s.saveCurrentUser('a');
    final s2 = await StorageService.create();
    expect(s2.loadProfile('a')!.city, 'Шымкент');
    expect(s2.loadCurrentUser(), 'a');
    await s2.saveCurrentUser(null);
    expect(s2.loadCurrentUser(), isNull);
  });

  test('повреждённые данные -> безопасные значения по умолчанию', () async {
    SharedPreferences.setMockInitialValues({
      'my_reports_a': '{не json',
      'supported_a': '42',
      'profile_a': '[1,2',
      'dark_mode_a': 'не bool',
    });
    final s = await StorageService.create();
    expect(s.loadMyReports('a'), isEmpty);
    expect(s.loadSupported('a'), isEmpty);
    expect(s.loadProfile('a'), isNull);
    expect(s.loadDarkMode('a'), isNull);
  });

  group('AuthService', () {
    test('верный вход: разные записи номера', () {
      expect(AuthService.signIn(' 8 (707) 777-77-77 ', '123')?.id, 'daniel');
      expect(AuthService.signIn('7012345678', '456')?.darkTheme, isTrue);
    });

    test('неверный пароль, чужой или неверный номер -> null', () {
      expect(AuthService.signIn('+77077777777', '456'), isNull);
      expect(AuthService.signIn('+77001234567', '123'), isNull);
      expect(AuthService.signIn('don4ik@mail.kz', '123'), isNull);
    });

    test('findById', () {
      expect(AuthService.findById('almazbek')?.name, 'Алмасбек Балтабай');
      expect(AuthService.findById('zzz'), isNull);
      expect(AuthService.findById(null), isNull);
    });
  });
}
