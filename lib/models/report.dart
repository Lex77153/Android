import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Категория проблемы: подпись и иконка для интерфейса.
enum ReportCategory {
  road('Дорога', Icons.add_road, Color(0xFF5C6BC0)),
  sidewalk('Тротуар', Icons.directions_walk, Color(0xFF26A69A)),
  hatch('Люк', Icons.circle_outlined, Color(0xFF8D6E63)),
  lighting('Освещение', Icons.lightbulb_outline, Color(0xFFF2B705)),
  crossing('Переход / светофор', Icons.traffic, Color(0xFFEF5350)),
  other('Другое', Icons.more_horiz, Color(0xFF78909C));

  final String label;
  final IconData icon;
  // Цвет для градиента карточки, когда у обращения нет фото.
  final Color color;

  const ReportCategory(this.label, this.icon, this.color);

  // Категория по имени из JSON; неизвестное значение -> «Другое».
  static ReportCategory fromName(String? name) => ReportCategory.values
      .firstWhere((c) => c.name == name, orElse: () => ReportCategory.other);
}

// Статус обращения: Принято -> В работе -> Исправлено.
enum ReportStatus {
  accepted('Принято', AppColors.accepted),
  inProgress('В работе', AppColors.inProgress),
  fixed('Исправлено', AppColors.fixed);

  final String label;
  final Color color;

  const ReportStatus(this.label, this.color);

  static ReportStatus fromName(String? name) => ReportStatus.values.firstWhere(
    (s) => s.name == name,
    orElse: () => ReportStatus.accepted,
  );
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

  DateTime get deadline => createdAt.add(kReportDeadline);

  bool get isActive => status != ReportStatus.fixed;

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

  // За сколько дней исправлено (для исправленных), минимум 1.
  int get daysToFix {
    final end = fixedAt ?? DateTime.now();
    final days = end.difference(createdAt).inDays;
    return days < 1 ? 1 : days;
  }
}
