import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../widgets/changelog_view.dart';

// «Что нового в приложении» отдельным экраном (открывается из профиля).
class ChangelogScreen extends StatelessWidget {
  const ChangelogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.newsTabChangelog)),
      body: const ChangelogView(),
    );
  }
}
