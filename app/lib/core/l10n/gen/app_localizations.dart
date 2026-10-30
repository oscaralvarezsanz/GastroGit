import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('es'),
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'GastroGit'**
  String get appName;

  /// Application brand tagline
  ///
  /// In en, this message translates to:
  /// **'Version your recipes like code.'**
  String get appTagline;

  /// Explore navigation tab
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// My recipes navigation tab
  ///
  /// In en, this message translates to:
  /// **'My recipes'**
  String get navMyRecipes;

  /// Profile navigation tab
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// Retry button label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// Cancel button label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Continue button label
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// Save button label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Delete button label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// Copy button label
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// Copied confirmation feedback
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get actionCopied;

  /// Sign in action label
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get actionSignIn;

  /// Sign up action label
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get actionSignUp;

  /// Sign out action label
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get actionSignOut;

  /// Browse as guest action label
  ///
  /// In en, this message translates to:
  /// **'Browse as guest'**
  String get actionBrowseAsGuest;

  /// Validation error message
  ///
  /// In en, this message translates to:
  /// **'Please check the entered values.'**
  String get errorValidation;

  /// Unauthenticated error message
  ///
  /// In en, this message translates to:
  /// **'Please sign in to continue.'**
  String get errorUnauthenticated;

  /// Token compromised error message
  ///
  /// In en, this message translates to:
  /// **'Your session has expired or was used elsewhere. Please sign in again.'**
  String get errorTokenCompromised;

  /// Forbidden error message
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to access this resource.'**
  String get errorForbidden;

  /// Not found error message
  ///
  /// In en, this message translates to:
  /// **'The requested resource was not found.'**
  String get errorNotFound;

  /// Non fast-forward conflict error message
  ///
  /// In en, this message translates to:
  /// **'Branch cannot be updated because changes were pushed in the meantime.'**
  String get errorNonFastForward;

  /// Resource conflict error message
  ///
  /// In en, this message translates to:
  /// **'A conflict occurred with this resource.'**
  String get errorConflict;

  /// Rate limited error message
  ///
  /// In en, this message translates to:
  /// **'Rate limit exceeded. Please wait {seconds} seconds.'**
  String errorRateLimited(int seconds);

  /// Network connection error message
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Please check your network connection.'**
  String get errorNetwork;

  /// Generic unexpected error message
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get errorGeneric;

  /// Empty state message for my recipes
  ///
  /// In en, this message translates to:
  /// **'No recipes yet. Create your first recipe to get started.'**
  String get emptyMyRecipes;

  /// Empty state message for search results
  ///
  /// In en, this message translates to:
  /// **'No recipes match your search.'**
  String get emptySearch;

  /// Banner message when application is offline
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing cached recipes.'**
  String get offlineBanner;

  /// Grams unit symbol
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get unitG;

  /// Kilograms unit symbol
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// Milligrams unit symbol
  ///
  /// In en, this message translates to:
  /// **'mg'**
  String get unitMg;

  /// Milliliters unit symbol
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get unitMl;

  /// Centiliters unit symbol
  ///
  /// In en, this message translates to:
  /// **'cl'**
  String get unitCl;

  /// Deciliters unit symbol
  ///
  /// In en, this message translates to:
  /// **'dl'**
  String get unitDl;

  /// Liters unit symbol
  ///
  /// In en, this message translates to:
  /// **'l'**
  String get unitL;

  /// Teaspoons unit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 tsp} other{{count} tsp}}'**
  String unitTsp(num count);

  /// Tablespoons unit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 tbsp} other{{count} tbsp}}'**
  String unitTbsp(num count);

  /// Cups unit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 cup} other{{count} cups}}'**
  String unitCup(num count);

  /// Multiplication factor unit count
  ///
  /// In en, this message translates to:
  /// **'×{count}'**
  String unitTimes(num count);

  /// Piece unit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 pc} other{{count} pcs}}'**
  String unitPiece(num count);

  /// Cloves unit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 clove} other{{count} cloves}}'**
  String unitClove(num count);

  /// Slices unit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 slice} other{{count} slices}}'**
  String unitSlice(num count);

  /// Pinches unit
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 pinch} other{{count} pinches}}'**
  String unitPinch(num count);

  /// To taste unit
  ///
  /// In en, this message translates to:
  /// **'to taste'**
  String get unitToTaste;

  /// Accessibility label to reveal obscured password text
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Accessibility label to hide obscured password text
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Clear button action label
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// Loading state label
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// Back button action label
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// Label for anchor ingredient
  ///
  /// In en, this message translates to:
  /// **'Anchor ingredient'**
  String get labelAnchorIngredient;

  /// Label indicating an optional ingredient or field
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get labelOptional;

  /// Label indicating a default branch
  ///
  /// In en, this message translates to:
  /// **'default'**
  String get labelDefault;

  /// Fallback label when a recipe author is deleted
  ///
  /// In en, this message translates to:
  /// **'Deleted chef'**
  String get deletedChef;

  /// Badge label for public recipes
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get visibilityPublic;

  /// Badge label for private recipes
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get visibilityPrivate;

  /// Relative time indicator for less than one minute ago
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get relativeTimeJustNow;

  /// Relative time indicator in minutes
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String relativeTimeMinutesAgo(int minutes);

  /// Relative time indicator in hours
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, one{1 h ago} other{{hours} h ago}}'**
  String relativeTimeHoursAgo(int hours);

  /// Relative time indicator for yesterday
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get relativeTimeYesterday;

  /// Seconds unit symbol
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get unitSeconds;

  /// Minutes unit symbol
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get unitMinutes;

  /// Hours unit symbol
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get unitHours;

  /// Accessibility hint for copyable text
  ///
  /// In en, this message translates to:
  /// **'double tap to copy'**
  String get semanticsDoubleTapToCopy;

  /// Accessibility announcement for commit hash characters
  ///
  /// In en, this message translates to:
  /// **'commit {spacedHash}'**
  String semanticsCommitHash(String spacedHash);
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
