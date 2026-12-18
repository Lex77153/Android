import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Категория проблемы: подпись и иконка для интерфейса.
enum ReportCategory {
  road('Дорога', Icons.add_road),
  sidewalk('Тротуар', Icons.directions_walk),
  hatch('Люк', Icons.circle_outlined),
  lighting('Освещение', Icons.lightbulb_outline),
  crossing('Переход / светофор', Icons.traffic),
  other('Другое', Icons.more_horiz);

  final String label;
  final IconData icon;

  const ReportCategory(this.label, this.icon);

  // Категория по имени из JSON; неизвестное значение -> «Другое».
  static ReportCategory fromName(String? name) => ReportCategory.values
      .firstWhere((c) => c.name == name, orElse: () => ReportCategory.other);
}

// Статус обращения: Принято -> В работе -> Исправлено.
enum ReportStatus {
  accepted('Принято'),
  inProgress('В работе'),
  fixed('Исправлено');

  final String label;

  const ReportStatus(this.label);

  static ReportStatus fromName(String? name) => ReportStatus.values.firstWhere(
    (s) => s.name == name,
    orElse: () => ReportStatus.accepted,
  );

  // Как статус выглядит на экране (без учёта просрочки).
  DisplayStatus get display => switch (this) {
    ReportStatus.accepted => DisplayStatus.accepted,
    ReportStatus.inProgress => DisplayStatus.inProgress,
    ReportStatus.fixed => DisplayStatus.fixed,
  };
}

// Статус «для показа»: к трём статусам добавляется «Просрочено»
// (это не отдельный статус на сервере, а вычисляется по сроку).
// Здесь собраны ВСЕ цвета и иконки статусов, виджеты своих цветов не заводят.
// Статус всегда показывается бейджем на белой части карточки: светлый фон,
// тёмный текст и иконка, поэтому он понятен и без цвета.
enum DisplayStatus {
  accepted('Принято', Icons.mark_email_read_outlined),
  inProgress('В работе', Icons.engineering_outlined),
  fixed('Исправлено', Icons.check_circle_outline),
  overdue('Просрочено', Icons.error_outline);

  final String label;
  final IconData icon;

  const DisplayStatus(this.label, this.icon);

  // Насыщенный цвет: шкала статуса, полоса срока.
  Color accent(Brightness b) {
    final dark = b == Brightness.dark;
    return switch (this) {
      DisplayStatus.accepted =>
        dark ? const Color(0xFF6B9BF5) : AppColors.acceptedAccent,
      DisplayStatus.inProgress =>
        dark ? const Color(0xFFF2A93B) : AppColors.inProgressAccent,
      DisplayStatus.fixed =>
        dark ? const Color(0xFF3FC07C) : AppColors.fixedAccent,
      DisplayStatus.overdue =>
        dark ? const Color(0xFFEF6B63) : AppColors.overdueAccent,
    };
  }

  // Тёмный вариант: маркер на карте (карта всегда светлая).
  Color get markerColor => switch (this) {
    DisplayStatus.accepted => AppColors.acceptedDeep,
    DisplayStatus.inProgress => AppColors.inProgressDeep,
    DisplayStatus.fixed => AppColors.fixedDeep,
    DisplayStatus.overdue => AppColors.overdueDeep,
  };

  // Фон бейджа: светлый; в тёмной теме — цвет статуса с прозрачностью.
  Color badgeBackground(Brightness b) {
    if (b == Brightness.dark) return accent(b).withValues(alpha: 0.18);
    return switch (this) {
      DisplayStatus.accepted => AppColors.acceptedSoft,
      DisplayStatus.inProgress => AppColors.inProgressSoft,
      DisplayStatus.fixed => AppColors.fixedSoft,
      DisplayStatus.overdue => AppColors.overdueSoft,
    };
  }

  // Текст и иконка бейджа: тёмный оттенок (в тёмной теме — светлый).
  Color badgeForeground(Brightness b) {
    if (b == Brightness.dark) {
      return switch (this) {
        DisplayStatus.accepted => AppColors.acceptedLight,
        DisplayStatus.inProgress => AppColors.inProgressLight,
        DisplayStatus.fixed => AppColors.fixedLight,
        DisplayStatus.overdue => AppColors.overdueLight,
      };
    }
    return markerColor;
  }
}

// Срок исправления по закону — 7 дней.
const Duration kReportDeadline = Duration(days: 7);

class Report {
  final String id;
  final ReportCategory category;
  final String description;
  final String address;
  final double lat;
  final double lng;
  final double accuracy; // точность GPS в метрах
  final DateTime createdAt;
  final ReportStatus status;
  final DateTime? fixedAt;
  final String authorName;
  final int supporters; // сколько граждан поддержали
  final String? photoPath; // локальный файл своего снимка
  final bool isMine;

