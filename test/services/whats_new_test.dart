import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soobshi/models/changelog_entry.dart';
import 'package:soobshi/services/changelog_service.dart';
import 'package:soobshi/services/storage_service.dart';
import 'package:soobshi/services/version_utils.dart';
import 'package:soobshi/services/whats_new.dart';

ChangelogService fake() => ChangelogService(
  loader: () async => jsonEncode([
    {
      'version': '0.4.0',
      'date': '2026-12-18',
      'changes': {
        'ru': ['а'],
        'kk': ['ә'],
        'en': ['a'],
      },
    },
  ]),
);

Future<StorageService> storage([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return StorageService.create();
}

void main() {
  test('первая установка: лист не показываем, версию сохраняем', () async {
    final s = await storage();
    final entry = await WhatsNew.pending(
      storage: s,
      currentVersion: '0.4.0',
      changelog: fake(),
    );
    expect(entry, isNull);
    expect(s.loadLastSeenVersion(), '0.4.0');
  });

  test('обновление: показываем один раз', () async {
    final s = await storage({StorageService.lastSeenVersionKey: '0.3.0'});
    final first = await WhatsNew.pending(
      storage: s,
      currentVersion: '0.4.0',
      changelog: fake(),
    );
    expect(first?.version, '0.4.0');
    expect(s.loadLastSeenVersion(), '0.4.0');

    final second = await WhatsNew.pending(
      storage: s,
      currentVersion: '0.4.0',
      changelog: fake(),
    );
    expect(second, isNull);
  });

  test('версия 0.10.0 новее 0.9.0', () async {
    final s = await storage({StorageService.lastSeenVersionKey: '0.9.0'});
    final changelog = ChangelogService(
      loader: () async => jsonEncode([
        {
          'version': '0.10.0',
          'date': '2027-01-01',
          'changes': {'ru': ['x']},
        },
      ]),
    );
    final entry = await WhatsNew.pending(
      storage: s,
      currentVersion: '0.10.0',
      changelog: changelog,
    );
    expect(entry?.version, '0.10.0');
  });

  test('откат на старую версию ничего не показывает и не портит ключ', () async {
    final s = await storage({StorageService.lastSeenVersionKey: '0.5.0'});
    final entry = await WhatsNew.pending(
      storage: s,
      currentVersion: '0.4.0',
      changelog: fake(),
    );
    expect(entry, isNull);
    expect(s.loadLastSeenVersion(), '0.5.0');
  });

  test('нет записи для версии: ничего не показываем, версию сохраняем', () async {
    final s = await storage({StorageService.lastSeenVersionKey: '0.3.0'});
    final entry = await WhatsNew.pending(
      storage: s,
      currentVersion: '0.4.1',
      changelog: fake(),
    );
    expect(entry, isNull);
    expect(s.loadLastSeenVersion(), '0.4.1');
  });

  group('assets/changelog.json', () {
    final entries = (jsonDecode(File('assets/changelog.json').readAsStringSync())
            as List)
        .map((e) => ChangelogEntry.fromJson(e as Map<String, dynamic>))
        .toList();

    test('содержит текущую версию из pubspec и она первая', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final version = RegExp(
        r'^version:\s*([\d.]+)',
        multiLine: true,
      ).firstMatch(pubspec)!.group(1)!;
      expect(entries.first.version, version);
    });

    test('в каждой записи есть дата и пункты на трёх языках', () {
      for (final e in entries) {
        expect(e.date, isNotNull, reason: e.version);
        for (final lang in ['ru', 'kk', 'en']) {
          expect(e.changes[lang], isNotEmpty, reason: '${e.version} $lang');
        }
      }
    });

    test('версии уникальны и идут от новых к старым', () {
      final versions = entries.map((e) => e.version).toList();
      expect(versions.toSet().length, versions.length);
      for (var i = 1; i < entries.length; i++) {
        expect(
          compareVersions(entries[i - 1].version, entries[i].version),
          greaterThan(0),
        );
      }
    });
  });
}
