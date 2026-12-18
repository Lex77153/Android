import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/changelog_entry.dart';
import 'changelog_view.dart';

// Нижний лист «Что нового в версии X» после обновления приложения.
Future<void> showWhatsNewSheet(BuildContext context, ChangelogEntry entry) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l = sheetContext.l10n;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.whatsNewTitle(entry.version),
                  key: const Key('whats_new_title'),
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ChangeList(items: entry.changesFor(l.localeName)),
                const SizedBox(height: 12),
                FilledButton(
                  key: const Key('whats_new_ok'),
                  onPressed: () => Navigator.pop(sheetContext),
                  child: Text(l.whatsNewGotIt),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
