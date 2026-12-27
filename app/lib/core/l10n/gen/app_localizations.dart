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

  /// Media quota exceeded error message
  ///
  /// In en, this message translates to:
  /// **'Media storage limit reached. Delete an existing photo to upload a new one.'**
  String get errorMediaQuotaExceeded;

  /// Invalid media content error message
  ///
  /// In en, this message translates to:
  /// **'This image file is not supported or could not be processed.'**
  String get errorInvalidMedia;

  /// Media storage unavailable error message
  ///
  /// In en, this message translates to:
  /// **'Photo uploads are temporarily unavailable. Please try again later.'**
  String get errorMediaUnavailable;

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

  /// Welcome screen title
  ///
  /// In en, this message translates to:
  /// **'GastroGit'**
  String get authWelcomeTitle;

  /// Welcome screen pitch
  ///
  /// In en, this message translates to:
  /// **'Version your recipes like code.'**
  String get authWelcomePitch;

  /// Create account button label
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// Sign in button label
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInCTA;

  /// Browse as guest button label
  ///
  /// In en, this message translates to:
  /// **'Browse as guest'**
  String get authBrowseAsGuest;

  /// Privacy policy link label
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authPrivacyPolicy;

  /// Terms of service link label
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get authTermsOfService;

  /// Sign in screen title
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInTitle;

  /// Sign in screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Welcome back, chef.'**
  String get authSignInSubtitle;

  /// Prompt for users without an account
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// Link to sign up screen
  ///
  /// In en, this message translates to:
  /// **'Create one'**
  String get authSignUpLink;

  /// Error banner message when credentials do not match
  ///
  /// In en, this message translates to:
  /// **'Incorrect handle or password.'**
  String get errorInvalidCredentials;

  /// Rate limited countdown message
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait {seconds}s.'**
  String errorRateLimitedCountdown(int seconds);

  /// Sign up screen title
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSignUpTitle;

  /// Sign up screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Join the decentralized culinary network.'**
  String get authSignUpSubtitle;

  /// Prompt for users who already have an account
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// Link to sign in screen
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInLink;

  /// Chef handle field label
  ///
  /// In en, this message translates to:
  /// **'Handle'**
  String get authHandleLabel;

  /// Chef handle field hint
  ///
  /// In en, this message translates to:
  /// **'chef-handle'**
  String get authHandleHint;

  /// Chef handle field helper text
  ///
  /// In en, this message translates to:
  /// **'3–30 lowercase letters, numbers or hyphens'**
  String get authHandleHelper;

  /// Display name field label
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get authDisplayNameLabel;

  /// Display name field hint
  ///
  /// In en, this message translates to:
  /// **'Chef Mario'**
  String get authDisplayNameHint;

  /// Display name field helper text
  ///
  /// In en, this message translates to:
  /// **'How you appear to others (optional)'**
  String get authDisplayNameHelper;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// Password field helper text
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authPasswordHelper;

  /// Error message when chosen handle already exists
  ///
  /// In en, this message translates to:
  /// **'That handle is already taken'**
  String get errorHandleTaken;

  /// Guest auth sheet title
  ///
  /// In en, this message translates to:
  /// **'Account required'**
  String get requireAuthTitle;

  /// Guest auth sheet pitch
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account to unlock forks, branches, and versioned recipes.'**
  String get requireAuthPitch;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings appearance section header
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// System theme option
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsThemeSystem;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// Settings language section header
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// System language option
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLangSystem;

  /// English language option
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLangEn;

  /// Spanish language option
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get settingsLangEs;

  /// Settings about and legal section header
  ///
  /// In en, this message translates to:
  /// **'About & Legal'**
  String get settingsAboutLegal;

  /// Open source licenses option
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsLicenses;

  /// Application version label
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsAppVersion;

  /// Settings account section header
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// Sign out button label
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// Sign out confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get settingsSignOutConfirmTitle;

  /// Sign out confirmation dialog message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out of GastroGit?'**
  String get settingsSignOutConfirmMessage;

  /// Delete account row label
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// Settings guest status label
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get settingsGuestNotSignedIn;

  /// Settings guest sign-in prompt
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your chef profile and recipes.'**
  String get settingsGuestSignInPrompt;

  /// Delete account screen title
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccountTitle;

  /// Delete account warning banner
  ///
  /// In en, this message translates to:
  /// **'This action is permanent and cannot be undone.'**
  String get settingsDeleteAccountWarning;

  /// Delete account consequence 1
  ///
  /// In en, this message translates to:
  /// **'Your account profile and login credentials will be permanently erased.'**
  String get settingsDeleteAccountConsequence1;

  /// Delete account consequence 2
  ///
  /// In en, this message translates to:
  /// **'All recipes, branches, and commits you created will be deleted.'**
  String get settingsDeleteAccountConsequence2;

  /// Delete account consequence 3
  ///
  /// In en, this message translates to:
  /// **'Any commits you contributed to other chefs\' recipes will be anonymized as \'Deleted chef\'.'**
  String get settingsDeleteAccountConsequence3;

  /// Delete account consequence 4
  ///
  /// In en, this message translates to:
  /// **'All active sessions will be terminated immediately.'**
  String get settingsDeleteAccountConsequence4;

  /// Instruction for confirming account deletion with handle
  ///
  /// In en, this message translates to:
  /// **'Type @{handle} to confirm'**
  String settingsDeleteAccountTypeInstruction(String handle);

  /// Destructive delete account button label
  ///
  /// In en, this message translates to:
  /// **'Permanently delete account'**
  String get settingsDeleteAccountConfirmButton;

  /// Confirmation snackbar when account is deleted
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get settingsAccountDeletedSuccess;

  /// Spelled out grams unit for accessibility
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} gram} other{{count} grams}}'**
  String unitGramSpelled(num count);

  /// Spelled out kilograms unit for accessibility
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} kilogram} other{{count} kilograms}}'**
  String unitKilogramSpelled(num count);

  /// Spelled out milligrams unit for accessibility
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} milligram} other{{count} milligrams}}'**
  String unitMilligramSpelled(num count);

  /// Spelled out milliliters unit for accessibility
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} milliliter} other{{count} milliliters}}'**
  String unitMilliliterSpelled(num count);

  /// Spelled out centiliters unit for accessibility
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} centiliter} other{{count} centiliters}}'**
  String unitCentiliterSpelled(num count);

  /// Spelled out deciliters unit for accessibility
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} deciliter} other{{count} deciliters}}'**
  String unitDeciliterSpelled(num count);

  /// Spelled out liters unit for accessibility
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} liter} other{{count} liters}}'**
  String unitLiterSpelled(num count);

  /// Spelled out teaspoons unit for accessibility
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} teaspoon} other{{count} teaspoons}}'**
  String unitTeaspoonSpelled(num count);

  /// Spelled out tablespoons unit for accessibility
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} tablespoon} other{{count} tablespoons}}'**
  String unitTablespoonSpelled(num count);

  /// Spelled out piece unit for accessibility
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} piece} other{{count} pieces}}'**
  String unitPieceSpelled(num count);

  /// Accessibility label for step number
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String semanticsStepNumber(int number);

  /// Hint text for Explore search input
  ///
  /// In en, this message translates to:
  /// **'Search recipes, dishes or @chefs…'**
  String get exploreSearchHint;

  /// Title when search query yields 0 recipes
  ///
  /// In en, this message translates to:
  /// **'No matching dishes'**
  String get emptySearchTitle;

  /// Title when Explore feed is completely empty
  ///
  /// In en, this message translates to:
  /// **'No recipes found'**
  String get exploreEmptyTitle;

  /// Message when Explore feed is completely empty
  ///
  /// In en, this message translates to:
  /// **'Check back later or try adjusting your search.'**
  String get exploreEmptyMessage;

  /// Title when authenticated chef has no recipes
  ///
  /// In en, this message translates to:
  /// **'No recipes yet'**
  String get emptyMyRecipesTitle;

  /// Label for new recipe action button
  ///
  /// In en, this message translates to:
  /// **'New recipe'**
  String get actionNewRecipe;

  /// Filter chip label for all recipes
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// Filter chip label for public recipes
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get filterPublic;

  /// Filter chip label for private recipes
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get filterPrivate;

  /// Error message when loading next page fails
  ///
  /// In en, this message translates to:
  /// **'Failed to load more recipes'**
  String get loadMoreError;

  /// Retry label for compact error state
  ///
  /// In en, this message translates to:
  /// **'Tap to retry'**
  String get loadMoreRetry;

  /// Label for editing recipe or creating new iteration
  ///
  /// In en, this message translates to:
  /// **'Edit Dish'**
  String get actionEditDish;

  /// Button to view commit history timeline
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get actionTimelineHistory;

  /// Button to start a new branch variant from this commit
  ///
  /// In en, this message translates to:
  /// **'Start a Variant'**
  String get actionStartVariant;

  /// Action to toggle recipe visibility to public
  ///
  /// In en, this message translates to:
  /// **'Make Public'**
  String get actionMakePublic;

  /// Action to toggle recipe visibility to private
  ///
  /// In en, this message translates to:
  /// **'Make Private'**
  String get actionMakePrivate;

  /// Action to delete recipe
  ///
  /// In en, this message translates to:
  /// **'Delete recipe'**
  String get actionDeleteRecipe;

  /// Confirmation title for recipe deletion
  ///
  /// In en, this message translates to:
  /// **'Delete this recipe?'**
  String get deleteRecipeDialogTitle;

  /// Confirmation message for recipe deletion
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. All variants and commits will be deleted permanently.'**
  String get deleteRecipeDialogMessage;

  /// Feedback message after recipe is deleted
  ///
  /// In en, this message translates to:
  /// **'Recipe deleted'**
  String get recipeDeletedMessage;

  /// Feedback message after recipe visibility is toggled
  ///
  /// In en, this message translates to:
  /// **'Recipe visibility updated'**
  String get recipeVisibilityUpdated;

  /// Badge showing current scale multiplier preview
  ///
  /// In en, this message translates to:
  /// **'Scaled preview ({multiplier}×)'**
  String scaledPreviewBadge(String multiplier);

  /// Button to reset display scaling to original 1x
  ///
  /// In en, this message translates to:
  /// **'Reset to 1×'**
  String get actionResetScaling;

  /// Toggle chip label for Baker's percentages
  ///
  /// In en, this message translates to:
  /// **'Baker\'s %'**
  String get labelBakersPercentage;

  /// Badge indicating anchor ingredient at 100%
  ///
  /// In en, this message translates to:
  /// **'Anchor (100%)'**
  String get labelBakersAnchor;

  /// Formatted servings count
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 serving} other{{count} servings}}'**
  String labelServingsCount(int count);

  /// Formatted prep time in minutes
  ///
  /// In en, this message translates to:
  /// **'Prep: {minutes}m'**
  String labelPrepTime(int minutes);

  /// Formatted cook time in minutes
  ///
  /// In en, this message translates to:
  /// **'Cook: {minutes}m'**
  String labelCookTime(int minutes);

  /// Formatted total time in minutes
  ///
  /// In en, this message translates to:
  /// **'Total: {minutes}m'**
  String labelTotalTime(int minutes);

  /// Formatted difficulty label
  ///
  /// In en, this message translates to:
  /// **'Difficulty: {difficulty}'**
  String labelDifficulty(String difficulty);

  /// Header for chef's notes/headnote
  ///
  /// In en, this message translates to:
  /// **'Chef\'s Notes'**
  String get labelChefHeadnote;

  /// Header for commit tasting note callout
  ///
  /// In en, this message translates to:
  /// **'Chef\'s Tasting Note'**
  String get labelTastingNoteTitle;

  /// Headline for commit changes summary
  ///
  /// In en, this message translates to:
  /// **'What changed?'**
  String get labelWhatChangedTitle;

  /// Title for recipe ingredients section
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get sectionIngredients;

  /// Title for recipe cooking steps / method section
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get sectionMethod;

  /// Title for ingredient shifts section in visual diff
  ///
  /// In en, this message translates to:
  /// **'Ingredient Shifts'**
  String get sectionIngredientShifts;

  /// Title for technique deltas section in visual diff
  ///
  /// In en, this message translates to:
  /// **'Technique Deltas'**
  String get sectionTechniqueDeltas;

  /// Title for metadata deltas section in visual diff
  ///
  /// In en, this message translates to:
  /// **'Recipe Details'**
  String get sectionMetadataDeltas;

  /// Subtitle tag for default branch
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get labelOriginalVariant;

  /// Title for the variant switcher sheet
  ///
  /// In en, this message translates to:
  /// **'Recipe Variants'**
  String get recipeVariantsTitle;

  /// Subtitle explaining recipe variants
  ///
  /// In en, this message translates to:
  /// **'Each variant is an independent version of the dish (a Git branch) where you can tweak ingredients or steps without altering the others.'**
  String get recipeVariantsSubtitle;

  /// Prefix label on the active variant selector pill
  ///
  /// In en, this message translates to:
  /// **'Variant: {name}'**
  String variantSelectorPrefix(String name);

  /// Description for the default branch in the variant switcher
  ///
  /// In en, this message translates to:
  /// **'Main base version of this recipe'**
  String get labelBaseRecipeDescription;

  /// Human explanation of branching in CreateVariantSheet
  ///
  /// In en, this message translates to:
  /// **'Starting from {variantName} ({branch} · #{hash}). You can test changes to ingredients or steps without altering the original recipe.'**
  String createVariantBranchingExplanation(
    String variantName,
    String branch,
    String hash,
  );

  /// Label before the monospace branch ID preview
  ///
  /// In en, this message translates to:
  /// **'Git branch to create:'**
  String get createVariantGitPreviewLabel;

  /// Banner text in RecipeEditorScreen showing which variant is being edited
  ///
  /// In en, this message translates to:
  /// **'Editing variant: {name}'**
  String recipeEditorEditingVariantBanner(String name);

  /// Subtitle tag for non-default variant branches
  ///
  /// In en, this message translates to:
  /// **'Experimental variant'**
  String get labelExperimentalVariant;

  /// Button to create a new recipe variant
  ///
  /// In en, this message translates to:
  /// **'Start a new Variant'**
  String get actionStartNewVariant;

  /// Accessibility label for variant deletion button
  ///
  /// In en, this message translates to:
  /// **'Delete variant {name}'**
  String deleteVariantLabel(String name);

  /// Title for variant deletion confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Delete variant?'**
  String get deleteVariantDialogTitle;

  /// Message for variant deletion confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete variant \"{name}\"? This action cannot be undone.'**
  String deleteVariantDialogMessage(String name);

  /// Confirm button label in variant deletion dialog
  ///
  /// In en, this message translates to:
  /// **'Delete variant'**
  String get deleteVariantConfirmButton;

  /// Title for create variant sheet
  ///
  /// In en, this message translates to:
  /// **'Start a new Variant'**
  String get createVariantTitle;

  /// Label indicating source commit and branch
  ///
  /// In en, this message translates to:
  /// **'Branching from iteration {hash} ({branch})'**
  String createVariantBranchingFrom(String hash, String branch);

  /// Prompt for experiment description
  ///
  /// In en, this message translates to:
  /// **'What are you experimenting with?'**
  String get createVariantExperimentPrompt;

  /// Hint text for experiment input
  ///
  /// In en, this message translates to:
  /// **'e.g. More black pepper'**
  String get createVariantExperimentHint;

  /// Label for monospace branch ID
  ///
  /// In en, this message translates to:
  /// **'Branch ID'**
  String get createVariantBranchIdLabel;

  /// Action to toggle custom branch ID input
  ///
  /// In en, this message translates to:
  /// **'Edit branch ID'**
  String get createVariantEditId;

  /// Submit button label to create branch variant
  ///
  /// In en, this message translates to:
  /// **'Create Variant'**
  String get createVariantSubmitButton;

  /// Snackbar message upon successful variant creation
  ///
  /// In en, this message translates to:
  /// **'Variant \"{name}\" created'**
  String createVariantSuccessMessage(String name);

  /// Inline error for duplicate branch name
  ///
  /// In en, this message translates to:
  /// **'A variant with this name already exists'**
  String get createVariantConflictError;

  /// Snackbar message upon successful variant deletion
  ///
  /// In en, this message translates to:
  /// **'Variant \"{name}\" deleted'**
  String deleteVariantSuccessMessage(String name);

  /// Quick culinary preset chip for spicier variant
  ///
  /// In en, this message translates to:
  /// **'🌶 Spicier'**
  String get presetSpicier;

  /// Quick culinary preset chip for plant-based variant
  ///
  /// In en, this message translates to:
  /// **'🌱 Plant-based'**
  String get presetPlantBased;

  /// Quick culinary preset chip for quick weeknight variant
  ///
  /// In en, this message translates to:
  /// **'⚡ Quick weeknight'**
  String get presetQuickWeeknight;

  /// Quick culinary preset chip for extra rich variant
  ///
  /// In en, this message translates to:
  /// **'🧀 Extra rich'**
  String get presetExtraRich;

  /// Quick culinary preset chip for less salt / milder variant
  ///
  /// In en, this message translates to:
  /// **'🧂 Less salt / mild'**
  String get presetMilder;

  /// Validation error when branch name is empty
  ///
  /// In en, this message translates to:
  /// **'Branch name cannot be empty'**
  String get validationBranchEmpty;

  /// Validation error when branch name exceeds 50 characters
  ///
  /// In en, this message translates to:
  /// **'Branch name must not exceed 50 characters'**
  String get validationBranchTooLong;

  /// Validation error when branch name is reserved HEAD
  ///
  /// In en, this message translates to:
  /// **'Branch name cannot be \'HEAD\''**
  String get validationBranchReservedHead;

  /// Validation error when branch name format is invalid
  ///
  /// In en, this message translates to:
  /// **'Invalid branch format. Use lowercase alphanumeric and hyphens.'**
  String get validationBranchInvalidFormat;

  /// App bar title for creating a new recipe
  ///
  /// In en, this message translates to:
  /// **'New Recipe'**
  String get recipeEditorNewTitle;

  /// App bar title for editing an existing recipe
  ///
  /// In en, this message translates to:
  /// **'Edit Recipe'**
  String get recipeEditorEditTitle;

  /// Field label for recipe name
  ///
  /// In en, this message translates to:
  /// **'Recipe Name'**
  String get recipeEditorNameLabel;

  /// Field hint for recipe name
  ///
  /// In en, this message translates to:
  /// **'e.g. Traditional Carbonara'**
  String get recipeEditorNameHint;

  /// Field label for recipe description
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get recipeEditorDescLabel;

  /// Field hint for recipe description
  ///
  /// In en, this message translates to:
  /// **'A brief culinary story or context...'**
  String get recipeEditorDescHint;

  /// Label for recipe visibility selector
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get recipeEditorVisibilityLabel;

  /// Radio option for public recipe visibility
  ///
  /// In en, this message translates to:
  /// **'Public — Visible to everyone'**
  String get recipeEditorVisibilityPublic;

  /// Radio option for private recipe visibility
  ///
  /// In en, this message translates to:
  /// **'Private — Only you can see this'**
  String get recipeEditorVisibilityPrivate;

  /// Label for servings field
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get recipeEditorServingsLabel;

  /// Label for prep time in minutes
  ///
  /// In en, this message translates to:
  /// **'Prep (min)'**
  String get recipeEditorPrepMinutesLabel;

  /// Label for cook time in minutes
  ///
  /// In en, this message translates to:
  /// **'Cook (min)'**
  String get recipeEditorCookMinutesLabel;

  /// Label for difficulty dropdown
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get recipeEditorDifficultyLabel;

  /// Section header for recipe ingredients
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get recipeEditorIngredientsSection;

  /// Button to add an ingredient row
  ///
  /// In en, this message translates to:
  /// **'Add ingredient'**
  String get recipeEditorAddIngredient;

  /// Section header for cooking steps
  ///
  /// In en, this message translates to:
  /// **'Cooking Steps'**
  String get recipeEditorStepsSection;

  /// Button to add a cooking step
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get recipeEditorAddStep;

  /// Hint for ingredient name field
  ///
  /// In en, this message translates to:
  /// **'Ingredient name'**
  String get recipeEditorIngredientNameHint;

  /// Hint for ingredient amount field
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get recipeEditorAmountHint;

  /// Hint for preparation notes
  ///
  /// In en, this message translates to:
  /// **'Preparation (e.g. diced)'**
  String get recipeEditorPrepNoteHint;

  /// Group label for mass units
  ///
  /// In en, this message translates to:
  /// **'Mass'**
  String get recipeEditorUnitMass;

  /// Group label for volume units
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get recipeEditorUnitVolume;

  /// Group label for count units
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get recipeEditorUnitCount;

  /// Group label for unmeasured units
  ///
  /// In en, this message translates to:
  /// **'Unmeasured'**
  String get recipeEditorUnitUnmeasured;

  /// Toggle chip for anchor ingredient
  ///
  /// In en, this message translates to:
  /// **'⚖️ Anchor'**
  String get recipeEditorAnchorChip;

  /// Toggle chip for optional ingredient
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get recipeEditorOptionalChip;

  /// Header for cooking step card
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String recipeEditorStepNumber(int number);

  /// Hint for step instruction input
  ///
  /// In en, this message translates to:
  /// **'Describe what to do... Use @ingredient to mention items'**
  String get recipeEditorStepInstructionHint;

  /// Tooltip for moving step up
  ///
  /// In en, this message translates to:
  /// **'Move step up'**
  String get recipeEditorMoveUp;

  /// Tooltip for moving step down
  ///
  /// In en, this message translates to:
  /// **'Move step down'**
  String get recipeEditorMoveDown;

  /// Tooltip for deleting cooking step
  ///
  /// In en, this message translates to:
  /// **'Delete step'**
  String get recipeEditorDeleteStep;

  /// Tooltip for deleting ingredient row
  ///
  /// In en, this message translates to:
  /// **'Delete ingredient'**
  String get recipeEditorDeleteIngredient;

  /// Quick chip to insert timer
  ///
  /// In en, this message translates to:
  /// **'+ ⏱ Timer'**
  String get recipeEditorQuickInsertTimer;

  /// Quick chip to insert temperature
  ///
  /// In en, this message translates to:
  /// **'+ 🌡 Temp'**
  String get recipeEditorQuickInsertTemp;

  /// Success message when all ingredients are used in steps
  ///
  /// In en, this message translates to:
  /// **'All ingredients mentioned in cooking steps'**
  String get recipeEditorCoverageAllUsed;

  /// Warning message when ingredients are missing from steps
  ///
  /// In en, this message translates to:
  /// **'⚠️ Not yet mentioned in any step: {ingredients}'**
  String recipeEditorCoverageMissing(String ingredients);

  /// Section header for staging area and commit composer
  ///
  /// In en, this message translates to:
  /// **'Review & Commit'**
  String get recipeEditorStagingSection;

  /// Label for prompt 1 in commit composer
  ///
  /// In en, this message translates to:
  /// **'What changed?'**
  String get recipeEditorWhatChangedLabel;

  /// Hint for prompt 1 in commit composer
  ///
  /// In en, this message translates to:
  /// **'e.g. Dialed back the black pepper, added extra pasta water'**
  String get recipeEditorWhatChangedHint;

  /// Label for prompt 2 in commit composer
  ///
  /// In en, this message translates to:
  /// **'Why? / Tasting Note (optional)'**
  String get recipeEditorTastingNoteLabel;

  /// Hint for prompt 2 in commit composer
  ///
  /// In en, this message translates to:
  /// **'e.g. Pepper overpowered the egg emulsion last time. Result was much creamier.'**
  String get recipeEditorTastingNoteHint;

  /// Character counter for tasting note commit composer
  ///
  /// In en, this message translates to:
  /// **'{count} characters left'**
  String recipeEditorCharsRemaining(int count);

  /// CTA button to commit an iteration
  ///
  /// In en, this message translates to:
  /// **'Record Iteration'**
  String get recipeEditorRecordIteration;

  /// CTA button to create recipe
  ///
  /// In en, this message translates to:
  /// **'Create Recipe'**
  String get recipeEditorCreateRecipe;

  /// Helper message when edit has no changes
  ///
  /// In en, this message translates to:
  /// **'Make at least one change to the ingredients, steps, or metadata to record a new iteration.'**
  String get recipeEditorNoChangesHelper;

  /// Title for 409 conflict recovery sheet
  ///
  /// In en, this message translates to:
  /// **'Iteration Conflict'**
  String get recipeEditorConflictTitle;

  /// Subtitle explaining non-fast-forward conflict
  ///
  /// In en, this message translates to:
  /// **'Someone pushed changes to this branch while you were editing. Your draft is completely safe.'**
  String get recipeEditorConflictSubtitle;

  /// Primary action in conflict sheet
  ///
  /// In en, this message translates to:
  /// **'Save as a new Variant (Recommended)'**
  String get recipeEditorConflictSaveVariant;

  /// Explanation for saving variant on conflict
  ///
  /// In en, this message translates to:
  /// **'Creates branch \'{branch}\' with your changes without overwriting the latest commits.'**
  String recipeEditorConflictSaveVariantDesc(String branch);

  /// Secondary action in conflict sheet
  ///
  /// In en, this message translates to:
  /// **'Review against latest version'**
  String get recipeEditorConflictReviewLatest;

  /// Explanation for reviewing latest version
  ///
  /// In en, this message translates to:
  /// **'Update base comparison to latest head and review changes before committing.'**
  String get recipeEditorConflictReviewLatestDesc;

  /// Validation error when ingredient list is empty
  ///
  /// In en, this message translates to:
  /// **'At least one ingredient is required'**
  String get recipeEditorValidationNoIngredients;

  /// Validation error when step list is empty
  ///
  /// In en, this message translates to:
  /// **'At least one step is required'**
  String get recipeEditorValidationNoSteps;

  /// Validation error when ingredients have duplicate names
  ///
  /// In en, this message translates to:
  /// **'Duplicate ingredient name: {name}'**
  String recipeEditorValidationDuplicateIngredient(String name);

  /// Validation error for non-positive quantity
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than zero'**
  String get recipeEditorValidationInvalidQuantity;

  /// Validation error for total time zero or negative
  ///
  /// In en, this message translates to:
  /// **'Total time (prep + cook) must be greater than zero'**
  String get recipeEditorValidationInvalidTime;

  /// Validation error when servings is outside 1..100
  ///
  /// In en, this message translates to:
  /// **'Servings must be between 1 and 100'**
  String get recipeEditorValidationInvalidServings;

  /// Validation error when pipe character is present
  ///
  /// In en, this message translates to:
  /// **'Character \'|\' is not allowed in instructions or notes'**
  String get recipeEditorValidationPipeForbidden;

  /// Title for recipe commit history timeline screen
  ///
  /// In en, this message translates to:
  /// **'Recipe Timeline'**
  String get historyTitle;

  /// Chip label to show all variants in history timeline
  ///
  /// In en, this message translates to:
  /// **'All variants'**
  String get filterAllVariants;

  /// Chip label to filter to first parent commits only
  ///
  /// In en, this message translates to:
  /// **'Main line only'**
  String get filterMainLineOnly;

  /// Action tooltip/label to create a variant from a specific commit
  ///
  /// In en, this message translates to:
  /// **'Branch from here'**
  String get actionBranchFromHere;

  /// Title when recipe has no commits in history
  ///
  /// In en, this message translates to:
  /// **'No iterations yet'**
  String get historyEmptyTitle;

  /// Message when recipe has no commits in history
  ///
  /// In en, this message translates to:
  /// **'Commits to this recipe will appear along the timeline.'**
  String get historyEmptyMessage;

  /// Prefix for tasting note preview
  ///
  /// In en, this message translates to:
  /// **'Why: {note}'**
  String tastingNotePrefix(String note);

  /// Accessibility semantics for commit row
  ///
  /// In en, this message translates to:
  /// **'Iteration {headline}, by {author}, {time}'**
  String timelineCommitSemantics(String headline, String author, String time);

  /// Accessibility semantics for merge commit row
  ///
  /// In en, this message translates to:
  /// **'Merge iteration {headline}, by {author}, {time}'**
  String timelineMergeCommitSemantics(
    String headline,
    String author,
    String time,
  );

  /// Empty placeholder in right pane of history screen on expanded viewport
  ///
  /// In en, this message translates to:
  /// **'Select an iteration to inspect its culinary changes and snapshot.'**
  String get timelineSelectCommitPrompt;

  /// Header title for profile screen
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// Header title for public chef profile screen
  ///
  /// In en, this message translates to:
  /// **'Chef Profile'**
  String get profilePublicTitle;

  /// Joined date label in chef profile header
  ///
  /// In en, this message translates to:
  /// **'Cooking on GastroGit since {date}'**
  String profileCookingSince(String date);

  /// Snackbar message when chef handle is copied
  ///
  /// In en, this message translates to:
  /// **'Copied @{handle} to clipboard'**
  String profileCopyHandleSuccess(String handle);

  /// Tooltip for copying chef handle
  ///
  /// In en, this message translates to:
  /// **'Copy chef handle'**
  String get profileCopyHandleTooltip;

  /// Filter chip for all recipes
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String profileFilterAll(int count);

  /// Filter chip for public recipes
  ///
  /// In en, this message translates to:
  /// **'Public ({count})'**
  String profileFilterPublic(int count);

  /// Filter chip for private recipes
  ///
  /// In en, this message translates to:
  /// **'Private ({count})'**
  String profileFilterPrivate(int count);

  /// Empty state title when public chef has no recipes
  ///
  /// In en, this message translates to:
  /// **'No public recipes yet'**
  String get profileEmptyRecipesTitle;

  /// Empty state description when public chef has no recipes
  ///
  /// In en, this message translates to:
  /// **'This chef hasn\'t published any recipes yet.'**
  String get profileEmptyRecipesMessage;

  /// Empty state title when authenticated chef has no recipes on profile
  ///
  /// In en, this message translates to:
  /// **'No recipes yet'**
  String get profileMyRecipesEmptyTitle;

  /// Empty state description when authenticated chef has no recipes on profile
  ///
  /// In en, this message translates to:
  /// **'Start your culinary journey by creating your first recipe.'**
  String get profileMyRecipesEmptyMessage;

  /// Title on guest profile prompt
  ///
  /// In en, this message translates to:
  /// **'Your Cook Profile'**
  String get profileGuestTitle;

  /// Description on guest profile prompt
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your recipe repositories, starred dishes, and culinary contributions.'**
  String get profileGuestDescription;

  /// Title when chef profile does not exist
  ///
  /// In en, this message translates to:
  /// **'Chef not found'**
  String get profileNotFoundTitle;

  /// Message when chef profile does not exist
  ///
  /// In en, this message translates to:
  /// **'The chef @{handle} does not exist or may have been deleted.'**
  String profileNotFoundMessage(String handle);

  /// Section header for recipes on chef profile
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get profileRecipesSection;

  /// Accessibility label for tapping the own profile avatar to change or remove it
  ///
  /// In en, this message translates to:
  /// **'Change profile photo'**
  String get profileEditAvatarSemantics;

  /// Snackbar confirmation after updating the chef profile picture
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get profileAvatarUpdatedSuccess;

  /// Snackbar confirmation after removing the chef profile picture
  ///
  /// In en, this message translates to:
  /// **'Profile photo removed'**
  String get profileAvatarRemovedSuccess;

  /// Headline on the force-update screen
  ///
  /// In en, this message translates to:
  /// **'Time to upgrade your kitchen tools'**
  String get forceUpdateTitle;

  /// Body message explaining required minimum version
  ///
  /// In en, this message translates to:
  /// **'Your app version (v{currentVersion}) is no longer supported. Please update to at least v{minVersion} (latest: v{latestVersion}) to continue.'**
  String forceUpdateMessage(
    String currentVersion,
    String minVersion,
    String latestVersion,
  );

  /// Button label to re-check client version policy
  ///
  /// In en, this message translates to:
  /// **'Retry check'**
  String get forceUpdateRetry;

  /// Menu action to report a public recipe
  ///
  /// In en, this message translates to:
  /// **'Report recipe'**
  String get actionReportRecipe;

  /// Title of the report recipe bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Report recipe'**
  String get reportRecipeTitle;

  /// Subtitle explaining moderation review commitment
  ///
  /// In en, this message translates to:
  /// **'Help keep the GastroGit kitchen welcoming and safe. Reports are reviewed within 24 hours.'**
  String get reportRecipeSubtitle;

  /// Report reason for spam
  ///
  /// In en, this message translates to:
  /// **'Spam or misleading'**
  String get reportReasonSpam;

  /// Report reason for inappropriate content
  ///
  /// In en, this message translates to:
  /// **'Inappropriate or offensive content'**
  String get reportReasonInappropriate;

  /// Report reason for copyright violation
  ///
  /// In en, this message translates to:
  /// **'Copyright or uncredited copy'**
  String get reportReasonCopyright;

  /// Report reason for other issues
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get reportReasonOther;

  /// Label for report details text field
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get reportDetailsLabel;

  /// Hint for report details text field
  ///
  /// In en, this message translates to:
  /// **'Describe what is wrong with this recipe...'**
  String get reportDetailsHint;

  /// Helper text indicating details are required for Other reason
  ///
  /// In en, this message translates to:
  /// **'Required when \"Other reason\" is selected'**
  String get reportDetailsRequiredHelper;

  /// Submit button label on report recipe sheet
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get reportSubmit;

  /// Snackbar confirmation after submitting a recipe report
  ///
  /// In en, this message translates to:
  /// **'Report submitted. Thank you for helping keep GastroGit safe.'**
  String get reportSuccess;

  /// Prompt title when guest tries to report a recipe
  ///
  /// In en, this message translates to:
  /// **'Sign in to report recipes'**
  String get requireAuthReportTitle;

  /// Prompt description when guest tries to report a recipe
  ///
  /// In en, this message translates to:
  /// **'Create an account or sign in to submit moderation reports.'**
  String get requireAuthReportPitch;

  /// Menu action to report a public chef profile
  ///
  /// In en, this message translates to:
  /// **'Report chef'**
  String get actionReportChef;

  /// Title of the report chef profile bottom sheet
  ///
  /// In en, this message translates to:
  /// **'Report chef'**
  String get reportChefTitle;

  /// Subtitle explaining moderation review commitment for chef reports
  ///
  /// In en, this message translates to:
  /// **'Help keep the GastroGit kitchen welcoming and safe. Reports are reviewed within 24 hours.'**
  String get reportChefSubtitle;

  /// Hint for report chef details text field
  ///
  /// In en, this message translates to:
  /// **'Describe what is wrong with this profile...'**
  String get reportChefDetailsHint;

  /// Prompt title when guest tries to report a chef profile
  ///
  /// In en, this message translates to:
  /// **'Sign in to report chefs'**
  String get requireAuthReportChefTitle;

  /// Button label to block a chef
  ///
  /// In en, this message translates to:
  /// **'Block @{handle}'**
  String actionBlockChef(String handle);

  /// Button label to unblock a chef
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get actionUnblock;

  /// Confirmation dialog title before blocking a chef
  ///
  /// In en, this message translates to:
  /// **'Block @{handle}?'**
  String blockChefDialogTitle(String handle);

  /// Confirmation dialog message before blocking a chef
  ///
  /// In en, this message translates to:
  /// **'You will no longer see recipes from @{handle} in Explore. You can unblock them anytime in Settings.'**
  String blockChefDialogMessage(String handle);

  /// Snackbar confirmation after blocking a chef
  ///
  /// In en, this message translates to:
  /// **'Blocked @{handle}'**
  String blockChefSuccess(String handle);

  /// Snackbar confirmation after unblocking a chef
  ///
  /// In en, this message translates to:
  /// **'Unblocked @{handle}'**
  String unblockChefSuccess(String handle);

  /// Prompt title when guest tries to block a chef
  ///
  /// In en, this message translates to:
  /// **'Sign in to block chefs'**
  String get requireAuthBlockTitle;

  /// Prompt description when guest tries to block a chef
  ///
  /// In en, this message translates to:
  /// **'Create an account or sign in to manage blocked chefs.'**
  String get requireAuthBlockPitch;

  /// Settings row for managing blocked chefs
  ///
  /// In en, this message translates to:
  /// **'Blocked chefs'**
  String get settingsBlockedChefs;

  /// Screen title for blocked chefs
  ///
  /// In en, this message translates to:
  /// **'Blocked chefs'**
  String get blockedChefsTitle;

  /// Empty state title when no chefs are blocked
  ///
  /// In en, this message translates to:
  /// **'No blocked chefs'**
  String get blockedChefsEmptyTitle;

  /// Empty state message when no chefs are blocked
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked any chefs.'**
  String get blockedChefsEmptyMessage;

  /// Banner shown on a blocked chef's profile
  ///
  /// In en, this message translates to:
  /// **'You have blocked @{handle}. Their recipes are hidden from your Explore feed.'**
  String chefBlockedNotice(String handle);

  /// Settings row for GDPR personal data export
  ///
  /// In en, this message translates to:
  /// **'Export my data (JSON)'**
  String get settingsExportData;

  /// Title of the GDPR data export sheet
  ///
  /// In en, this message translates to:
  /// **'Your GastroGit Data Export'**
  String get dataExportTitle;

  /// Summary metadata line in data export sheet
  ///
  /// In en, this message translates to:
  /// **'Exported on {date} • {recipeCount} recipes • {commitCount} commits'**
  String dataExportSummary(String date, int recipeCount, int commitCount);

  /// Button label to copy exported JSON to clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy JSON'**
  String get dataExportCopyJson;

  /// Snackbar confirmation after copying exported JSON
  ///
  /// In en, this message translates to:
  /// **'Personal data JSON copied to clipboard'**
  String get dataExportCopied;

  /// Settings row linking to public account deletion info screen
  ///
  /// In en, this message translates to:
  /// **'Account deletion policy'**
  String get settingsAccountDeletionInfo;

  /// Title of Privacy Policy screen
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyTitle;

  /// Subtitle on Privacy Policy screen
  ///
  /// In en, this message translates to:
  /// **'Effective for GastroGit MVP • Zero third-party tracking'**
  String get legalPrivacyUpdated;

  /// Privacy Policy section 1 heading
  ///
  /// In en, this message translates to:
  /// **'1. Data We Collect'**
  String get legalPrivacySection1Title;

  /// Privacy Policy section 1 body
  ///
  /// In en, this message translates to:
  /// **'We store only the information required to run your recipe repository: your unique @handle, optional display name, email address for account recovery, the recipes, branches, and commits you author, and any optional photos you upload (recipe cover or step photos and profile picture). Uploaded photos have EXIF metadata stripped on your device before upload, are encrypted in transit, and are deleted when you delete your account.'**
  String get legalPrivacySection1Body;

  /// Privacy Policy section 2 heading
  ///
  /// In en, this message translates to:
  /// **'2. Authentication & Cookies'**
  String get legalPrivacySection2Title;

  /// Privacy Policy section 2 body
  ///
  /// In en, this message translates to:
  /// **'Access tokens are kept strictly in memory. Rotating refresh tokens are stored in your device\'s encrypted Keychain/Keystore on mobile, or in an HttpOnly, SameSite=Strict cookie on web.'**
  String get legalPrivacySection2Body;

  /// Privacy Policy section 3 heading
  ///
  /// In en, this message translates to:
  /// **'3. Zero Tracking or Ad Networks'**
  String get legalPrivacySection3Title;

  /// Privacy Policy section 3 body
  ///
  /// In en, this message translates to:
  /// **'GastroGit includes zero third-party advertising SDKs, behavioral analytics, or cross-app tracking. Error diagnostics automatically redact tokens and personal identifiers.'**
  String get legalPrivacySection3Body;

  /// Privacy Policy section 4 heading
  ///
  /// In en, this message translates to:
  /// **'4. Your Rights: Export & Deletion'**
  String get legalPrivacySection4Title;

  /// Privacy Policy section 4 body
  ///
  /// In en, this message translates to:
  /// **'You can export all your personal data in portable JSON format from Settings, or permanently delete your account and owned recipes at any time.'**
  String get legalPrivacySection4Body;

  /// Link button on Privacy Policy screen to open settings
  ///
  /// In en, this message translates to:
  /// **'Open Settings to Export Data'**
  String get legalPrivacyExportCta;

  /// Link button on Privacy Policy screen to open account deletion info
  ///
  /// In en, this message translates to:
  /// **'Account Deletion Information'**
  String get legalPrivacyDeletionCta;

  /// Title of Terms of Service screen
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get legalTermsTitle;

  /// Subtitle on Terms of Service screen
  ///
  /// In en, this message translates to:
  /// **'Community kitchen guidelines & recipe provenance'**
  String get legalTermsUpdated;

  /// Terms section 1 heading
  ///
  /// In en, this message translates to:
  /// **'1. Kitchen Community Guidelines & Zero Tolerance'**
  String get legalTermsSection1Title;

  /// Terms section 1 body
  ///
  /// In en, this message translates to:
  /// **'Treat fellow chefs with respect. Spam, harassment, hate speech, unlawful material, and uncredited copying of protected works are strictly prohibited.'**
  String get legalTermsSection1Body;

  /// Terms section 2 heading
  ///
  /// In en, this message translates to:
  /// **'2. Content Reporting & Blocking (UGC Policy)'**
  String get legalTermsSection2Title;

  /// Terms section 2 body
  ///
  /// In en, this message translates to:
  /// **'You can report any public recipe from its menu or block any chef from their profile. All moderation reports are reviewed within 24 hours, and abusive content or accounts are removed promptly.'**
  String get legalTermsSection2Body;

  /// Terms section 3 heading
  ///
  /// In en, this message translates to:
  /// **'3. Recipe Versioning & Attribution'**
  String get legalTermsSection3Title;

  /// Terms section 3 body
  ///
  /// In en, this message translates to:
  /// **'Public recipes can be inspected and adapted with culinary lineage preserved. You retain ownership of your original recipes and tasting notes.'**
  String get legalTermsSection3Body;

  /// Title of public account deletion info screen
  ///
  /// In en, this message translates to:
  /// **'Account Deletion'**
  String get legalDeletionTitle;

  /// Intro paragraph on public account deletion info screen
  ///
  /// In en, this message translates to:
  /// **'You can delete your GastroGit account at any time in-app (Profile → Settings → Delete account) or directly from this page.'**
  String get legalDeletionIntro;

  /// Heading for permanently deleted data list
  ///
  /// In en, this message translates to:
  /// **'What is permanently deleted immediately'**
  String get legalDeletionErasedTitle;

  /// List of immediately deleted data
  ///
  /// In en, this message translates to:
  /// **'• Your chef profile (@handle, display name, and email)\n• All active sessions and rotating refresh tokens\n• All owned recipes (public and private), branches, and commits belonging exclusively to your recipes'**
  String get legalDeletionErasedBody;

  /// Heading for anonymised fork lineage explanation
  ///
  /// In en, this message translates to:
  /// **'What is anonymised for lineage integrity'**
  String get legalDeletionAnonymisedTitle;

  /// Explanation of commit anonymisation in surviving forks
  ///
  /// In en, this message translates to:
  /// **'If another chef forked one of your public recipes, commits already part of their fork\'s Merkle DAG remain intact with author set to null (\"deleted-chef\") so their recipe history is never corrupted.'**
  String get legalDeletionAnonymisedBody;

  /// CTA button on account deletion info screen when authenticated
  ///
  /// In en, this message translates to:
  /// **'Proceed to Delete Account'**
  String get legalDeletionCtaAuthenticated;

  /// CTA button on account deletion info screen when guest
  ///
  /// In en, this message translates to:
  /// **'Sign in to Delete Your Account'**
  String get legalDeletionCtaGuest;

  /// Placeholder label when a media photo cannot be loaded or has been deleted
  ///
  /// In en, this message translates to:
  /// **'Photo unavailable'**
  String get mediaUnavailable;

  /// Accessibility label and tooltip for closing the full-screen photo lightbox
  ///
  /// In en, this message translates to:
  /// **'Close photo'**
  String get mediaLightboxClose;

  /// Empty state label for adding a photo in the photo picker tile
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get mediaPickerAddPhoto;

  /// Button label for replacing an attached photo
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get mediaPickerReplacePhoto;

  /// Accessibility label and tooltip for removing an attached photo
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get mediaPickerRemovePhoto;

  /// Indeterminate upload status label in the photo picker tile
  ///
  /// In en, this message translates to:
  /// **'Uploading photo…'**
  String get mediaPickerUploading;

  /// Determinate upload status label with percentage in the photo picker tile
  ///
  /// In en, this message translates to:
  /// **'Uploading… {percent}%'**
  String mediaPickerUploadingProgress(int percent);

  /// Field label for optional photo caption / alt text
  ///
  /// In en, this message translates to:
  /// **'Caption (optional)'**
  String get mediaPickerAltTextLabel;

  /// Field hint for optional photo caption / alt text
  ///
  /// In en, this message translates to:
  /// **'Describe this photo for accessibility'**
  String get mediaPickerAltTextHint;

  /// Validation error when photo caption exceeds 200 characters
  ///
  /// In en, this message translates to:
  /// **'Caption must be 200 characters or fewer'**
  String get mediaPickerAltTextTooLong;

  /// Validation error when photo caption contains the pipe character
  ///
  /// In en, this message translates to:
  /// **'Character \'|\' is not allowed in captions'**
  String get mediaPickerAltTextPipeForbidden;

  /// Title of the bottom sheet for selecting a photo source
  ///
  /// In en, this message translates to:
  /// **'Photo options'**
  String get mediaSourceSheetTitle;

  /// Option to capture a photo using the device camera
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get mediaSourceCamera;

  /// Option to pick a photo from the device photo library
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get mediaSourceGallery;

  /// Option to pick a photo file on web
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get mediaSourceChooseFile;

  /// Option to remove the current photo in the photo source sheet
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get mediaSourceRemove;

  /// Label above the recipe cover photo picker in the recipe editor
  ///
  /// In en, this message translates to:
  /// **'Cover photo (optional)'**
  String get recipeEditorCoverPhotoLabel;

  /// Empty state label for adding a recipe cover photo
  ///
  /// In en, this message translates to:
  /// **'Add cover photo'**
  String get recipeEditorAddCoverPhoto;

  /// Empty state label for adding a photo to a cooking step
  ///
  /// In en, this message translates to:
  /// **'Add step photo'**
  String get recipeEditorAddStepPhoto;

  /// Warning message shown when camera or photo library permission is denied
  ///
  /// In en, this message translates to:
  /// **'Camera permission denied. Enable it in Settings or choose from your gallery.'**
  String get recipeEditorCameraPermissionDenied;

  /// Warning message shown when photo library permission is denied
  ///
  /// In en, this message translates to:
  /// **'Photo library permission denied. Enable it in Settings to choose a photo.'**
  String get recipeEditorPhotoLibraryPermissionDenied;

  /// Warning message shown when picking or reading a photo fails
  ///
  /// In en, this message translates to:
  /// **'Could not open the selected photo.'**
  String get recipeEditorPhotoPickFailed;

  /// Error message shown when attempting to exceed the per-snapshot photo limit
  ///
  /// In en, this message translates to:
  /// **'You can attach up to {max} photos per recipe.'**
  String recipeEditorPhotoCountLimit(int max);

  /// Helper message shown while recipe photos are still uploading
  ///
  /// In en, this message translates to:
  /// **'Wait for photo uploads to finish before saving.'**
  String get recipeEditorWaitForUploads;

  /// Badge label in visual diff when the recipe cover photo or its caption changed
  ///
  /// In en, this message translates to:
  /// **'Cover photo updated'**
  String get recipeDiffCoverPhotoChanged;

  /// Fallback accessibility label for a tappable photo without alt text
  ///
  /// In en, this message translates to:
  /// **'View photo'**
  String get mediaViewPhoto;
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
