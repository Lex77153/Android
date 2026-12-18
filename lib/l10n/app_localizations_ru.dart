// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'eskert.kz';

  @override
  String get navFeed => 'Лента';

  @override
  String get navNews => 'Новости';

  @override
  String get navReport => 'Сообщить';

  @override
  String get navMine => 'Мои';

  @override
  String get navProfile => 'Профиль';

  @override
  String get categoryRoad => 'Дорога';

  @override
  String get categorySidewalk => 'Тротуар';

  @override
  String get categoryHatch => 'Люк';

  @override
  String get categoryLighting => 'Освещение';

  @override
  String get categoryCrossing => 'Переход / светофор';

  @override
  String get categoryOther => 'Другое';

  @override
  String get statusAccepted => 'Принято';

  @override
  String get statusInProgress => 'В работе';

  @override
  String get statusFixed => 'Исправлено';

  @override
  String get statusOverdue => 'Просрочено';

  @override
  String daysLeftLower(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня',
      many: 'дней',
      few: 'дня',
      one: 'день',
    );
    return 'осталось $count $_temp0';
  }

  @override
  String fixedInLower(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня',
      many: 'дней',
      few: 'дня',
      one: 'день',
    );
    return 'исправлено за $count $_temp0';
  }

  @override
  String overdueByLower(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня',
      many: 'дней',
      few: 'дня',
      one: 'день',
    );
    return 'на $count $_temp0';
  }

  @override
  String daysLeftOfTotal(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня',
      many: 'дней',
      few: 'дня',
      one: 'день',
    );
    return 'Осталось $count $_temp0 из $total';
  }

  @override
  String fixedInCapital(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня',
      many: 'дней',
      few: 'дня',
      one: 'день',
    );
    return 'Исправлено за $count $_temp0';
  }

  @override
  String overdueAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня',
      many: 'дней',
      few: 'дня',
      one: 'день',
    );
    return 'Срок истёк $count $_temp0 назад';
  }

  @override
  String get loginTitle => 'Вход в eskert.kz';

  @override
  String get loginSubtitle => 'Введите номер телефона и пароль';

  @override
  String get phoneLabel => 'Номер телефона';

  @override
  String get phoneHint => '+7 (7XX) XXX-XX-XX';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get loginButton => 'Войти';

  @override
  String get demoAccountsHint => 'Демо-аккаунты (нажмите, чтобы подставить):';

  @override
  String get errorPhoneFormat => 'Введите номер в формате +7 (7XX) XXX-XX-XX';

  @override
  String get errorWrongCredentials => 'Неверный номер или пароль';

  @override
  String get languageTitle => 'Язык';

  @override
  String get languageTooltip => 'Сменить язык';

  @override
  String greeting(String name) {
    return 'Здравствуйте, $name';
  }

  @override
  String get greetingNoName => 'Здравствуйте!';

  @override
  String homeSubtitle(String city) {
    return 'Сообщите о проблеме в $city';
  }

  @override
  String get homeSubtitleNoCity => 'Сообщите о проблеме в вашем городе';

  @override
  String get searchHint => 'Поиск по описанию, адресу, категории';

  @override
  String get categoriesTitle => 'Категории';

  @override
  String get recentlyFixed => 'Недавно исправлено';

  @override
  String get filterAll => 'Все';

  @override
  String get nothingFound => 'Ничего не найдено';

  @override
  String get retry => 'Повторить';

  @override
  String errorServer(int code) {
    return 'Ошибка сервера: код $code';
  }

  @override
  String get errorNoInternet => 'Нет подключения к интернету';

  @override
  String get errorTimeout => 'Сервер не отвечает, попробуйте позже';

  @override
  String get errorBadFormat => 'Неверный формат данных';

  @override
  String get myReportsTitle => 'Мои обращения';

  @override
  String tabActive(int count) {
    return 'Активные ($count)';
  }

  @override
  String tabFixed(int count) {
    return 'Исправленные ($count)';
  }

  @override
  String get emptyActive => 'Активных обращений пока нет';

  @override
  String get emptyFixed => 'Исправленных обращений пока нет';

  @override
  String get reportProblem => 'Сообщить о проблеме';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get nameNotSet => 'Имя не указано';

  @override
  String get statSent => 'Отправлено';

  @override
  String get statFixed => 'Исправлено';

  @override
  String get statSupported => 'Поддержано';

  @override
  String get phoneLoginLabel => 'Телефон (номер входа)';

  @override
  String get phoneNotSet => 'Не указан';

  @override
  String get cityLabel => 'Город';

  @override
  String get editProfile => 'Редактировать профиль';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get darkTheme => 'Тёмная тема';

  @override
  String get logout => 'Выйти';

  @override
  String get logoutConfirmTitle => 'Выйти из аккаунта?';

  @override
  String get cancel => 'Отмена';

  @override
  String get nameLabel => 'Имя';

  @override
  String get nameRequired => 'Введите имя';

  @override
  String get save => 'Сохранить';

  @override
  String get newReportTitle => 'Новое обращение';

  @override
  String get stepPhoto => 'Фото проблемы';

  @override
  String get stepLocation => 'Местоположение';

  @override
  String get stepCategory => 'Категория';

  @override
  String get stepDescription => 'Описание';

  @override
  String get photoOnlyCamera =>
      'Фото делается только камерой — выбрать из галереи нельзя.';

  @override
  String get takePhoto => 'Сфотографировать';

  @override
  String get retakePhoto => 'Переснять';

  @override
  String get cameraDenied =>
      'Нет доступа к камере. Разрешите его в настройках.';

  @override
  String get cameraError => 'Не удалось сделать снимок';

  @override
  String get locationFirstPhoto =>
      'Сначала сделайте снимок — местоположение определится само.';

  @override
  String get locating => 'Определяем местоположение…';

  @override
  String get addressNotFound => 'Адрес не найден';

  @override
  String coordsAccuracy(String coords, int meters) {
    return '$coords · точность ±$meters м';
  }

  @override
  String get checkPassed => 'Проверка пройдена';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get relocate => 'Определить заново';

  @override
  String get descriptionHint => 'Что случилось? Чем опасно?';

  @override
  String get descriptionEmpty => 'Опишите проблему';

  @override
  String descriptionMin(int count) {
    return 'Минимум $count символов';
  }

  @override
  String descriptionMax(int count) {
    return 'Максимум $count символов';
  }

  @override
  String get submit => 'Отправить';

  @override
  String get needNameInProfile =>
      'Укажите имя в профиле, чтобы отправить обращение';

  @override
  String get profileAction => 'Профиль';

  @override
  String get acceptedDialogTitle => 'Обращение принято';

  @override
  String acceptedDialogBody(int number, String date) {
    return 'Обращение №$number принято, срок до $date.';
  }

  @override
  String get done => 'Готово';

  @override
  String get captureServiceDisabled =>
      'Геолокация выключена. Включите её, чтобы отправить обращение.';

  @override
  String get capturePermissionDenied =>
      'Нет разрешения на геолокацию. Разрешите доступ в настройках.';

  @override
  String get captureUnavailable =>
      'Не удалось определить местоположение, выйдите на открытое место.';

  @override
  String get captureMocked => 'Обнаружена подменённая геолокация';

  @override
  String get captureInaccurate =>
      'Слишком неточное местоположение, выйдите на открытое место';

  @override
  String get capturePhotoStale => 'Снимок устарел, сфотографируйте заново';

  @override
  String reportNumberTitle(int number) {
    return 'Обращение №$number';
  }

  @override
  String reportNumberShort(int number) {
    return '№ $number';
  }

  @override
  String get mineMark => 'Моё';

  @override
  String get sectionStatus => 'Статус обращения';

  @override
  String get sectionDeadline => 'Срок';

  @override
  String get sectionPlace => 'Место';

  @override
  String get sectionDescription => 'Описание';

  @override
  String get sectionApplicant => 'Заявитель';

  @override
  String get sectionSupport => 'Поддержка';

  @override
  String coordsWithAccuracy(String coords, int meters) {
    return '$coords (точность ±$meters м)';
  }

  @override
  String shotAt(String date) {
    return 'Снято: $date';
  }

  @override
  String fixDeadline(String date) {
    return 'Срок исправления: $date';
  }

  @override
  String supportedCount(int count) {
    return 'Поддержали: $count';
  }

  @override
  String get supportButton => 'Поддержать';

  @override
  String get supportedButton => 'Вы поддержали';

  @override
  String get newsTitle => 'Новости';

  @override
  String get newsTabNews => 'Новости Казахстана';

  @override
  String get newsTabChangelog => 'Что нового в приложении';

  @override
  String get newsSource => 'Источник: Tengrinews.kz';

  @override
  String get newsEmpty => 'Новостей пока нет';

  @override
  String get newsOpenFailed => 'Не удалось открыть статью';

  @override
  String newsItemSource(String date) {
    return 'Tengrinews.kz · $date';
  }

  @override
  String get changelogCurrent => 'Текущая';

  @override
  String changelogVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get changelogEmpty => 'История изменений пока пуста';

  @override
  String whatsNewTitle(String version) {
    return 'Что нового в версии $version';
  }

  @override
  String get whatsNewGotIt => 'Понятно';

  @override
  String aboutApp(String version) {
    return 'О приложении · версия $version';
  }

  @override
  String offlineBanner(String date) {
    return 'Нет интернета · показаны данные от $date';
  }

  @override
  String semReportPhoto(String category) {
    return 'Фото обращения: $category';
  }

  @override
  String get semNewsImage => 'Изображение к новости';

  @override
  String semStatus(String status) {
    return 'Статус: $status';
  }

  @override
  String semActiveReports(int count) {
    return 'Активных обращений: $count';
  }

  @override
  String get semSelected => 'выбрана';

  @override
  String get semNotSelected => 'не выбрана';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';
}
