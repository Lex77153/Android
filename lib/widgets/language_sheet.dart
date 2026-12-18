import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../providers/locale_provider.dart';

// Нижний лист выбора языка: «Қазақша», «Русский», «English».
// Названия всегда на своём языке, текущий отмечен галочкой.
// Выбор применяется сразу, без перезапуска.
Future<void> showLanguageSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      // watch: галочка переезжает сразу после выбора.
      final current = sheetContext.watch<LocaleProvider>().locale;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  sheetContext.l10n.languageTitle,
                  style: Theme.of(sheetContext).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            for (final locale in LocaleProvider.supported)
              ListTile(
                key: Key('language_${locale.languageCode}'),
                title: Text(LocaleProvider.nativeName(locale)),
                trailing: locale.languageCode == current.languageCode
                    ? Icon(
                        Icons.check,
                        color: Theme.of(sheetContext).colorScheme.primary,
                      )
                    : null,
                selected: locale.languageCode == current.languageCode,
                onTap: () {
                  sheetContext.read<LocaleProvider>().setLocale(locale);
                  Navigator.pop(sheetContext);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}
