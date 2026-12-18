// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get appName => 'eskert.kz';

  @override
  String get navFeed => 'Лента';

  @override
  String get navNews => 'Жаңалықтар';

  @override
  String get navReport => 'Хабарлау';

  @override
  String get navMine => 'Менікі';

  @override
  String get navProfile => 'Профиль';

  @override
  String get categoryRoad => 'Жол';

  @override
  String get categorySidewalk => 'Тротуар';

  @override
  String get categoryHatch => 'Люк';

  @override
  String get categoryLighting => 'Жарықтандыру';

  @override
  String get categoryCrossing => 'Өтпе жол / бағдаршам';

  @override
  String get categoryOther => 'Басқа';

  @override
  String get statusAccepted => 'Қабылданды';

  @override
  String get statusInProgress => 'Орындалуда';

  @override
  String get statusFixed => 'Жөнделді';

  @override
  String get statusOverdue => 'Мерзімі өтті';

  @override
  String daysLeftLower(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күн қалды',
      one: '$count күн қалды',
    );
    return '$_temp0';
  }

  @override
  String fixedInLower(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күнде жөнделді',
      one: '$count күнде жөнделді',
    );
    return '$_temp0';
  }

  @override
  String overdueByLower(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күнге',
      one: '$count күнге',
    );
    return '$_temp0';
  }

  @override
  String daysLeftOfTotal(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$total күннің $count күні қалды',
      one: '$total күннің $count күні қалды',
    );
    return '$_temp0';
  }

  @override
  String fixedInCapital(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күнде жөнделді',
      one: '$count күнде жөнделді',
    );
    return '$_temp0';
  }

  @override
  String overdueAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Мерзімі $count күн бұрын өтті',
      one: 'Мерзімі $count күн бұрын өтті',
    );
    return '$_temp0';
  }

  @override
  String get loginTitle => 'eskert.kz қолданбасына кіру';

  @override
  String get loginSubtitle => 'Телефон нөмірі мен құпиясөзді енгізіңіз';

  @override
  String get phoneLabel => 'Телефон нөмірі';

  @override
  String get phoneHint => '+7 (7XX) XXX-XX-XX';

  @override
  String get passwordLabel => 'Құпиясөз';

  @override
  String get loginButton => 'Кіру';

  @override
  String get demoAccountsHint => 'Демо-тіркелгілер (толтыру үшін түртіңіз):';

  @override
  String get errorPhoneFormat =>
      'Нөмірді +7 (7XX) XXX-XX-XX форматында енгізіңіз';

  @override
  String get errorWrongCredentials => 'Нөмір немесе құпиясөз қате';

  @override
  String get languageTitle => 'Тіл';

  @override
  String get languageTooltip => 'Тілді ауыстыру';

  @override
  String greeting(String name) {
    return 'Сәлеметсіз бе, $name';
  }

  @override
  String get greetingNoName => 'Сәлеметсіз бе!';

  @override
  String homeSubtitle(String city) {
    return '$city аумағындағы мәселе туралы хабарлаңыз';
  }

  @override
  String get homeSubtitleNoCity => 'Қалаңыздағы мәселе туралы хабарлаңыз';

  @override
  String get searchHint => 'Сипаттама, мекенжай, санат бойынша іздеу';

  @override
  String get categoriesTitle => 'Санаттар';

  @override
  String get recentlyFixed => 'Жуырда жөнделгендер';

  @override
  String get filterAll => 'Барлығы';

  @override
  String get nothingFound => 'Ештеңе табылмады';

  @override
  String get retry => 'Қайталау';

  @override
  String errorServer(int code) {
    return 'Сервер қатесі: код $code';
  }

  @override
  String get errorNoInternet => 'Интернет байланысы жоқ';

  @override
  String get errorTimeout =>
      'Сервер жауап бермей тұр, кейінірек қайталап көріңіз';

  @override
  String get errorBadFormat => 'Деректер форматы дұрыс емес';

  @override
  String get myReportsTitle => 'Менің өтініштерім';

  @override
  String tabActive(int count) {
    return 'Белсенді ($count)';
  }

  @override
  String tabFixed(int count) {
    return 'Жөнделген ($count)';
  }

  @override
  String get emptyActive => 'Белсенді өтініштер әзірге жоқ';

  @override
  String get emptyFixed => 'Жөнделген өтініштер әзірге жоқ';

  @override
  String get reportProblem => 'Мәселе туралы хабарлау';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get nameNotSet => 'Аты-жөні көрсетілмеген';

  @override
  String get statSent => 'Жіберілді';

  @override
  String get statFixed => 'Жөнделді';

  @override
  String get statSupported => 'Қолдалды';

  @override
  String get phoneLoginLabel => 'Телефон (кіру нөмірі)';

  @override
  String get phoneNotSet => 'Көрсетілмеген';

  @override
  String get cityLabel => 'Қала';

  @override
  String get editProfile => 'Профильді өңдеу';

  @override
  String get settingsTitle => 'Баптаулар';

  @override
  String get darkTheme => 'Қараңғы тақырып';

  @override
  String get logout => 'Шығу';

  @override
  String get logoutConfirmTitle => 'Аккаунттан шығасыз ба?';

  @override
  String get cancel => 'Бас тарту';

  @override
  String get nameLabel => 'Аты-жөні';

  @override
  String get nameRequired => 'Аты-жөніңізді енгізіңіз';

  @override
  String get save => 'Сақтау';

  @override
  String get newReportTitle => 'Жаңа өтініш';

  @override
  String get stepPhoto => 'Мәселенің фотосы';

  @override
  String get stepLocation => 'Орналасқан жері';

  @override
  String get stepCategory => 'Санат';

  @override
  String get stepDescription => 'Сипаттама';

  @override
  String get photoOnlyCamera =>
      'Фотоны тек камерамен түсіруге болады — галереядан таңдауға болмайды.';

  @override
  String get takePhoto => 'Суретке түсіру';

  @override
  String get retakePhoto => 'Қайта түсіру';

  @override
  String get cameraDenied =>
      'Камераға қолжетімділік жоқ. Баптауларда рұқсат беріңіз.';

  @override
  String get cameraError => 'Суретке түсіру мүмкін болмады';

  @override
  String get locationFirstPhoto =>
      'Алдымен суретке түсіріңіз — орналасқан жер өздігінен анықталады.';

  @override
  String get locating => 'Орналасқан жер анықталуда…';

  @override
  String get addressNotFound => 'Мекенжай табылмады';

  @override
  String coordsAccuracy(String coords, int meters) {
    return '$coords · дәлдігі ±$meters м';
  }

  @override
  String get checkPassed => 'Тексеру сәтті өтті';

  @override
  String get openSettings => 'Баптауларды ашу';

  @override
  String get relocate => 'Қайта анықтау';

  @override
  String get descriptionHint => 'Не болды? Неліктен қауіпті?';

  @override
  String get descriptionEmpty => 'Мәселені сипаттаңыз';

  @override
  String descriptionMin(int count) {
    return 'Кемінде $count таңба';
  }

  @override
  String descriptionMax(int count) {
    return 'Ең көбі $count таңба';
  }

  @override
  String get submit => 'Жіберу';

  @override
  String get needNameInProfile =>
      'Өтініш жіберу үшін профильде аты-жөніңізді көрсетіңіз';

  @override
  String get profileAction => 'Профиль';

  @override
  String get acceptedDialogTitle => 'Өтініш қабылданды';

  @override
  String acceptedDialogBody(int number, String date) {
    return '№$number өтініш қабылданды, мерзімі — $date дейін.';
  }

  @override
  String get done => 'Дайын';

  @override
  String get captureServiceDisabled =>
      'Геолокация өшірулі. Өтініш жіберу үшін оны қосыңыз.';

  @override
  String get capturePermissionDenied =>
      'Геолокацияға рұқсат жоқ. Баптауларда қолжетімділікке рұқсат беріңіз.';

  @override
  String get captureUnavailable =>
      'Орналасқан жерді анықтау мүмкін болмады, ашық жерге шығыңыз.';

  @override
  String get captureMocked => 'Жалған геолокация анықталды';

  @override
  String get captureInaccurate =>
      'Орналасқан жер тым дәл емес, ашық жерге шығыңыз';

  @override
  String get capturePhotoStale => 'Сурет ескірген, қайта түсіріңіз';

  @override
  String reportNumberTitle(int number) {
    return '№$number өтініш';
  }

  @override
  String reportNumberShort(int number) {
    return '№ $number';
  }

  @override
  String get mineMark => 'Менікі';

  @override
  String get sectionStatus => 'Өтініш мәртебесі';

  @override
  String get sectionDeadline => 'Мерзімі';

  @override
  String get sectionPlace => 'Орны';

  @override
  String get sectionDescription => 'Сипаттама';

  @override
  String get sectionApplicant => 'Өтініш беруші';

  @override
  String get sectionSupport => 'Қолдау';

  @override
  String coordsWithAccuracy(String coords, int meters) {
    return '$coords (дәлдігі ±$meters м)';
  }

  @override
  String shotAt(String date) {
    return 'Түсірілген уақыты: $date';
  }

  @override
  String fixDeadline(String date) {
    return 'Жөндеу мерзімі: $date';
  }

  @override
  String supportedCount(int count) {
    return 'Қолдағандар: $count';
  }

  @override
  String get supportButton => 'Қолдау';

  @override
  String get supportedButton => 'Сіз қолдадыңыз';

  @override
  String get newsTitle => 'Жаңалықтар';

  @override
  String get newsTabNews => 'Қазақстан жаңалықтары';

  @override
  String get newsTabChangelog => 'Қолданбада не жаңа?';

  @override
  String get newsSource => 'Дереккөз: Tengrinews.kz';

  @override
  String get newsEmpty => 'Әзірге жаңалық жоқ';

  @override
  String get newsOpenFailed => 'Мақаланы ашу мүмкін болмады';

  @override
  String newsItemSource(String date) {
    return 'Tengrinews.kz · $date';
  }

  @override
  String get changelogCurrent => 'Ағымдағы';

  @override
  String changelogVersion(String version) {
    return '$version нұсқасы';
  }

  @override
  String get changelogEmpty => 'Өзгерістер тарихы әзірге бос';

  @override
  String whatsNewTitle(String version) {
    return '$version нұсқасында не жаңа';
  }

  @override
  String get whatsNewGotIt => 'Түсінікті';

  @override
  String aboutApp(String version) {
    return 'Қолданба туралы · $version нұсқасы';
  }

  @override
  String offlineBanner(String date) {
    return 'Интернет жоқ · көрсетілген деректер: $date';
  }

  @override
  String semReportPhoto(String category) {
    return 'Өтініштің фотосы: $category';
  }

  @override
  String get semNewsImage => 'Жаңалыққа арналған сурет';

  @override
  String semStatus(String status) {
    return 'Мәртебесі: $status';
  }

  @override
  String semActiveReports(int count) {
    return 'Белсенді өтініштер: $count';
  }

  @override
  String get semSelected => 'таңдалған';

  @override
  String get semNotSelected => 'таңдалмаған';

  @override
  String get showPassword => 'Құпиясөзді көрсету';

  @override
  String get hidePassword => 'Құпиясөзді жасыру';
}
