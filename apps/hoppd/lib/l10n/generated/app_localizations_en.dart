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
  String get failureScoreNotAllowed =>
      'Give each score from 0.5 to 5, in half steps.';

  @override
  String get failureTastedOnInFuture => 'Choose today or an earlier day.';

  @override
  String get failureVesselNotFound =>
      'That vessel is no longer in Hoppd. Choose another, or none.';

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
  String get commonShowPassword => 'Show password';

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInEmailLabel => 'Email address';

  @override
  String get signInPasswordLabel => 'Password';

  @override
  String get signInSubmitButton => 'Sign in';

  @override
  String get signInNeedAccount => 'New to Hoppd? Create an account';

  @override
  String get signInWrongCredentials =>
      'That email address or password is wrong.';

  @override
  String get signInAdminOnly => 'This account works only in the Backoffice.';

  @override
  String get signUpTitle => 'Create your account';

  @override
  String get signUpEmailLabel => 'Email address';

  @override
  String get signUpPasswordLabel => 'Password';

  @override
  String get signUpPasswordRule => '8 to 64 characters';

  @override
  String get signUpPasswordTooShort => 'Use at least 8 characters.';

  @override
  String get signUpUsernameLabel => 'Username';

  @override
  String get signUpUsernameRule =>
      '5 to 20 characters: letters, numbers, _ and .';

  @override
  String get signUpUsernameFree => 'This username is available';

  @override
  String get signUpAdultLabel => 'I am 18 or older';

  @override
  String get signUpAdultNeeded =>
      'Confirm that you are 18 or older to create an account.';

  @override
  String get signUpSubmitButton => 'Create account';

  @override
  String get signUpPrivacyLink =>
      'See how Hoppd uses your data in the privacy policy.';

  @override
  String get signUpHaveAccount => 'Already have an account? Sign in';

  @override
  String get signUpEmailTaken =>
      'This address already has an account. Sign in.';

  @override
  String get signUpCaptchaButton => 'Confirm you are a person';

  @override
  String get signUpCaptchaPassed => 'Check passed';

  @override
  String get signOutTitle => 'Sign out';

  @override
  String get signOutMessage =>
      'Your ratings and collections stay in your account. All devices means every phone and browser, within an hour.';

  @override
  String get signOutThisDevice => 'Sign out of this device';

  @override
  String get signOutAllDevices => 'Sign out of all devices';

  @override
  String get signOutStay => 'Stay signed in';

  @override
  String get signOutOthersStay =>
      'This device is signed out. The others are still signed in.';

  @override
  String get signOutStillSignedIn => 'You are still signed in.';

  @override
  String get privacyPlaceholder => 'The privacy policy will be here.';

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
  String get beerTitle => 'Beer';

  @override
  String get beerLoading => 'Loading the beer';

  @override
  String get beerFailedTitle => 'The beer couldn\'t be loaded';

  @override
  String get beerFailedMessage => 'Check the connection, then try again.';

  @override
  String get beerNotAvailableTitle => 'This beer isn\'t available';

  @override
  String get beerNotAvailableMessage =>
      'The link may be wrong, or the beer may no longer be in Hoppd.';

  @override
  String get beerSearchBeers => 'Search beers';

  @override
  String get beerClose => 'Close';

  @override
  String get beerRate => 'Rate this beer';

  @override
  String get beerRateAgain => 'Rate again';

  @override
  String get beerAbv => 'ABV';

  @override
  String get beerIbu => 'IBU';

  @override
  String get beerCountry => 'Country';

  @override
  String get beerVessels => 'Vessels';

  @override
  String get beerTags => 'Tags';

  @override
  String beerBrewedWith(String brewery, String collaborators) {
    return '$brewery with $collaborators';
  }

  @override
  String get homeAllBeers => 'All beers';

  @override
  String homeBeerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beers',
      one: '1 beer',
    );
    return '$_temp0';
  }

  @override
  String get homeShowAsGrid => 'Show as grid';

  @override
  String get homeShowAsList => 'Show as list';

  @override
  String get homeLoading => 'Loading beers';

  @override
  String get homeEmptyTitle => 'No beers yet';

  @override
  String get homeEmptyMessage => 'There are no beers in the Catalog yet.';

  @override
  String get homeFailedTitle => 'The beers couldn\'t be loaded';

  @override
  String get homeFailedMessage => 'Check the connection, then try again.';

  @override
  String get homeLoadMoreFailed => 'More beers couldn\'t be loaded.';

  @override
  String get searchFieldLabel => 'Beer or brewery';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchBeforeTitle => 'Find a beer or a brewery';

  @override
  String get searchBeforeMessage => 'Type any part of its name.';

  @override
  String searchNothingTitle(String query) {
    return 'Nothing found for \"$query\"';
  }

  @override
  String get searchNothingMessage => 'Check the spelling.';

  @override
  String get searchAll => 'All';

  @override
  String searchBeers(int count) {
    return 'Beers ($count)';
  }

  @override
  String searchBreweries(int count) {
    return 'Breweries ($count)';
  }

  @override
  String get searchBreweriesHeading => 'Breweries';

  @override
  String get searchBeersHeading => 'Beers';

  @override
  String searchSeeAllBreweries(int count) {
    return 'See all $count breweries';
  }

  @override
  String searchBeerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beers',
      one: '1 beer',
    );
    return '$_temp0';
  }

  @override
  String get searchLoading => 'Searching';

  @override
  String get searchFailedTitle => 'The results couldn\'t be loaded';

  @override
  String get searchFailedMessage => 'Check the connection, then try again.';

  @override
  String get searchLoadMoreFailed => 'More results couldn\'t be loaded.';

  @override
  String get breweryPlaceholderTitle => 'Brewery';

  @override
  String get ratingAroma => 'Aroma';

  @override
  String get ratingTaste => 'Taste';

  @override
  String get ratingAftertaste => 'Aftertaste';

  @override
  String get ratingOverall => 'Overall';

  @override
  String get ratingNoScore => 'No score';

  @override
  String get ratingGiveAllThreeScores => 'Give all three scores';

  @override
  String ratingMissingScore(String name) {
    return 'Choose a score for $name';
  }

  @override
  String ratingOutOfFive(String name, String score) {
    return '$name, $score out of 5';
  }

  @override
  String ratingCounts(int ratingCount, int peopleCount) {
    String _temp0 = intl.Intl.pluralLogic(
      ratingCount,
      locale: localeName,
      other: '$ratingCount ratings',
      one: '$ratingCount rating',
    );
    String _temp1 = intl.Intl.pluralLogic(
      peopleCount,
      locale: localeName,
      other: '$peopleCount people',
      one: '$peopleCount person',
    );
    return '$_temp0 from $_temp1';
  }

  @override
  String get ratingNoRatingsYet => 'No ratings yet';

  @override
  String get ratingBeFirstToRate => 'Be the first to rate this beer.';

  @override
  String get ratingEdit => 'Edit';

  @override
  String get ratingNotSpecified => 'Not specified';

  @override
  String get beerRatings => 'Ratings';

  @override
  String get ratingHideVesselAverages => 'Hide averages by vessel';

  @override
  String get ratingShowVesselAverages => 'Show averages by vessel';

  @override
  String get ratingEveryone => 'Everyone';

  @override
  String get ratingYou => 'You';

  @override
  String get ratingAveragesLoading => 'Loading the ratings';

  @override
  String get ratingAveragesFailedTitle => 'The ratings couldn\'t be loaded';

  @override
  String get ratingAveragesFailedMessage =>
      'Check the connection, then try again.';

  @override
  String ratingOverallAverage(String score) {
    return 'Overall, $score';
  }

  @override
  String ratingNamedAverage(String name, String score) {
    return '$name, $score';
  }

  @override
  String ratingCardEveryone(String score) {
    return 'Everyone, $score';
  }

  @override
  String ratingCardYou(String score) {
    return 'You, $score';
  }

  @override
  String get rateBeerTitle => 'Rate a beer';

  @override
  String get rateBeerClose => 'Close';

  @override
  String get rateBeerTastedOn => 'Tasted on';

  @override
  String rateBeerToday(String date) {
    return 'Today, $date';
  }

  @override
  String get rateBeerVessel => 'Vessel';

  @override
  String get rateBeerOptional => 'Optional';

  @override
  String get rateBeerNoVessel => 'None';

  @override
  String get rateBeerVesselsLoading => 'Loading the vessels';

  @override
  String get rateBeerVesselsFailed => 'The vessels couldn\'t be loaded.';

  @override
  String get rateBeerSubmitButton => 'Save rating';

  @override
  String get rateBeerLeaveTitle => 'Leave without saving?';

  @override
  String get rateBeerLeaveMessage => 'Your scores will be lost.';

  @override
  String get rateBeerKeep => 'Keep rating';

  @override
  String get rateBeerLeave => 'Leave';

  @override
  String get rateBeerNotAvailableMessage =>
      'It may no longer be in Hoppd. Your rating wasn\'t saved.';
}
