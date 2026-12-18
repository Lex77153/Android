import 'package:flutter/widgets.dart';

// На широком экране (планшет, окно) содержимое не растягиваем,
// а держим по центру: считаем боковой отступ.
double sidePadding(BuildContext context, {double maxWidth = 720}) {
  final width = MediaQuery.sizeOf(context).width;
  final extra = (width - maxWidth) / 2;
  return extra > 16 ? extra : 16;
}
