// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hoppd';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get commonBack => 'Back';

  @override
  String get missingSettingsTitle => 'Hoppd can\'t start';

  @override
  String missingSettingsMessage(String name) {
    return 'The setting $name is missing.';
  }

  @override
  String get unexpectedErrorTitle => 'Hoppd ran into a problem';

  @override
  String get unexpectedErrorMessage =>
      'Try again. If it keeps happening, report it with this reference:';

  @override
  String get failureNoConnection => 'No connection. Try again.';

  @override
  String get failureSignedOut => 'Sign in, then return to where you were.';

  @override
  String get failureNotFound => 'This isn\'t available.';

  @override
  String get failureChanged =>
      'Someone else changed this. Look at the new version before choosing again.';

  @override
  String get failureBreaksRule => 'This can\'t be saved.';

  @override
  String get failureUsernameTaken => 'That username is taken.';

  @override
  String get failureEmailTaken => 'That email address is taken.';

  @override
  String get failureUsernameNotAllowed => 'That username isn\'t allowed.';

  @override
  String get failurePasswordNotAllowed => 'That password isn\'t allowed.';

  @override
  String get failureNotAdult => 'You need to be 18 or older.';

  @override
  String get failureCaptchaFailed =>
      'The check that you are a person failed. Try again.';

  @override
  String get failureInvalidBarcode => 'That barcode isn\'t valid.';

  @override
  String get failureLimitReached => 'The limit is reached.';

  @override
  String get failureTooManyAttempts => 'Too many attempts. Try again later.';

  @override
  String get failureAllowanceUsed => 'The allowance is used up.';

  @override
  String get failureOutsideServiceFailed =>
      'This part isn\'t available. The rest of Hoppd keeps working.';

  @override
  String get failureTemporarilyUnavailable =>
      'This is temporarily unavailable.';

  @override
  String get failureUnexpected => 'Hoppd ran into a problem.';

  @override
  String get navigationHome => 'Home';

  @override
  String get navigationSearch => 'Search';

  @override
  String get navigationShelves => 'Shelves';

  @override
  String get navigationProfile => 'Profile';

  @override
  String get navigationAdd => 'Add';

  @override
  String get addMenuRateBeer => 'Rate a beer';

  @override
  String get addMenuAddBeer => 'Add a missing beer';

  @override
  String get addMenuScanBeer => 'Scan a beer';

  @override
  String get beerPlaceholderTitle => 'Beer';

  @override
  String get beerPlaceholderOpen => 'Open a beer';
}
