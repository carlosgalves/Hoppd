import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hoppd'**
  String get appTitle;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @missingSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hoppd can\'t start'**
  String get missingSettingsTitle;

  /// No description provided for @missingSettingsMessage.
  ///
  /// In en, this message translates to:
  /// **'The setting {name} is missing.'**
  String missingSettingsMessage(String name);

  /// No description provided for @unexpectedErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Hoppd ran into a problem'**
  String get unexpectedErrorTitle;

  /// No description provided for @unexpectedErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Try again. If it keeps happening, report it with this reference:'**
  String get unexpectedErrorMessage;

  /// No description provided for @failureNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again.'**
  String get failureNoConnection;

  /// No description provided for @failureSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign in, then return to where you were.'**
  String get failureSignedOut;

  /// No description provided for @failureNotFound.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t available.'**
  String get failureNotFound;

  /// No description provided for @failureChanged.
  ///
  /// In en, this message translates to:
  /// **'Someone else changed this. Look at the new version before choosing again.'**
  String get failureChanged;

  /// No description provided for @failureBreaksRule.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be saved.'**
  String get failureBreaksRule;

  /// No description provided for @failureUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That username is taken.'**
  String get failureUsernameTaken;

  /// No description provided for @failureEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'That email address is taken.'**
  String get failureEmailTaken;

  /// No description provided for @failureUsernameNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'That username isn\'t allowed.'**
  String get failureUsernameNotAllowed;

  /// No description provided for @failurePasswordNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'That password isn\'t allowed.'**
  String get failurePasswordNotAllowed;

  /// No description provided for @failureNotAdult.
  ///
  /// In en, this message translates to:
  /// **'You need to be 18 or older.'**
  String get failureNotAdult;

  /// No description provided for @failureCaptchaFailed.
  ///
  /// In en, this message translates to:
  /// **'The check that you are a person failed. Try again.'**
  String get failureCaptchaFailed;

  /// No description provided for @failureInvalidBarcode.
  ///
  /// In en, this message translates to:
  /// **'That barcode isn\'t valid.'**
  String get failureInvalidBarcode;

  /// No description provided for @failureScoreNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Give each score from 0.5 to 5, in half steps.'**
  String get failureScoreNotAllowed;

  /// No description provided for @failureTastedOnInFuture.
  ///
  /// In en, this message translates to:
  /// **'Choose today or an earlier day.'**
  String get failureTastedOnInFuture;

  /// No description provided for @failureVesselNotFound.
  ///
  /// In en, this message translates to:
  /// **'That vessel is no longer in Hoppd. Choose another, or none.'**
  String get failureVesselNotFound;

  /// No description provided for @failureLimitReached.
  ///
  /// In en, this message translates to:
  /// **'The limit is reached.'**
  String get failureLimitReached;

  /// No description provided for @failureTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get failureTooManyAttempts;

  /// No description provided for @failureAllowanceUsed.
  ///
  /// In en, this message translates to:
  /// **'The allowance is used up.'**
  String get failureAllowanceUsed;

  /// No description provided for @failureOutsideServiceFailed.
  ///
  /// In en, this message translates to:
  /// **'This part isn\'t available. The rest of Hoppd keeps working.'**
  String get failureOutsideServiceFailed;

  /// No description provided for @failureTemporarilyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This is temporarily unavailable.'**
  String get failureTemporarilyUnavailable;

  /// No description provided for @failureUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Hoppd ran into a problem.'**
  String get failureUnexpected;

  /// No description provided for @commonShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get commonShowPassword;

  /// No description provided for @commonHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get commonHidePassword;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get signInEmailLabel;

  /// No description provided for @signInPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get signInPasswordLabel;

  /// No description provided for @signInSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInSubmitButton;

  /// No description provided for @signInNeedAccount.
  ///
  /// In en, this message translates to:
  /// **'New to Hoppd? Create an account'**
  String get signInNeedAccount;

  /// No description provided for @signInWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'That email address or password is wrong.'**
  String get signInWrongCredentials;

  /// No description provided for @signInAdminOnly.
  ///
  /// In en, this message translates to:
  /// **'This account works only in the Backoffice.'**
  String get signInAdminOnly;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signUpTitle;

  /// No description provided for @signUpEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get signUpEmailLabel;

  /// No description provided for @signUpPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get signUpPasswordLabel;

  /// No description provided for @signUpPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'8 to 64 characters'**
  String get signUpPasswordRule;

  /// No description provided for @signUpPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get signUpPasswordTooShort;

  /// No description provided for @signUpUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get signUpUsernameLabel;

  /// No description provided for @signUpUsernameRule.
  ///
  /// In en, this message translates to:
  /// **'5 to 20 characters: letters, numbers, _ and .'**
  String get signUpUsernameRule;

  /// No description provided for @signUpUsernameFree.
  ///
  /// In en, this message translates to:
  /// **'This username is available'**
  String get signUpUsernameFree;

  /// No description provided for @signUpAdultLabel.
  ///
  /// In en, this message translates to:
  /// **'I am 18 or older'**
  String get signUpAdultLabel;

  /// No description provided for @signUpAdultNeeded.
  ///
  /// In en, this message translates to:
  /// **'Confirm that you are 18 or older to create an account.'**
  String get signUpAdultNeeded;

  /// No description provided for @signUpSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpSubmitButton;

  /// No description provided for @signUpPrivacyLink.
  ///
  /// In en, this message translates to:
  /// **'See how Hoppd uses your data in the privacy policy.'**
  String get signUpPrivacyLink;

  /// No description provided for @signUpHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get signUpHaveAccount;

  /// No description provided for @signUpEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This address already has an account. Sign in.'**
  String get signUpEmailTaken;

  /// No description provided for @signUpCaptchaButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm you are a person'**
  String get signUpCaptchaButton;

  /// No description provided for @signUpCaptchaPassed.
  ///
  /// In en, this message translates to:
  /// **'Check passed'**
  String get signUpCaptchaPassed;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutTitle;

  /// No description provided for @signOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Your ratings and collections stay in your account. All devices means every phone and browser, within an hour.'**
  String get signOutMessage;

  /// No description provided for @signOutThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this device'**
  String get signOutThisDevice;

  /// No description provided for @signOutAllDevices.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all devices'**
  String get signOutAllDevices;

  /// No description provided for @signOutStay.
  ///
  /// In en, this message translates to:
  /// **'Stay signed in'**
  String get signOutStay;

  /// No description provided for @signOutOthersStay.
  ///
  /// In en, this message translates to:
  /// **'This device is signed out. The others are still signed in.'**
  String get signOutOthersStay;

  /// No description provided for @signOutStillSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You are still signed in.'**
  String get signOutStillSignedIn;

  /// No description provided for @privacyPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'The privacy policy will be here.'**
  String get privacyPlaceholder;

  /// No description provided for @navigationHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navigationHome;

  /// No description provided for @navigationSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navigationSearch;

  /// No description provided for @navigationShelves.
  ///
  /// In en, this message translates to:
  /// **'Shelves'**
  String get navigationShelves;

  /// No description provided for @navigationProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navigationProfile;

  /// No description provided for @navigationAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get navigationAdd;

  /// No description provided for @addMenuRateBeer.
  ///
  /// In en, this message translates to:
  /// **'Rate a beer'**
  String get addMenuRateBeer;

  /// No description provided for @addMenuAddBeer.
  ///
  /// In en, this message translates to:
  /// **'Add a missing beer'**
  String get addMenuAddBeer;

  /// No description provided for @addMenuScanBeer.
  ///
  /// In en, this message translates to:
  /// **'Scan a beer'**
  String get addMenuScanBeer;

  /// No description provided for @beerTitle.
  ///
  /// In en, this message translates to:
  /// **'Beer'**
  String get beerTitle;

  /// No description provided for @beerLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the beer'**
  String get beerLoading;

  /// No description provided for @beerFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The beer couldn\'t be loaded'**
  String get beerFailedTitle;

  /// No description provided for @beerFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the connection, then try again.'**
  String get beerFailedMessage;

  /// No description provided for @beerNotAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'This beer isn\'t available'**
  String get beerNotAvailableTitle;

  /// No description provided for @beerNotAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'The link may be wrong, or the beer may no longer be in Hoppd.'**
  String get beerNotAvailableMessage;

  /// No description provided for @beerSearchBeers.
  ///
  /// In en, this message translates to:
  /// **'Search beers'**
  String get beerSearchBeers;

  /// No description provided for @beerClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get beerClose;

  /// No description provided for @beerRate.
  ///
  /// In en, this message translates to:
  /// **'Rate this beer'**
  String get beerRate;

  /// No description provided for @beerRateAgain.
  ///
  /// In en, this message translates to:
  /// **'Rate again'**
  String get beerRateAgain;

  /// No description provided for @beerAbv.
  ///
  /// In en, this message translates to:
  /// **'ABV'**
  String get beerAbv;

  /// No description provided for @beerIbu.
  ///
  /// In en, this message translates to:
  /// **'IBU'**
  String get beerIbu;

  /// No description provided for @beerCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get beerCountry;

  /// No description provided for @beerVessels.
  ///
  /// In en, this message translates to:
  /// **'Vessels'**
  String get beerVessels;

  /// No description provided for @beerTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get beerTags;

  /// No description provided for @beerBrewedWith.
  ///
  /// In en, this message translates to:
  /// **'{brewery} with {collaborators}'**
  String beerBrewedWith(String brewery, String collaborators);

  /// No description provided for @homeAllBeers.
  ///
  /// In en, this message translates to:
  /// **'All beers'**
  String get homeAllBeers;

  /// No description provided for @homeBeerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 beer} other{{count} beers}}'**
  String homeBeerCount(int count);

  /// No description provided for @homeShowAsGrid.
  ///
  /// In en, this message translates to:
  /// **'Show as grid'**
  String get homeShowAsGrid;

  /// No description provided for @homeShowAsList.
  ///
  /// In en, this message translates to:
  /// **'Show as list'**
  String get homeShowAsList;

  /// No description provided for @homeLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading beers'**
  String get homeLoading;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No beers yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'There are no beers in the Catalog yet.'**
  String get homeEmptyMessage;

  /// No description provided for @homeFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The beers couldn\'t be loaded'**
  String get homeFailedTitle;

  /// No description provided for @homeFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the connection, then try again.'**
  String get homeFailedMessage;

  /// No description provided for @homeLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'More beers couldn\'t be loaded.'**
  String get homeLoadMoreFailed;

  /// No description provided for @searchFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Beer or brewery'**
  String get searchFieldLabel;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @searchBeforeTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a beer or a brewery'**
  String get searchBeforeTitle;

  /// No description provided for @searchBeforeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type any part of its name.'**
  String get searchBeforeMessage;

  /// No description provided for @searchNothingTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for \"{query}\"'**
  String searchNothingTitle(String query);

  /// No description provided for @searchNothingMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling.'**
  String get searchNothingMessage;

  /// No description provided for @searchAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchAll;

  /// No description provided for @searchBeers.
  ///
  /// In en, this message translates to:
  /// **'Beers ({count})'**
  String searchBeers(int count);

  /// No description provided for @searchBreweries.
  ///
  /// In en, this message translates to:
  /// **'Breweries ({count})'**
  String searchBreweries(int count);

  /// No description provided for @searchBreweriesHeading.
  ///
  /// In en, this message translates to:
  /// **'Breweries'**
  String get searchBreweriesHeading;

  /// No description provided for @searchBeersHeading.
  ///
  /// In en, this message translates to:
  /// **'Beers'**
  String get searchBeersHeading;

  /// No description provided for @searchSeeAllBreweries.
  ///
  /// In en, this message translates to:
  /// **'See all {count} breweries'**
  String searchSeeAllBreweries(int count);

  /// No description provided for @searchBeerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 beer} other{{count} beers}}'**
  String searchBeerCount(int count);

  /// No description provided for @searchLoading.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get searchLoading;

  /// No description provided for @searchFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The results couldn\'t be loaded'**
  String get searchFailedTitle;

  /// No description provided for @searchFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the connection, then try again.'**
  String get searchFailedMessage;

  /// No description provided for @searchLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'More results couldn\'t be loaded.'**
  String get searchLoadMoreFailed;

  /// No description provided for @breweryPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Brewery'**
  String get breweryPlaceholderTitle;

  /// No description provided for @ratingAroma.
  ///
  /// In en, this message translates to:
  /// **'Aroma'**
  String get ratingAroma;

  /// No description provided for @ratingTaste.
  ///
  /// In en, this message translates to:
  /// **'Taste'**
  String get ratingTaste;

  /// No description provided for @ratingAftertaste.
  ///
  /// In en, this message translates to:
  /// **'Aftertaste'**
  String get ratingAftertaste;

  /// No description provided for @ratingOverall.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get ratingOverall;

  /// No description provided for @ratingNoScore.
  ///
  /// In en, this message translates to:
  /// **'No score'**
  String get ratingNoScore;

  /// No description provided for @ratingGiveAllThreeScores.
  ///
  /// In en, this message translates to:
  /// **'Give all three scores'**
  String get ratingGiveAllThreeScores;

  /// No description provided for @ratingMissingScore.
  ///
  /// In en, this message translates to:
  /// **'Choose a score for {name}'**
  String ratingMissingScore(String name);

  /// No description provided for @ratingOutOfFive.
  ///
  /// In en, this message translates to:
  /// **'{name}, {score} out of 5'**
  String ratingOutOfFive(String name, String score);

  /// No description provided for @ratingCounts.
  ///
  /// In en, this message translates to:
  /// **'{ratingCount, plural, one{{ratingCount} rating} other{{ratingCount} ratings}} from {peopleCount, plural, one{{peopleCount} person} other{{peopleCount} people}}'**
  String ratingCounts(int ratingCount, int peopleCount);

  /// No description provided for @ratingNoRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get ratingNoRatingsYet;

  /// No description provided for @ratingBeFirstToRate.
  ///
  /// In en, this message translates to:
  /// **'Be the first to rate this beer.'**
  String get ratingBeFirstToRate;

  /// No description provided for @ratingEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get ratingEdit;

  /// No description provided for @ratingNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get ratingNotSpecified;

  /// No description provided for @beerRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get beerRatings;

  /// No description provided for @ratingHideVesselAverages.
  ///
  /// In en, this message translates to:
  /// **'Hide averages by vessel'**
  String get ratingHideVesselAverages;

  /// No description provided for @ratingShowVesselAverages.
  ///
  /// In en, this message translates to:
  /// **'Show averages by vessel'**
  String get ratingShowVesselAverages;

  /// No description provided for @ratingEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get ratingEveryone;

  /// No description provided for @ratingYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get ratingYou;

  /// No description provided for @ratingAveragesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the ratings'**
  String get ratingAveragesLoading;

  /// No description provided for @ratingAveragesFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The ratings couldn\'t be loaded'**
  String get ratingAveragesFailedTitle;

  /// No description provided for @ratingAveragesFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Check the connection, then try again.'**
  String get ratingAveragesFailedMessage;

  /// No description provided for @ratingOverallAverage.
  ///
  /// In en, this message translates to:
  /// **'Overall, {score}'**
  String ratingOverallAverage(String score);

  /// No description provided for @ratingNamedAverage.
  ///
  /// In en, this message translates to:
  /// **'{name}, {score}'**
  String ratingNamedAverage(String name, String score);

  /// No description provided for @ratingCardEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone, {score}'**
  String ratingCardEveryone(String score);

  /// No description provided for @ratingCardYou.
  ///
  /// In en, this message translates to:
  /// **'You, {score}'**
  String ratingCardYou(String score);

  /// No description provided for @rateBeerTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate a beer'**
  String get rateBeerTitle;

  /// No description provided for @rateBeerClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get rateBeerClose;

  /// No description provided for @rateBeerTastedOn.
  ///
  /// In en, this message translates to:
  /// **'Tasted on'**
  String get rateBeerTastedOn;

  /// No description provided for @rateBeerToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String rateBeerToday(String date);

  /// No description provided for @rateBeerVessel.
  ///
  /// In en, this message translates to:
  /// **'Vessel'**
  String get rateBeerVessel;

  /// No description provided for @rateBeerOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get rateBeerOptional;

  /// No description provided for @rateBeerNoVessel.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get rateBeerNoVessel;

  /// No description provided for @rateBeerVesselsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the vessels'**
  String get rateBeerVesselsLoading;

  /// No description provided for @rateBeerVesselsFailed.
  ///
  /// In en, this message translates to:
  /// **'The vessels couldn\'t be loaded.'**
  String get rateBeerVesselsFailed;

  /// No description provided for @rateBeerSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Save rating'**
  String get rateBeerSubmitButton;

  /// No description provided for @rateBeerLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get rateBeerLeaveTitle;

  /// No description provided for @rateBeerLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'Your scores will be lost.'**
  String get rateBeerLeaveMessage;

  /// No description provided for @rateBeerKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep rating'**
  String get rateBeerKeep;

  /// No description provided for @rateBeerLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get rateBeerLeave;

  /// No description provided for @rateBeerNotAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'It may no longer be in Hoppd. Your rating wasn\'t saved.'**
  String get rateBeerNotAvailableMessage;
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
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
