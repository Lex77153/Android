import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/changelog_entry.dart';
import '../services/changelog_service.dart';
import '../services/version_utils.dart';
import '../theme/app_theme.dart';
import 'formatters.dart';
import 'layout.dart';

// Список версий: номер, дата, пункты; текущая версия помечена «Текущая».
class ChangelogView extends StatefulWidget {
  const ChangelogView({super.key});

  @override
  State<ChangelogView> createState() => _ChangelogViewState();
}

class _ChangelogViewState extends State<ChangelogView> {
  late final Future<List<ChangelogEntry>> _entries = context
      .read<ChangelogService>()
      .load();

  @override
  Widget build(BuildContext context) {
    final current = context.read<AppInfo>().version;
    final l = context.l10n;
    final pad = sidePadding(context);
    return FutureBuilder<List<ChangelogEntry>>(
      future: _entries,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final entries = snapshot.data!;
        if (entries.isEmpty) {
          return Center(child: Text(l.changelogEmpty));
        }
        return ListView.separated(
          key: const Key('changelog_list'),
          padding: EdgeInsets.fromLTRB(pad, 16, pad, 96),
          itemCount: entries.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _EntryCard(
            entry: entries[i],
            isCurrent: compareVersions(entries[i].version, current) == 0,
          ),
        );
      },
    );
  }
}

class _EntryCard extends StatelessWidget {
  final ChangelogEntry entry;
  final bool isCurrent;

  const _EntryCard({required this.entry, required this.isCurrent});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l.changelogVersion(entry.version),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.tileColor(theme.brightness),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      l.changelogCurrent,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                if (entry.date != null)
                  Text(
                    formatDate(entry.date!, l.localeName),
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ChangeList(items: entry.changesFor(l.localeName)),
          ],
        ),
      ),
    );
  }
}

// Пункты изменений списком с точками.
class ChangeList extends StatelessWidget {
  final List<String> items;

  const ChangeList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final text in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1, right: 8),
                  child: Text('•', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
                Expanded(child: Text(text)),
              ],
            ),
          ),
      ],
    );
  }
}
