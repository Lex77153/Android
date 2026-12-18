import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';
import '../theme/app_theme.dart';

// Плитка категории («сервис» в госприложении): синяя иконка в светло-синем
// квадрате, подпись снизу. У категорий нет своих цветов, чтобы они не
// путались с цветами статусов. Выбранная плитка заливается синим.
class CategoryTile extends StatelessWidget {
  final ReportCategory category;
  final bool selected;
  final VoidCallback onTap;

  const CategoryTile({
    super.key,
    required this.category,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${category.label(l)}, ${selected ? l.semSelected : l.semNotSelected}',
      excludeSemantics: true,
      child: SizedBox(
        width: 84,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: selected
                      ? scheme.primary
                      : AppColors.tileColor(scheme.brightness),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  category.icon,
                  color: selected ? scheme.onPrimary : scheme.primary,
                ),
              ),
              const SizedBox(height: 6),
              _label(category.label(context.l10n)),
            ],
          ),
        ),
      ),
    );
  }

  // Подпись под плиткой. Длинное одно слово («Жарықтандыру») не должно
  // переноситься посреди слова: такое слово уменьшаем, чтобы влезло в строку.
  // Подписи из нескольких слов переносятся по словам, максимум в 2 строки.
  Widget _label(String text) {
    final style = TextStyle(
      fontSize: 11,
      height: 1.1,
      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
    );
    if (!text.trim().contains(' ')) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, maxLines: 1, style: style),
      );
    }
    return Text(
      text,
      maxLines: 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}
