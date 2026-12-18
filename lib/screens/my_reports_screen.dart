import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';
import '../providers/my_reports_provider.dart';
import '../widgets/empty_view.dart';
import '../widgets/layout.dart';
import '../widgets/report_card.dart';

// Свои обращения: вкладки «Активные» и «Исправленные».
class MyReportsScreen extends StatelessWidget {
  // Открыть экран нового обращения (его даёт главный экран).
  final VoidCallback onNewReport;

  const MyReportsScreen({super.key, required this.onNewReport});

  @override
  Widget build(BuildContext context) {
    final mine = context.watch<MyReportsProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.myReportsTitle),
          bottom: TabBar(
            tabs: [
              _tab(context, context.l10n.tabActive(mine.activeCount)),
              _tab(context, context.l10n.tabFixed(mine.fixedCount)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _List(
              reports: mine.active,
              emptyText: context.l10n.emptyActive,
              onNewReport: onNewReport,
            ),
            _List(
              reports: mine.fixed,
              emptyText: context.l10n.emptyFixed,
              onNewReport: onNewReport,
            ),
          ],
        ),
      ),
    );
  }
}

// Вкладка: при крупном шрифте подпись переносится на вторую строку,
// а высота вкладки растёт, чтобы текст не обрезался.
Tab _tab(BuildContext context, String text) {
  final height = math.max(
    46.0,
    MediaQuery.textScalerOf(context).scale(14) * 2.6 + 12,
  );
  return Tab(
    height: height,
    child: Text(
      text,
      maxLines: 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

class _List extends StatelessWidget {
  final List<Report> reports;
  final String emptyText;
  final VoidCallback onNewReport;

  const _List({
    required this.reports,
    required this.emptyText,
    required this.onNewReport,
  });

  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) {
      return EmptyView(
        icon: Icons.assignment_outlined,
        message: emptyText,
        actionLabel: context.l10n.reportProblem,
        onAction: onNewReport,
      );
    }
    final pad = sidePadding(context);
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(pad, 16, pad, 96),
      itemCount: reports.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      // hero: false — то же обращение есть в ленте, теги Hero не должны совпасть.
      itemBuilder: (_, i) => ReportCard(report: reports[i], hero: false),
    );
  }
}
