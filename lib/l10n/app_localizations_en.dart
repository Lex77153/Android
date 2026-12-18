// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'eskert.kz';

  @override
  String get navFeed => 'Feed';

  @override
  String get navNews => 'News';

  @override
  String get navReport => 'Report';

  @override
  String get navMine => 'Mine';

  @override
  String get navProfile => 'Profile';

  @override
  String get categoryRoad => 'Road';

  @override
  String get categorySidewalk => 'Sidewalk';

  @override
  String get categoryHatch => 'Manhole';

  @override
  String get categoryLighting => 'Lighting';

  @override
  String get categoryCrossing => 'Crossing / traffic light';

  @override
  String get categoryOther => 'Other';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusFixed => 'Fixed';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String daysLeftLower(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '$count day left',
    );
    return '$_temp0';
  }

  @override
  String fixedInLower(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return 'fixed in $_temp0';
  }

  @override
  String overdueByLower(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return 'by $_temp0';
  }

  @override
  String daysLeftOfTotal(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0 left of $total';
  }

  @override
  String fixedInCapital(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return 'Fixed in $_temp0';
  }

  @override
  String overdueAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return 'Deadline passed $_temp0 ago';
  }

  @override
  String get loginTitle => 'Sign in to eskert.kz';

  @override
  String get loginSubtitle => 'Enter your phone number and password';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneHint => '+7 (7XX) XXX-XX-XX';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get demoAccountsHint => 'Demo accounts (tap to fill in):';

  @override
  String get errorPhoneFormat => 'Enter the number as +7 (7XX) XXX-XX-XX';

  @override
  String get errorWrongCredentials => 'Wrong phone number or password';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageTooltip => 'Change language';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get greetingNoName => 'Hello!';

  @override
  String homeSubtitle(String city) {
    return 'Report a problem in $city';
  }

  @override
  String get homeSubtitleNoCity => 'Report a problem in your city';

  @override
  String get searchHint => 'Search by description, address, category';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get recentlyFixed => 'Recently fixed';

  @override
  String get filterAll => 'All';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get retry => 'Retry';

  @override
  String errorServer(int code) {
    return 'Server error: code $code';
  }

  @override
  String get errorNoInternet => 'No internet connection';

  @override
  String get errorTimeout =>
      'The server is not responding, please try again later';

  @override
  String get errorBadFormat => 'Invalid data format';

  @override
  String get myReportsTitle => 'My reports';

  @override
  String tabActive(int count) {
    return 'Active ($count)';
  }

  @override
  String tabFixed(int count) {
    return 'Fixed ($count)';
  }

  @override
  String get emptyActive => 'No active reports yet';

  @override
  String get emptyFixed => 'No fixed reports yet';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get profileTitle => 'Profile';

  @override
  String get nameNotSet => 'Name not set';

  @override
  String get statSent => 'Sent';

  @override
  String get statFixed => 'Fixed';

  @override
  String get statSupported => 'Supported';

  @override
  String get phoneLoginLabel => 'Phone (login number)';

  @override
  String get phoneNotSet => 'Not set';

  @override
  String get cityLabel => 'City';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get darkTheme => 'Dark theme';

  @override
  String get logout => 'Sign out';

  @override
  String get logoutConfirmTitle => 'Sign out of your account?';

  @override
  String get cancel => 'Cancel';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameRequired => 'Enter your name';

  @override
  String get save => 'Save';

  @override
  String get newReportTitle => 'New report';

  @override
  String get stepPhoto => 'Photo of the problem';

  @override
  String get stepLocation => 'Location';

  @override
  String get stepCategory => 'Category';

  @override
  String get stepDescription => 'Description';

  @override
  String get photoOnlyCamera =>
      'Photos can only be taken with the camera — picking from the gallery is not allowed.';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get retakePhoto => 'Retake';

  @override
  String get cameraDenied => 'No access to the camera. Allow it in settings.';

  @override
  String get cameraError => 'Could not take the photo';

  @override
  String get locationFirstPhoto =>
      'Take a photo first — the location will be detected automatically.';

  @override
  String get locating => 'Detecting location…';

  @override
  String get addressNotFound => 'Address not found';

  @override
  String coordsAccuracy(String coords, int meters) {
    return '$coords · accuracy ±$meters m';
  }

  @override
  String get checkPassed => 'Check passed';

  @override
  String get openSettings => 'Open settings';

  @override
  String get relocate => 'Detect again';

  @override
  String get descriptionHint => 'What happened? Why is it dangerous?';

  @override
  String get descriptionEmpty => 'Describe the problem';

  @override
  String descriptionMin(int count) {
    return 'At least $count characters';
  }

  @override
  String descriptionMax(int count) {
    return 'At most $count characters';
  }

  @override
  String get submit => 'Submit';

  @override
  String get needNameInProfile =>
      'Add your name in the profile to submit a report';

  @override
  String get profileAction => 'Profile';

  @override
  String get acceptedDialogTitle => 'Report accepted';

  @override
  String acceptedDialogBody(int number, String date) {
    return 'Report No. $number has been accepted, due by $date.';
  }

  @override
  String get done => 'Done';

  @override
  String get captureServiceDisabled =>
      'Location is turned off. Turn it on to submit a report.';

  @override
  String get capturePermissionDenied =>
      'No permission to use location. Allow access in the settings.';

  @override
  String get captureUnavailable =>
      'Could not determine your location, move to an open area.';

  @override
  String get captureMocked => 'Fake location detected';

  @override
  String get captureInaccurate =>
      'The location is too inaccurate, move to an open area';

  @override
  String get capturePhotoStale =>
      'The photo is outdated, please take a new one';

  @override
  String reportNumberTitle(int number) {
    return 'Report No. $number';
  }

  @override
  String reportNumberShort(int number) {
    return 'No. $number';
  }

  @override
  String get mineMark => 'Mine';

  @override
  String get sectionStatus => 'Report status';

  @override
  String get sectionDeadline => 'Deadline';

  @override
  String get sectionPlace => 'Place';

  @override
  String get sectionDescription => 'Description';

  @override
  String get sectionApplicant => 'Applicant';

  @override
  String get sectionSupport => 'Support';

  @override
  String coordsWithAccuracy(String coords, int meters) {
    return '$coords (accuracy ±$meters m)';
  }

  @override
  String shotAt(String date) {
    return 'Taken: $date';
  }

  @override
  String fixDeadline(String date) {
    return 'Fix deadline: $date';
  }

  @override
  String supportedCount(int count) {
    return 'Supporters: $count';
  }

  @override
  String get supportButton => 'Support';

  @override
  String get supportedButton => 'You supported this';

  @override
  String get newsTitle => 'News';

  @override
  String get newsTabNews => 'Kazakhstan news';

  @override
  String get newsTabChangelog => 'What\'s new in the app';

  @override
  String get newsSource => 'Source: Tengrinews.kz';

  @override
  String get newsEmpty => 'No news yet';

  @override
  String get newsOpenFailed => 'Could not open the article';

  @override
  String newsItemSource(String date) {
    return 'Tengrinews.kz · $date';
  }

  @override
  String get changelogCurrent => 'Current';

  @override
  String changelogVersion(String version) {
    return 'Version $version';
  }

  @override
  String get changelogEmpty => 'No change history yet';

  @override
  String whatsNewTitle(String version) {
    return 'What\'s new in version $version';
  }

  @override
  String get whatsNewGotIt => 'Got it';

  @override
  String aboutApp(String version) {
    return 'About the app · version $version';
  }

  @override
  String offlineBanner(String date) {
    return 'No internet · showing data from $date';
  }

  @override
  String semReportPhoto(String category) {
    return 'Report photo: $category';
  }

  @override
  String get semNewsImage => 'News image';

  @override
  String semStatus(String status) {
    return 'Status: $status';
  }

  @override
  String semActiveReports(int count) {
    return 'Active reports: $count';
  }

  @override
  String get semSelected => 'selected';

  @override
  String get semNotSelected => 'not selected';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';
}
