import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/changelog_entry.dart';

// Версия установленного приложения (из package_info_plus; в тестах — подставная).
class AppInfo {
  final String version;

  const AppInfo(this.version);
}

// Журнал изменений из assets/changelog.json (новые версии сверху).
class ChangelogService {
  static const String assetPath = 'assets/changelog.json';

  final Future<String> Function() _loader;

  // loader подменяется в тестах.
  ChangelogService({Future<String> Function()? loader})
    : _loader = loader ?? (() => rootBundle.loadString(assetPath));

  Future<List<ChangelogEntry>> load() async {
    try {
      final data = jsonDecode(await _loader()) as List;
      return data
          .map((e) => ChangelogEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Журнал — не критичная часть: при ошибке покажем пустой список.
      return [];
    }
  }
}
