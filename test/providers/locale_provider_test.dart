import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soobshi/providers/auth_provider.dart';
import 'package:soobshi/providers/locale_provider.dart';
import 'package:soobshi/services/storage_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('по умолчанию русский', () async {
    final p = LocaleProvider(await StorageService.create(), 'daniel');
    expect(p.locale, const Locale('ru'));
  });

  test('смена языка уведомляет слушателей и пишется на диск', () async {
    final storage = await StorageService.create();
    final p = LocaleProvider(storage, 'daniel');
    var notified = 0;
    p.addListener(() => notified++);

    p.setLocale(const Locale('kk'));
    expect(p.locale, const Locale('kk'));
    expect(notified, 1);
    expect(storage.loadLocale('daniel'), 'kk');

    // Тот же язык ещё раз — ничего не происходит.
    p.setLocale(const Locale('kk'));
    expect(notified, 1);
  });

  test('язык переживает перезапуск', () async {
    final storage = await StorageService.create();
    LocaleProvider(storage, 'daniel').setLocale(const Locale('en'));

    final restarted = LocaleProvider(await StorageService.create(), 'daniel');
    expect(restarted.locale, const Locale('en'));
  });

  test('у разных аккаунтов разные языки', () async {
    final storage = await StorageService.create();
    LocaleProvider(storage, 'daniel').setLocale(const Locale('kk'));
    LocaleProvider(storage, 'almazbek').setLocale(const Locale('en'));

    expect(LocaleProvider(storage, 'daniel').locale, const Locale('kk'));
    expect(LocaleProvider(storage, 'almazbek').locale, const Locale('en'));
    expect(storage.loadLocale('locale'), isNull);
  });

  test('неизвестный код языка в хранилище -> русский', () async {
    SharedPreferences.setMockInitialValues({'locale_daniel': 'fr'});
    final p = LocaleProvider(await StorageService.create(), 'daniel');
    expect(p.locale, const Locale('ru'));
  });

  test('экран входа хранит язык под ключом locale_guest', () async {
    final storage = await StorageService.create();
    LocaleProvider(
      storage,
      LocaleProvider.guestId,
    ).setLocale(const Locale('kk'));
    expect(storage.loadLocale('guest'), 'kk');
    expect(
      LocaleProvider(storage, LocaleProvider.guestId).locale,
      const Locale('kk'),
    );
  });

  test('после выхода экран входа на языке вышедшего аккаунта', () async {
    final storage = await StorageService.create();
    final auth = AuthProvider(storage);
    expect(auth.login('87012345678', '456'), isTrue);
    LocaleProvider(storage, 'almazbek').setLocale(const Locale('en'));

    auth.logout();
    expect(
      LocaleProvider(storage, LocaleProvider.guestId).locale,
      const Locale('en'),
    );
  });

  test(
    'аккаунт без языка наследует язык экрана входа и сохраняет его',
    () async {
      SharedPreferences.setMockInitialValues({'locale_guest': 'kk'});
      final storage = await StorageService.create();
      expect(LocaleProvider(storage, 'daniel').locale, const Locale('kk'));
      expect(storage.loadLocale('daniel'), 'kk');
    },
  );

  test('сохранённый язык аккаунта важнее языка экрана входа', () async {
    SharedPreferences.setMockInitialValues({
      'locale_guest': 'kk',
      'locale_almazbek': 'en',
    });
    final storage = await StorageService.create();
    expect(LocaleProvider(storage, 'almazbek').locale, const Locale('en'));
    expect(storage.loadLocale('almazbek'), 'en');
  });

  test(
    'нет ни своего языка, ни языка входа: русский, ничего не пишется',
    () async {
      final storage = await StorageService.create();
      expect(LocaleProvider(storage, 'daniel').locale, const Locale('ru'));
      expect(storage.loadLocale('daniel'), isNull);
    },
  );

  test('названия языков — на самих языках', () {
    expect(LocaleProvider.nativeName(const Locale('kk')), 'Қазақша');
    expect(LocaleProvider.nativeName(const Locale('ru')), 'Русский');
    expect(LocaleProvider.nativeName(const Locale('en')), 'English');
  });
}
