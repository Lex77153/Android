import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'formatters.dart';

// Плашка над списком: сети нет, показаны сохранённые данные от [since].
// «Повторить» снова пробует загрузить свежие.
class OfflineBanner extends StatelessWidget {
  final DateTime since;
  final VoidCallback onRetry;

  const OfflineBanner({super.key, required this.since, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = l.offlineBanner(
      formatShortDateTime(since.toLocal(), l.localeName),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const Key('offline_banner'),
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.cloud_off, size: 20, color: scheme.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: scheme.onErrorContainer, fontSize: 13),
              ),
            ),
            TextButton(
              key: const Key('offline_retry'),
              onPressed: onRetry,
              child: Text(l.retry),
            ),
          ],
        ),
      ),
    );
  }
}
