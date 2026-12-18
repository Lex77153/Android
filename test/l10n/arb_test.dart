import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Три ARB-файла должны быть согласованы: те же ключи и те же {параметры}.
Map<String, dynamic> _load(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

// Имена параметров вида {name} в тексте (без плюралов и внутренних форм).
Set<String> _params(String text) {
  final names = <String>{};
  for (final m in RegExp(r'\{(\w+)[,}]').allMatches(text)) {
    names.add(m.group(1)!);
  }
  for (final m in RegExp(r'\{(\w+)\}').allMatches(text)) {
    names.add(m.group(1)!);
  }
  return names;
}

void main() {
  final ru = _load('ru');
  final kk = _load('kk');
  final en = _load('en');

  test('в ru, kk и en одинаковый набор ключей', () {
    expect(_keys(kk), _keys(ru), reason: 'kk и ru различаются');
    expect(_keys(en), _keys(ru), reason: 'en и ru различаются');
    expect(_keys(ru).length, greaterThan(100));
  });

  test('у каждого перевода те же параметры, что у шаблона', () {
    for (final key in _keys(ru)) {
      final expected = _params(ru[key] as String);
      expect(_params(kk[key] as String), expected, reason: 'kk: $key');
      expect(_params(en[key] as String), expected, reason: 'en: $key');
    }
  });

  test('переводы не пустые, а kk и en не копия русского текста', () {
    for (final key in _keys(ru)) {
      expect((kk[key] as String).trim(), isNotEmpty, reason: 'kk: $key');
      expect((en[key] as String).trim(), isNotEmpty, reason: 'en: $key');
    }
    // Хотя бы подписи интерфейса действительно переведены.
    for (final key in ['navFeed', 'statusAccepted', 'loginButton']) {
      expect(en[key], isNot(ru[key]), reason: key);
    }
    expect(kk['statusAccepted'], isNot(ru['statusAccepted']));
  });

  test('языки файлов заданы в @@locale', () {
    expect(ru['@@locale'], 'ru');
    expect(kk['@@locale'], 'kk');
    expect(en['@@locale'], 'en');
  });
}
