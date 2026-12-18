import 'package:flutter/widgets.dart';

import '../models/report.dart';
import '../services/api_service.dart';
import '../services/capture_validator.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

// Короткий доступ к переводам: context.l10n.loginTitle.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

// Подписи enum-ов: модели и сервисы не знают про язык, текст подбирает интерфейс.
extension ReportCategoryL10n on ReportCategory {
  String label(AppLocalizations l) => switch (this) {
    ReportCategory.road => l.categoryRoad,
    ReportCategory.sidewalk => l.categorySidewalk,
    ReportCategory.hatch => l.categoryHatch,
    ReportCategory.lighting => l.categoryLighting,
    ReportCategory.crossing => l.categoryCrossing,
    ReportCategory.other => l.categoryOther,
  };
}

extension DisplayStatusL10n on DisplayStatus {
  String label(AppLocalizations l) => switch (this) {
    DisplayStatus.accepted => l.statusAccepted,
    DisplayStatus.inProgress => l.statusInProgress,
    DisplayStatus.fixed => l.statusFixed,
    DisplayStatus.overdue => l.statusOverdue,
  };
}

extension ReportStatusL10n on ReportStatus {
  String label(AppLocalizations l) => display.label(l);
}

// Текст ошибки загрузки ленты по коду из ApiService.
extension ApiExceptionL10n on ApiException {
  String text(AppLocalizations l) => switch (error) {
    ApiError.server => l.errorServer(statusCode ?? 0),
    ApiError.noInternet => l.errorNoInternet,
    ApiError.timeout => l.errorTimeout,
    ApiError.badFormat => l.errorBadFormat,
  };
}

// Текст проблемы со съёмкой по коду из CaptureValidator.
extension CaptureProblemL10n on CaptureProblem {
  String text(AppLocalizations l) => switch (this) {
    CaptureProblem.serviceDisabled => l.captureServiceDisabled,
    CaptureProblem.permissionDenied => l.capturePermissionDenied,
    CaptureProblem.unavailable => l.captureUnavailable,
    CaptureProblem.mocked => l.captureMocked,
    CaptureProblem.inaccurate => l.captureInaccurate,
    CaptureProblem.photoStale => l.capturePhotoStale,
  };
}
