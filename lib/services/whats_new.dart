import '../models/changelog_entry.dart';
import 'changelog_service.dart';
import 'storage_service.dart';
import 'version_utils.dart';

// Решает, показывать ли «Что нового» после обновления. Один раз на версию:
// ключ last_seen_version общий для всех аккаунтов.
class WhatsNew {
  // Запись для показа или null. Версию сохраняем сразу — показ только один раз.
  static Future<ChangelogEntry?> pending({
    required StorageService storage,
    required String currentVersion,
    required ChangelogService changelog,
  }) async {
    final seen = storage.loadLastSeenVersion();
    if (seen != null && compareVersions(seen, currentVersion) >= 0) return null;
    await storage.saveLastSeenVersion(currentVersion);
    // Первая установка: ключа ещё нет, лист не показываем.
    if (seen == null) return null;
    final entries = await changelog.load();
    for (final e in entries) {
      if (compareVersions(e.version, currentVersion) == 0) return e;
    }
    return null;
  }
}
