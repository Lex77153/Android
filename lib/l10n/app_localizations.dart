import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @appName.
  ///
  /// In ru, this message translates to:
  /// **'eskert.kz'**
  String get appName;

  /// No description provided for @navFeed.
  ///
  /// In ru, this message translates to:
  /// **'Лента'**
  String get navFeed;

  /// No description provided for @navNews.
  ///
  /// In ru, this message translates to:
  /// **'Новости'**
  String get navNews;

  /// No description provided for @navReport.
  ///
  /// In ru, this message translates to:
  /// **'Сообщить'**
  String get navReport;

  /// No description provided for @navMine.
  ///
  /// In ru, this message translates to:
  /// **'Мои'**
  String get navMine;

  /// No description provided for @navProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get navProfile;

  /// No description provided for @categoryRoad.
  ///
  /// In ru, this message translates to:
  /// **'Дорога'**
  String get categoryRoad;

  /// No description provided for @categorySidewalk.
  ///
  /// In ru, this message translates to:
  /// **'Тротуар'**
  String get categorySidewalk;

  /// No description provided for @categoryHatch.
  ///
  /// In ru, this message translates to:
  /// **'Люк'**
  String get categoryHatch;

  /// No description provided for @categoryLighting.
  ///
  /// In ru, this message translates to:
  /// **'Освещение'**
  String get categoryLighting;

  /// No description provided for @categoryCrossing.
  ///
  /// In ru, this message translates to:
  /// **'Переход / светофор'**
  String get categoryCrossing;

  /// No description provided for @categoryOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get categoryOther;

  /// No description provided for @statusAccepted.
  ///
  /// In ru, this message translates to:
  /// **'Принято'**
  String get statusAccepted;

  /// No description provided for @statusInProgress.
  ///
  /// In ru, this message translates to:
  /// **'В работе'**
  String get statusInProgress;

  /// No description provided for @statusFixed.
  ///
  /// In ru, this message translates to:
  /// **'Исправлено'**
  String get statusFixed;

  /// No description provided for @statusOverdue.
  ///
  /// In ru, this message translates to:
  /// **'Просрочено'**
  String get statusOverdue;

  /// No description provided for @daysLeftLower.
  ///
  /// In ru, this message translates to:
  /// **'осталось {count} {count, plural, one{день} few{дня} many{дней} other{дня}}'**
  String daysLeftLower(int count);

  /// No description provided for @fixedInLower.
  ///
  /// In ru, this message translates to:
  /// **'исправлено за {count} {count, plural, one{день} few{дня} many{дней} other{дня}}'**
  String fixedInLower(int count);

  /// No description provided for @overdueByLower.
  ///
  /// In ru, this message translates to:
  /// **'на {count} {count, plural, one{день} few{дня} many{дней} other{дня}}'**
  String overdueByLower(int count);

  /// No description provided for @daysLeftOfTotal.
  ///
  /// In ru, this message translates to:
  /// **'Осталось {count} {count, plural, one{день} few{дня} many{дней} other{дня}} из {total}'**
  String daysLeftOfTotal(int count, int total);

  /// No description provided for @fixedInCapital.
  ///
  /// In ru, this message translates to:
  /// **'Исправлено за {count} {count, plural, one{день} few{дня} many{дней} other{дня}}'**
  String fixedInCapital(int count);

  /// No description provided for @overdueAgo.
  ///
  /// In ru, this message translates to:
  /// **'Срок истёк {count} {count, plural, one{день} few{дня} many{дней} other{дня}} назад'**
  String overdueAgo(int count);

  /// No description provided for @loginTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход в eskert.kz'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите номер телефона и пароль'**
  String get loginSubtitle;

  /// No description provided for @phoneLabel.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In ru, this message translates to:
  /// **'+7 (7XX) XXX-XX-XX'**
  String get phoneHint;

  /// No description provided for @passwordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get passwordLabel;

  /// No description provided for @loginButton.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get loginButton;

  /// No description provided for @demoAccountsHint.
  ///
  /// In ru, this message translates to:
  /// **'Демо-аккаунты (нажмите, чтобы подставить):'**
  String get demoAccountsHint;

  /// No description provided for @errorPhoneFormat.
  ///
  /// In ru, this message translates to:
  /// **'Введите номер в формате +7 (7XX) XXX-XX-XX'**
  String get errorPhoneFormat;

  /// No description provided for @errorWrongCredentials.
  ///
  /// In ru, this message translates to:
  /// **'Неверный номер или пароль'**
  String get errorWrongCredentials;

  /// No description provided for @languageTitle.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get languageTitle;

  /// No description provided for @languageTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Сменить язык'**
  String get languageTooltip;

  /// No description provided for @greeting.
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте, {name}'**
  String greeting(String name);

  /// No description provided for @greetingNoName.
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте!'**
  String get greetingNoName;

  /// No description provided for @homeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Сообщите о проблеме в {city}'**
  String homeSubtitle(String city);

  /// No description provided for @homeSubtitleNoCity.
  ///
  /// In ru, this message translates to:
  /// **'Сообщите о проблеме в вашем городе'**
  String get homeSubtitleNoCity;

  /// No description provided for @searchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по описанию, адресу, категории'**
  String get searchHint;

  /// No description provided for @categoriesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Категории'**
  String get categoriesTitle;

  /// No description provided for @recentlyFixed.
  ///
  /// In ru, this message translates to:
  /// **'Недавно исправлено'**
  String get recentlyFixed;

  /// No description provided for @filterAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get filterAll;

  /// No description provided for @nothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get nothingFound;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @errorServer.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка сервера: код {code}'**
  String errorServer(int code);

  /// No description provided for @errorNoInternet.
  ///
  /// In ru, this message translates to:
  /// **'Нет подключения к интернету'**
  String get errorNoInternet;

  /// No description provided for @errorTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Сервер не отвечает, попробуйте позже'**
  String get errorTimeout;

  /// No description provided for @errorBadFormat.
  ///
  /// In ru, this message translates to:
  /// **'Неверный формат данных'**
  String get errorBadFormat;

  /// No description provided for @myReportsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мои обращения'**
  String get myReportsTitle;

  /// No description provided for @tabActive.
  ///
  /// In ru, this message translates to:
  /// **'Активные ({count})'**
  String tabActive(int count);

  /// No description provided for @tabFixed.
  ///
  /// In ru, this message translates to:
  /// **'Исправленные ({count})'**
  String tabFixed(int count);

  /// No description provided for @emptyActive.
  ///
  /// In ru, this message translates to:
  /// **'Активных обращений пока нет'**
  String get emptyActive;

  /// No description provided for @emptyFixed.
  ///
  /// In ru, this message translates to:
  /// **'Исправленных обращений пока нет'**
  String get emptyFixed;

  /// No description provided for @reportProblem.
  ///
  /// In ru, this message translates to:
  /// **'Сообщить о проблеме'**
  String get reportProblem;

  /// No description provided for @profileTitle.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profileTitle;

  /// No description provided for @nameNotSet.
  ///
  /// In ru, this message translates to:
  /// **'Имя не указано'**
  String get nameNotSet;

  /// No description provided for @statSent.
  ///
  /// In ru, this message translates to:
  /// **'Отправлено'**
  String get statSent;

  /// No description provided for @statFixed.
  ///
  /// In ru, this message translates to:
  /// **'Исправлено'**
  String get statFixed;

  /// No description provided for @statSupported.
  ///
  /// In ru, this message translates to:
  /// **'Поддержано'**
  String get statSupported;

  /// No description provided for @phoneLoginLabel.
  ///
  /// In ru, this message translates to:
  /// **'Телефон (номер входа)'**
  String get phoneLoginLabel;

  /// No description provided for @phoneNotSet.
  ///
  /// In ru, this message translates to:
  /// **'Не указан'**
  String get phoneNotSet;

  /// No description provided for @cityLabel.
  ///
  /// In ru, this message translates to:
  /// **'Город'**
  String get cityLabel;

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать профиль'**
  String get editProfile;

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsTitle;

  /// No description provided for @darkTheme.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная тема'**
  String get darkTheme;

  /// No description provided for @logout.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get logoutConfirmTitle;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @nameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get nameLabel;

  /// No description provided for @nameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите имя'**
  String get nameRequired;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @newReportTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новое обращение'**
  String get newReportTitle;

  /// No description provided for @stepPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Фото проблемы'**
  String get stepPhoto;

  /// No description provided for @stepLocation.
  ///
  /// In ru, this message translates to:
  /// **'Местоположение'**
  String get stepLocation;

  /// No description provided for @stepCategory.
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get stepCategory;

  /// No description provided for @stepDescription.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get stepDescription;

  /// No description provided for @photoOnlyCamera.
  ///
  /// In ru, this message translates to:
  /// **'Фото делается только камерой — выбрать из галереи нельзя.'**
  String get photoOnlyCamera;

  /// No description provided for @takePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Сфотографировать'**
  String get takePhoto;

  /// No description provided for @retakePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Переснять'**
  String get retakePhoto;

  /// No description provided for @cameraDenied.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к камере. Разрешите его в настройках.'**
  String get cameraDenied;

  /// No description provided for @cameraError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сделать снимок'**
  String get cameraError;

  /// No description provided for @locationFirstPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Сначала сделайте снимок — местоположение определится само.'**
  String get locationFirstPhoto;

  /// No description provided for @locating.
  ///
  /// In ru, this message translates to:
  /// **'Определяем местоположение…'**
  String get locating;

  /// No description provided for @addressNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Адрес не найден'**
  String get addressNotFound;

  /// No description provided for @coordsAccuracy.
  ///
  /// In ru, this message translates to:
  /// **'{coords} · точность ±{meters} м'**
  String coordsAccuracy(String coords, int meters);

  /// No description provided for @checkPassed.
  ///
  /// In ru, this message translates to:
  /// **'Проверка пройдена'**
  String get checkPassed;

  /// No description provided for @openSettings.
  ///
  /// In ru, this message translates to:
  /// **'Открыть настройки'**
  String get openSettings;

  /// No description provided for @relocate.
  ///
  /// In ru, this message translates to:
  /// **'Определить заново'**
  String get relocate;

  /// No description provided for @descriptionHint.
  ///
  /// In ru, this message translates to:
  /// **'Что случилось? Чем опасно?'**
  String get descriptionHint;

  /// No description provided for @descriptionEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Опишите проблему'**
  String get descriptionEmpty;

  /// No description provided for @descriptionMin.
  ///
  /// In ru, this message translates to:
  /// **'Минимум {count} символов'**
  String descriptionMin(int count);

  /// No description provided for @descriptionMax.
  ///
  /// In ru, this message translates to:
  /// **'Максимум {count} символов'**
  String descriptionMax(int count);

  /// No description provided for @submit.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get submit;

  /// No description provided for @needNameInProfile.
  ///
  /// In ru, this message translates to:
  /// **'Укажите имя в профиле, чтобы отправить обращение'**
  String get needNameInProfile;

  /// No description provided for @profileAction.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profileAction;

  /// No description provided for @acceptedDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Обращение принято'**
  String get acceptedDialogTitle;

  /// No description provided for @acceptedDialogBody.
  ///
  /// In ru, this message translates to:
  /// **'Обращение №{number} принято, срок до {date}.'**
  String acceptedDialogBody(int number, String date);

  /// No description provided for @done.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get done;

  /// No description provided for @captureServiceDisabled.
  ///
  /// In ru, this message translates to:
  /// **'Геолокация выключена. Включите её, чтобы отправить обращение.'**
  String get captureServiceDisabled;

  /// No description provided for @capturePermissionDenied.
  ///
  /// In ru, this message translates to:
  /// **'Нет разрешения на геолокацию. Разрешите доступ в настройках.'**
  String get capturePermissionDenied;

  /// No description provided for @captureUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось определить местоположение, выйдите на открытое место.'**
  String get captureUnavailable;

  /// No description provided for @captureMocked.
  ///
  /// In ru, this message translates to:
  /// **'Обнаружена подменённая геолокация'**
  String get captureMocked;

  /// No description provided for @captureInaccurate.
  ///
  /// In ru, this message translates to:
  /// **'Слишком неточное местоположение, выйдите на открытое место'**
  String get captureInaccurate;

  /// No description provided for @capturePhotoStale.
  ///
  /// In ru, this message translates to:
  /// **'Снимок устарел, сфотографируйте заново'**
  String get capturePhotoStale;

  /// No description provided for @reportNumberTitle.
  ///
  /// In ru, this message translates to:
  /// **'Обращение №{number}'**
  String reportNumberTitle(int number);

  /// No description provided for @reportNumberShort.
  ///
  /// In ru, this message translates to:
  /// **'№ {number}'**
  String reportNumberShort(int number);

  /// No description provided for @mineMark.
  ///
  /// In ru, this message translates to:
  /// **'Моё'**
  String get mineMark;

  /// No description provided for @sectionStatus.
  ///
  /// In ru, this message translates to:
  /// **'Статус обращения'**
  String get sectionStatus;

  /// No description provided for @sectionDeadline.
  ///
  /// In ru, this message translates to:
  /// **'Срок'**
  String get sectionDeadline;

  /// No description provided for @sectionPlace.
  ///
  /// In ru, this message translates to:
  /// **'Место'**
  String get sectionPlace;

  /// No description provided for @sectionDescription.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get sectionDescription;

  /// No description provided for @sectionApplicant.
  ///
  /// In ru, this message translates to:
  /// **'Заявитель'**
  String get sectionApplicant;

  /// No description provided for @sectionSupport.
  ///
  /// In ru, this message translates to:
  /// **'Поддержка'**
  String get sectionSupport;

  /// No description provided for @coordsWithAccuracy.
  ///
  /// In ru, this message translates to:
  /// **'{coords} (точность ±{meters} м)'**
  String coordsWithAccuracy(String coords, int meters);

  /// No description provided for @shotAt.
  ///
  /// In ru, this message translates to:
  /// **'Снято: {date}'**
  String shotAt(String date);

  /// No description provided for @fixDeadline.
  ///
  /// In ru, this message translates to:
  /// **'Срок исправления: {date}'**
  String fixDeadline(String date);

  /// No description provided for @supportedCount.
  ///
  /// In ru, this message translates to:
  /// **'Поддержали: {count}'**
  String supportedCount(int count);

  /// No description provided for @supportButton.
  ///
  /// In ru, this message translates to:
  /// **'Поддержать'**
  String get supportButton;

  /// No description provided for @supportedButton.
  ///
  /// In ru, this message translates to:
  /// **'Вы поддержали'**
  String get supportedButton;

  /// No description provided for @newsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новости'**
  String get newsTitle;

  /// No description provided for @newsTabNews.
  ///
  /// In ru, this message translates to:
  /// **'Новости Казахстана'**
  String get newsTabNews;

  /// No description provided for @newsTabChangelog.
  ///
  /// In ru, this message translates to:
  /// **'Что нового в приложении'**
  String get newsTabChangelog;

  /// No description provided for @newsSource.
  ///
  /// In ru, this message translates to:
  /// **'Источник: Tengrinews.kz'**
  String get newsSource;

  /// No description provided for @newsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Новостей пока нет'**
  String get newsEmpty;

  /// No description provided for @newsOpenFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть статью'**
  String get newsOpenFailed;

  /// No description provided for @newsItemSource.
  ///
  /// In ru, this message translates to:
  /// **'Tengrinews.kz · {date}'**
  String newsItemSource(String date);

  /// No description provided for @changelogCurrent.
  ///
  /// In ru, this message translates to:
  /// **'Текущая'**
  String get changelogCurrent;

  /// No description provided for @changelogVersion.
  ///
  /// In ru, this message translates to:
  /// **'Версия {version}'**
  String changelogVersion(String version);

  /// No description provided for @changelogEmpty.
  ///
  /// In ru, this message translates to:
  /// **'История изменений пока пуста'**
  String get changelogEmpty;

  /// No description provided for @whatsNewTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что нового в версии {version}'**
  String whatsNewTitle(String version);

  /// No description provided for @whatsNewGotIt.
  ///
  /// In ru, this message translates to:
  /// **'Понятно'**
  String get whatsNewGotIt;

  /// No description provided for @aboutApp.
  ///
  /// In ru, this message translates to:
  /// **'О приложении · версия {version}'**
  String aboutApp(String version);

  /// No description provided for @offlineBanner.
  ///
  /// In ru, this message translates to:
  /// **'Нет интернета · показаны данные от {date}'**
  String offlineBanner(String date);

  /// No description provided for @semReportPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Фото обращения: {category}'**
  String semReportPhoto(String category);

  /// No description provided for @semNewsImage.
  ///
  /// In ru, this message translates to:
  /// **'Изображение к новости'**
  String get semNewsImage;

  /// No description provided for @semStatus.
  ///
  /// In ru, this message translates to:
  /// **'Статус: {status}'**
  String semStatus(String status);

  /// No description provided for @semActiveReports.
  ///
  /// In ru, this message translates to:
  /// **'Активных обращений: {count}'**
  String semActiveReports(int count);

  /// No description provided for @semSelected.
  ///
  /// In ru, this message translates to:
  /// **'выбрана'**
  String get semSelected;

  /// No description provided for @semNotSelected.
  ///
  /// In ru, this message translates to:
  /// **'не выбрана'**
  String get semNotSelected;

  /// No description provided for @showPassword.
  ///
  /// In ru, this message translates to:
  /// **'Показать пароль'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть пароль'**
  String get hidePassword;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'kk':
      return AppLocalizationsKk();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
