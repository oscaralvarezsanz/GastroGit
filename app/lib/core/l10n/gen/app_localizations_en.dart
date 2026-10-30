// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'GastroGit';

  @override
  String get appTagline => 'Version your recipes like code.';

  @override
  String get navExplore => 'Explore';

  @override
  String get navMyRecipes => 'My recipes';

  @override
  String get navProfile => 'Profile';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionCopied => 'Copied';

  @override
  String get actionSignIn => 'Sign in';

  @override
  String get actionSignUp => 'Sign up';

  @override
  String get actionSignOut => 'Sign out';

  @override
  String get actionBrowseAsGuest => 'Browse as guest';

  @override
  String get errorValidation => 'Please check the entered values.';

  @override
  String get errorUnauthenticated => 'Please sign in to continue.';

  @override
  String get errorTokenCompromised =>
      'Your session has expired or was used elsewhere. Please sign in again.';

  @override
  String get errorForbidden =>
      'You do not have permission to access this resource.';

  @override
  String get errorNotFound => 'The requested resource was not found.';

  @override
  String get errorNonFastForward =>
      'Branch cannot be updated because changes were pushed in the meantime.';

  @override
  String get errorConflict => 'A conflict occurred with this resource.';

  @override
  String errorRateLimited(int seconds) {
    return 'Rate limit exceeded. Please wait $seconds seconds.';
  }

  @override
  String get errorNetwork =>
      'Unable to connect. Please check your network connection.';

  @override
  String get errorGeneric => 'An unexpected error occurred.';

  @override
  String get emptyMyRecipes =>
      'No recipes yet. Create your first recipe to get started.';

  @override
  String get emptySearch => 'No recipes match your search.';

  @override
  String get offlineBanner => 'You are offline. Showing cached recipes.';

  @override
  String get unitG => 'g';

  @override
  String get unitKg => 'kg';

  @override
  String get unitMg => 'mg';

  @override
  String get unitMl => 'ml';

  @override
  String get unitCl => 'cl';

  @override
  String get unitDl => 'dl';

  @override
  String get unitL => 'l';

  @override
  String unitTsp(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tsp',
      one: '1 tsp',
    );
    return '$_temp0';
  }

  @override
  String unitTbsp(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tbsp',
      one: '1 tbsp',
    );
    return '$_temp0';
  }

  @override
  String unitCup(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cups',
      one: '1 cup',
    );
    return '$_temp0';
  }

  @override
  String unitTimes(num count) {
    return '×$count';
  }

  @override
  String unitPiece(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pcs',
      one: '1 pc',
    );
    return '$_temp0';
  }

  @override
  String unitClove(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cloves',
      one: '1 clove',
    );
    return '$_temp0';
  }

  @override
  String unitSlice(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slices',
      one: '1 slice',
    );
    return '$_temp0';
  }

  @override
  String unitPinch(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pinches',
      one: '1 pinch',
    );
    return '$_temp0';
  }

  @override
  String get unitToTaste => 'to taste';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get actionClear => 'Clear';

  @override
  String get loading => 'Loading';

  @override
  String get actionBack => 'Back';

  @override
  String get labelAnchorIngredient => 'Anchor ingredient';

  @override
  String get labelOptional => 'optional';

  @override
  String get labelDefault => 'default';

  @override
  String get deletedChef => 'Deleted chef';

  @override
  String get visibilityPublic => 'Public';

  @override
  String get visibilityPrivate => 'Private';

  @override
  String get relativeTimeJustNow => 'just now';

  @override
  String relativeTimeMinutesAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String relativeTimeHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours h ago',
      one: '1 h ago',
    );
    return '$_temp0';
  }

  @override
  String get relativeTimeYesterday => 'yesterday';

  @override
  String get unitSeconds => 's';

  @override
  String get unitMinutes => 'min';

  @override
  String get unitHours => 'h';

  @override
  String get semanticsDoubleTapToCopy => 'double tap to copy';

  @override
  String semanticsCommitHash(String spacedHash) {
    return 'commit $spacedHash';
  }
}