  const Report({
    required this.id,
    required this.category,
    required this.description,
    required this.address,
    required this.lat,
    required this.lng,
    this.accuracy = 0,
    required this.createdAt,
    this.status = ReportStatus.accepted,
    this.fixedAt,
    this.authorName = '',
    this.supporters = 0,
    this.photoPath,
    this.isMine = false,
  });

  // Сервер отдаёт не дату, а возраст в часах ("created_hours_ago"), чтобы
  // демо-данные не «протухали». Свои обращения хранят обычную ISO-дату
  // ("created_at"). Понимаем оба варианта. now можно подменить в тестах.
  factory Report.fromJson(Map<String, dynamic> json, {DateTime? now}) {
    final current = now ?? DateTime.now();

    DateTime? readTime(String agoKey, String isoKey) {
      final ago = json[agoKey];
      if (ago is num) {
        return current.subtract(Duration(minutes: (ago * 60).round()));
      }
      final iso = json[isoKey];
      if (iso is String) return DateTime.parse(iso);
      return null;
    }

    return Report(
      id: json['id'].toString(),
      category: ReportCategory.fromName(json['category'] as String?),
      description: json['description'] as String,
      address: json['address'] as String,
      // num, потому что в JSON 43.25 и 43 — разные типы (double и int).
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
      createdAt:
          readTime('created_hours_ago', 'created_at') ??
          (throw const FormatException('Нет даты создания обращения')),
      status: ReportStatus.fromName(json['status'] as String?),
      fixedAt: readTime('fixed_hours_ago', 'fixed_at'),
      authorName: json['author_name'] as String? ?? '',
      supporters: (json['supporters'] as num?)?.toInt() ?? 0,
      photoPath: json['photo_path'] as String?,
      isMine: json['is_mine'] as bool? ?? false,
    );
  }

  // Для хранения на телефоне: дата — ISO-строкой.
  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category.name,
    'description': description,
    'address': address,
    'lat': lat,
    'lng': lng,
    'accuracy': accuracy,
    'created_at': createdAt.toIso8601String(),
    'status': status.name,
    'fixed_at': fixedAt?.toIso8601String(),
    'author_name': authorName,
    'supporters': supporters,
    'photo_path': photoPath,
    'is_mine': isMine,
  };

  Report copyWith({ReportStatus? status, DateTime? fixedAt, int? supporters}) {
    return Report(
      id: id,
      category: category,
      description: description,
      address: address,
      lat: lat,
      lng: lng,
      accuracy: accuracy,
      createdAt: createdAt,
      status: status ?? this.status,
      fixedAt: fixedAt ?? this.fixedAt,
      authorName: authorName,
      supporters: supporters ?? this.supporters,
      photoPath: photoPath,
      isMine: isMine,
    );
  }

  // Человеческий номер вместо сырого id: «r001» -> 1001; у своих
  // («my<миллисекунды>») — стабильное 6-значное число из последних цифр id.
  int get number {
    final digits = id.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      // Нет цифр: стабильный хеш строки (String.hashCode между запусками разный).
      var h = 0;
      for (final c in id.codeUnits) {
        h = (h * 31 + c) % 900000;
      }
      return 100000 + h;
    }
    final tail = digits.length > 6
        ? digits.substring(digits.length - 6)
        : digits;
    final n = int.parse(tail);
    if (isMine) return 100000 + n % 900000;
    return 1000 + n;
  }

  DateTime get deadline => createdAt.add(kReportDeadline);

  bool get isActive => status != ReportStatus.fixed;

  // Как показывать статус: «Просрочено» перекрывает «Принято» и «В работе».
  DisplayStatus get displayStatus => displayStatusAt(DateTime.now());

  DisplayStatus displayStatusAt(DateTime now) =>
      isOverdueAt(now) ? DisplayStatus.overdue : status.display;

  // Сколько полных или неполных дней осталось до срока (не меньше 0).
  int get daysLeft => daysLeftAt(DateTime.now());

  // Не исправлено и срок в 7 дней уже прошёл.
  bool get isOverdue => isOverdueAt(DateTime.now());

  int daysLeftAt(DateTime now) {
    final left = deadline.difference(now);
    if (left.isNegative) return 0;
    return (left.inMinutes / Duration.minutesPerDay).ceil();
  }

  bool isOverdueAt(DateTime now) => isActive && now.isAfter(deadline);

  // На сколько дней просрочено (минимум 1).
  int get daysOverdue => daysOverdueAt(DateTime.now());

  int daysOverdueAt(DateTime now) {
    final days = now.difference(deadline).inDays;
    return days < 1 ? 1 : days;
  }

  // За сколько дней исправлено (для исправленных), минимум 1.
  int get daysToFix {
    final end = fixedAt ?? DateTime.now();
    final days = end.difference(createdAt).inDays;
    return days < 1 ? 1 : days;
  }
}
