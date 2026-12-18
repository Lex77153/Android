import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/report.dart';
import '../services/status_simulator.dart';
import '../services/storage_service.dart';

// Свои обращения гражданина: хранятся на телефоне, статус меняется по времени
// (имитация обработки в госучреждении).
class MyReportsProvider extends ChangeNotifier {
  final StorageService _storage;
  final String _userId;
  final DateTime Function() _clock;
  final Duration? _day;
  List<Report> _reports;
  Timer? _timer;

  // clock и day подменяются в тестах: время и длина «дня».
  MyReportsProvider(
    this._storage,
    this._userId, {
    DateTime Function()? clock,
    this._day,
    Duration tick = const Duration(seconds: 30),
  }) : _clock = clock ?? DateTime.now,
       _reports = _storage.loadMyReports(_userId) {
    // Пересчитываем статусы при загрузке и затем раз в 30 секунд.
    _recompute(save: true);
    _timer = Timer.periodic(tick, (_) => _recompute(save: true, notify: true));
  }

  // Новые сверху.
  List<Report> get reports => List.unmodifiable(_reports);

  List<Report> get active => _reports.where((r) => r.isActive).toList();

  List<Report> get fixed => _reports.where((r) => !r.isActive).toList();

  // Число не исправленных обращений — для значка (Badge) на вкладке «Мои».
  int get activeCount => _reports.where((r) => r.isActive).length;

  int get fixedCount => _reports.length - activeCount;

  Future<void> add(Report report) async {
    _reports = [report, ..._reports];
    _recompute(save: false);
    notifyListeners();
    await _storage.saveMyReports(_userId, _reports);
  }

  void _recompute({required bool save, bool notify = false}) {
    final now = _clock();
    var changed = false;
    _reports = [
      for (final r in _reports)
        () {
          final updated = simulateReport(r, now, day: _day);
          if (!identical(updated, r)) changed = true;
          return updated;
        }(),
    ];
    if (changed) {
      if (save) _storage.saveMyReports(_userId, _reports);
      if (notify) notifyListeners();
    }
  }

  // Пересчитать статусы прямо сейчас (для тестов и возврата в приложение).
  void refreshStatuses() => _recompute(save: true, notify: true);

  @override
  void dispose() {
    // Таймер обязательно останавливаем, иначе он продолжит работать.
    _timer?.cancel();
    super.dispose();
  }
}
