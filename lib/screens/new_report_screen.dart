import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';
import '../providers/my_reports_provider.dart';
import '../providers/profile_provider.dart';
import '../services/camera_service.dart';
import '../services/capture_validator.dart';
import '../services/location_service.dart';
import '../widgets/formatters.dart';
import '../widgets/layout.dart';
import 'edit_profile_screen.dart';

// Новое обращение: фото (только камера) -> местоположение и проверки ->
// категория -> описание -> «Отправить». Закрывается с результатом true,
// если обращение отправлено (главный экран тогда открывает вкладку «Мои»).
class NewReportScreen extends StatefulWidget {
  const NewReportScreen({super.key});

  @override
  State<NewReportScreen> createState() => _NewReportScreenState();
}

class _NewReportScreenState extends State<NewReportScreen> {
  static const int minDescription = 10;
  static const int maxDescription = 500;

  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();

  CapturedPhoto? _photo;
  bool _cameraDenied = false; // нет доступа к камере
  bool _submitted = false; // снимок ушёл в обращение — файл не трогаем
  LocationResult? _location;
  CaptureCheck? _check;
  ReportCategory? _category;
  bool _locating = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    // Кнопка «Отправить» следит за текстом описания.
    _description.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    // Вышли без отправки: снимок больше никому не нужен.
    final photo = _photo;
    if (!_submitted && photo != null) deletePhotoFile(photo.path);
    _description.dispose();
    super.dispose();
  }

  bool get _descriptionOk {
    final len = _description.text.trim().length;
    return len >= minDescription && len <= maxDescription;
  }

  // Можно отправлять: есть фото, местоположение прошло проверки,
  // выбрана категория, описание нужной длины.
  bool get _canSubmit =>
      _photo != null &&
      _location != null &&
      (_check?.isOk ?? false) &&
      _category != null &&
      _descriptionOk &&
      !_sending;

  // Снимок камерой, и сразу после него — геолокация.
  Future<void> _takePhoto() async {
    // read: обработчик нажатия.
    final camera = context.read<CameraService>();
    final location = context.read<LocationService>();
    final lang = Localizations.localeOf(context).languageCode;

    final shot = await camera.takePhoto();
    if (!mounted) return;
    switch (shot.state) {
      case PhotoState.cancelled:
        return; // пользователь отменил съёмку
      case PhotoState.permissionDenied:
        setState(() => _cameraDenied = true);
        return;
      case PhotoState.error:
        _showSnack(context.l10n.cameraError);
        return;
      case PhotoState.ok:
        break;
    }
    final photo = shot.photo!;
    // Переснять: прежний файл не нужен.
    final previous = _photo;
    if (previous != null && previous.path != photo.path) {
      deletePhotoFile(previous.path);
    }

    setState(() {
      _cameraDenied = false;
      _photo = photo;
      _location = null;
      _check = null;
      _locating = true;
    });

    final result = await location.getCurrent(languageCode: lang);
    if (!mounted) return;
    setState(() {
      _location = result;
      _check = CaptureValidator.validate(
        location: result,
        photoTakenAt: photo.takenAt,
        now: DateTime.now(),
      );
      _locating = false;
    });
  }

  // Только определить местоположение заново (например, после настроек).
  Future<void> _relocate() async {
    final photo = _photo;
    if (photo == null) return;
    final location = context.read<LocationService>();
    final lang = Localizations.localeOf(context).languageCode;
    setState(() {
      _locating = true;
      _location = null;
      _check = null;
    });
    final result = await location.getCurrent(languageCode: lang);
    if (!mounted) return;
    setState(() {
      _location = result;
      _check = CaptureValidator.validate(
        location: result,
        photoTakenAt: photo.takenAt,
        now: DateTime.now(),
      );
      _locating = false;
    });
  }

  void _showSnack(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Отправить можно только с заполненным именем.
    if (!context.read<ProfileProvider>().canReport) {
      _showSnack(
        context.l10n.needNameInProfile,
        action: SnackBarAction(
          label: context.l10n.profileAction,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EditProfileScreen()),
          ),
        ),
      );
      return;
    }

    final photo = _photo!;
    final location = _location!;
    // Проверяем заново: за время заполнения формы снимок мог устареть.
    final check = CaptureValidator.validate(
      location: location,
      photoTakenAt: photo.takenAt,
      now: DateTime.now(),
    );
    if (!check.isOk) {
      setState(() => _check = check);
      _showSnack(check.problem!.text(context.l10n));
      return;
    }

    final profile = context.read<ProfileProvider>().profile;
    final mine = context.read<MyReportsProvider>();
    final navigator = Navigator.of(context);

    setState(() => _sending = true);
    final report = Report(
      id: 'my${DateTime.now().millisecondsSinceEpoch}',
      category: _category!,
      description: _description.text.trim(),
      address: location.address ?? formatCoords(location.lat, location.lng),
      lat: location.lat,
      lng: location.lng,
      accuracy: location.accuracy,
      createdAt: photo.takenAt,
      authorName: profile.name,
      photoPath: photo.path,
      isMine: true,
    );
    await mine.add(report);
    _submitted = true;
    if (!mounted) return;

    final l = context.l10n;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(l.acceptedDialogTitle),
        content: Text(
          l.acceptedDialogBody(
            report.number,
            formatDate(report.deadline, l.localeName),
          ),
        ),
        actions: [
          TextButton(
            key: const Key('dialog_ok'),
            onPressed: () => Navigator.pop(context),
            child: Text(l.done),
          ),
        ],
      ),
    );
    // true: главный экран переключится на вкладку «Мои».
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final pad = sidePadding(context, maxWidth: 560);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.newReportTitle)),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(pad, 8, pad, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StepTitle(number: 1, title: context.l10n.stepPhoto),
              _photoBlock(),
              const SizedBox(height: 20),
              _StepTitle(number: 2, title: context.l10n.stepLocation),
              _locationBlock(),
              const SizedBox(height: 20),
              _StepTitle(number: 3, title: context.l10n.stepCategory),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final c in ReportCategory.values)
                    ChoiceChip(
                      key: Key('category_${c.name}'),
                      // Без галочки: она налезала на иконку (особенно в тёмной теме);
                      // выбор виден по цвету, рамке и иконке.
                      showCheckmark: false,
                      side: _category == c
                          ? BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.5,
                            )
                          : null,
                      avatar: Icon(
                        c.icon,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      label: Text(c.label(context.l10n)),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _StepTitle(number: 4, title: context.l10n.stepDescription),
              TextFormField(
                key: const Key('description_field'),
                controller: _description,
                minLines: 3,
                maxLines: 6,
                maxLength: maxDescription,
                textCapitalization: TextCapitalization.sentences,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: InputDecoration(
                  hintText: context.l10n.descriptionHint,
                ),
                validator: (v) {
                  final l = context.l10n;
                  final len = (v ?? '').trim().length;
                  if (len == 0) return l.descriptionEmpty;
                  if (len < minDescription) {
                    return l.descriptionMin(minDescription);
                  }
                  if (len > maxDescription) {
                    return l.descriptionMax(maxDescription);
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('submit_button'),
                onPressed: _canSubmit ? _submit : null,
                icon: const Icon(Icons.send),
                label: Text(context.l10n.submit),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Нет доступа к камере: пояснение и переход в настройки.
  Widget _cameraDeniedBlock() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('camera_denied_block'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.no_photography_outlined,
                color: scheme.onErrorContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.cameraDenied,
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('camera_open_settings_button'),
            onPressed: () => context.read<CameraService>().openSettings(),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            child: Text(context.l10n.openSettings),
          ),
        ],
      ),
    );
  }

  // Шаг 1: кнопка камеры или превью снимка с «Переснять».
  Widget _photoBlock() {
    final photo = _photo;
    if (photo == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              if (_cameraDenied) _cameraDeniedBlock(),
              const Icon(Icons.photo_camera_outlined, size: 48),
              const SizedBox(height: 8),
              Text(context.l10n.photoOnlyCamera, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('take_photo_button'),
                onPressed: _takePhoto,
                icon: const Icon(Icons.photo_camera),
                label: Text(context.l10n.takePhoto),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 200,
            child: Image.file(
              File(photo.path),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: Colors.black12,
                child: const Icon(Icons.image_outlined, size: 48),
              ),
            ),
          ),
        ),
        if (_cameraDenied) _cameraDeniedBlock(),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('retake_button'),
          onPressed: _takePhoto,
          icon: const Icon(Icons.refresh),
          label: Text(context.l10n.retakePhoto),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(44),
          ),
        ),
      ],
    );
  }

  // Шаг 2: адрес, координаты, точность и результат проверки.
  Widget _locationBlock() {
    if (_photo == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(context.l10n.locationFirstPhoto),
        ),
      );
    }
    if (_locating || _location == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(context.l10n.locating)),
            ],
          ),
        ),
      );
    }

    final loc = _location!;
    final check = _check!;
    final hasPosition = loc.status == LocationStatus.ok;
    final needsSettings =
        check.problem == CaptureProblem.serviceDisabled ||
        check.problem == CaptureProblem.permissionDenied;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasPosition) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.place, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      loc.address ?? context.l10n.addressNotFound,
                      key: const Key('location_address'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.coordsAccuracy(
                  formatCoords(loc.lat, loc.lng),
                  loc.accuracy.round(),
                ),
                key: const Key('location_coords'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  check.isOk ? Icons.verified : Icons.error_outline,
                  size: 20,
                  color: check.isOk
                      ? DisplayStatus.fixed.badgeForeground(
                          Theme.of(context).brightness,
                        )
                      : Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    check.isOk
                        ? context.l10n.checkPassed
                        : check.problem!.text(context.l10n),
                    key: const Key('location_check'),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: check.isOk
                          ? DisplayStatus.fixed.badgeForeground(
                              Theme.of(context).brightness,
                            )
                          : Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
            if (!check.isOk) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  if (needsSettings)
                    FilledButton(
                      key: const Key('open_settings_button'),
                      onPressed: () => context
                          .read<LocationService>()
                          .openSettings(loc.status),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                      child: Text(context.l10n.openSettings),
                    ),
                  if (check.problem != CaptureProblem.photoStale)
                    OutlinedButton(
                      key: const Key('relocate_button'),
                      onPressed: _relocate,
                      child: Text(context.l10n.relocate),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  final int number;
  final String title;

  const _StepTitle({required this.number, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            child: Text('$number', style: const TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
