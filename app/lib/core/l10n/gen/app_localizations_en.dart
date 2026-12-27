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
  String get errorMediaQuotaExceeded =>
      'Media storage limit reached. Delete an existing photo to upload a new one.';

  @override
  String get errorInvalidMedia =>
      'This image file is not supported or could not be processed.';

  @override
  String get errorMediaUnavailable =>
      'Photo uploads are temporarily unavailable. Please try again later.';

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

  @override
  String get authWelcomeTitle => 'GastroGit';

  @override
  String get authWelcomePitch => 'Version your recipes like code.';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authSignInCTA => 'Sign in';

  @override
  String get authBrowseAsGuest => 'Browse as guest';

  @override
  String get authPrivacyPolicy => 'Privacy Policy';

  @override
  String get authTermsOfService => 'Terms of Service';

  @override
  String get authSignInTitle => 'Sign in';

  @override
  String get authSignInSubtitle => 'Welcome back, chef.';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authSignUpLink => 'Create one';

  @override
  String get errorInvalidCredentials => 'Incorrect handle or password.';

  @override
  String errorRateLimitedCountdown(int seconds) {
    return 'Too many attempts. Please wait ${seconds}s.';
  }

  @override
  String get authSignUpTitle => 'Create account';

  @override
  String get authSignUpSubtitle => 'Join the decentralized culinary network.';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authSignInLink => 'Sign in';

  @override
  String get authHandleLabel => 'Handle';

  @override
  String get authHandleHint => 'chef-handle';

  @override
  String get authHandleHelper => '3–30 lowercase letters, numbers or hyphens';

  @override
  String get authDisplayNameLabel => 'Display name';

  @override
  String get authDisplayNameHint => 'Chef Mario';

  @override
  String get authDisplayNameHelper => 'How you appear to others (optional)';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordHelper => 'At least 8 characters';

  @override
  String get errorHandleTaken => 'That handle is already taken';

  @override
  String get requireAuthTitle => 'Account required';

  @override
  String get requireAuthPitch =>
      'Sign in or create an account to unlock forks, branches, and versioned recipes.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLangSystem => 'System default';

  @override
  String get settingsLangEn => 'English';

  @override
  String get settingsLangEs => 'Español';

  @override
  String get settingsAboutLegal => 'About & Legal';

  @override
  String get settingsLicenses => 'Open-source licenses';

  @override
  String get settingsAppVersion => 'Version';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsSignOutConfirmTitle => 'Sign out?';

  @override
  String get settingsSignOutConfirmMessage =>
      'Are you sure you want to sign out of GastroGit?';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsGuestNotSignedIn => 'Not signed in';

  @override
  String get settingsGuestSignInPrompt =>
      'Sign in to manage your chef profile and recipes.';

  @override
  String get settingsDeleteAccountTitle => 'Delete account';

  @override
  String get settingsDeleteAccountWarning =>
      'This action is permanent and cannot be undone.';

  @override
  String get settingsDeleteAccountConsequence1 =>
      'Your account profile and login credentials will be permanently erased.';

  @override
  String get settingsDeleteAccountConsequence2 =>
      'All recipes, branches, and commits you created will be deleted.';

  @override
  String get settingsDeleteAccountConsequence3 =>
      'Any commits you contributed to other chefs\' recipes will be anonymized as \'Deleted chef\'.';

  @override
  String get settingsDeleteAccountConsequence4 =>
      'All active sessions will be terminated immediately.';

  @override
  String settingsDeleteAccountTypeInstruction(String handle) {
    return 'Type @$handle to confirm';
  }

  @override
  String get settingsDeleteAccountConfirmButton => 'Permanently delete account';

  @override
  String get settingsAccountDeletedSuccess => 'Your account has been deleted.';

  @override
  String unitGramSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grams',
      one: '$count gram',
    );
    return '$_temp0';
  }

  @override
  String unitKilogramSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kilograms',
      one: '$count kilogram',
    );
    return '$_temp0';
  }

  @override
  String unitMilligramSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count milligrams',
      one: '$count milligram',
    );
    return '$_temp0';
  }

  @override
  String unitMilliliterSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count milliliters',
      one: '$count milliliter',
    );
    return '$_temp0';
  }

  @override
  String unitCentiliterSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count centiliters',
      one: '$count centiliter',
    );
    return '$_temp0';
  }

  @override
  String unitDeciliterSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deciliters',
      one: '$count deciliter',
    );
    return '$_temp0';
  }

  @override
  String unitLiterSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count liters',
      one: '$count liter',
    );
    return '$_temp0';
  }

  @override
  String unitTeaspoonSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teaspoons',
      one: '$count teaspoon',
    );
    return '$_temp0';
  }

  @override
  String unitTablespoonSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tablespoons',
      one: '$count tablespoon',
    );
    return '$_temp0';
  }

  @override
  String unitPieceSpelled(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '$count piece',
    );
    return '$_temp0';
  }

  @override
  String semanticsStepNumber(int number) {
    return 'Step $number';
  }

  @override
  String get exploreSearchHint => 'Search recipes, dishes or @chefs…';

  @override
  String get emptySearchTitle => 'No matching dishes';

  @override
  String get exploreEmptyTitle => 'No recipes found';

  @override
  String get exploreEmptyMessage =>
      'Check back later or try adjusting your search.';

  @override
  String get emptyMyRecipesTitle => 'No recipes yet';

  @override
  String get actionNewRecipe => 'New recipe';

  @override
  String get filterAll => 'All';

  @override
  String get filterPublic => 'Public';

  @override
  String get filterPrivate => 'Private';

  @override
  String get loadMoreError => 'Failed to load more recipes';

  @override
  String get loadMoreRetry => 'Tap to retry';

  @override
  String get actionEditDish => 'Edit Dish';

  @override
  String get actionTimelineHistory => 'History';

  @override
  String get actionStartVariant => 'Start a Variant';

  @override
  String get actionMakePublic => 'Make Public';

  @override
  String get actionMakePrivate => 'Make Private';

  @override
  String get actionDeleteRecipe => 'Delete recipe';

  @override
  String get deleteRecipeDialogTitle => 'Delete this recipe?';

  @override
  String get deleteRecipeDialogMessage =>
      'This action cannot be undone. All variants and commits will be deleted permanently.';

  @override
  String get recipeDeletedMessage => 'Recipe deleted';

  @override
  String get recipeVisibilityUpdated => 'Recipe visibility updated';

  @override
  String scaledPreviewBadge(String multiplier) {
    return 'Scaled preview ($multiplier×)';
  }

  @override
  String get actionResetScaling => 'Reset to 1×';

  @override
  String get labelBakersPercentage => 'Baker\'s %';

  @override
  String get labelBakersAnchor => 'Anchor (100%)';

  @override
  String labelServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servings',
      one: '1 serving',
    );
    return '$_temp0';
  }

  @override
  String labelPrepTime(int minutes) {
    return 'Prep: ${minutes}m';
  }

  @override
  String labelCookTime(int minutes) {
    return 'Cook: ${minutes}m';
  }

  @override
  String labelTotalTime(int minutes) {
    return 'Total: ${minutes}m';
  }

  @override
  String labelDifficulty(String difficulty) {
    return 'Difficulty: $difficulty';
  }

  @override
  String get labelChefHeadnote => 'Chef\'s Notes';

  @override
  String get labelTastingNoteTitle => 'Chef\'s Tasting Note';

  @override
  String get labelWhatChangedTitle => 'What changed?';

  @override
  String get sectionIngredients => 'Ingredients';

  @override
  String get sectionMethod => 'Method';

  @override
  String get sectionIngredientShifts => 'Ingredient Shifts';

  @override
  String get sectionTechniqueDeltas => 'Technique Deltas';

  @override
  String get sectionMetadataDeltas => 'Recipe Details';

  @override
  String get labelOriginalVariant => 'Original';

  @override
  String get recipeVariantsTitle => 'Recipe Variants';

  @override
  String get recipeVariantsSubtitle =>
      'Each variant is an independent version of the dish (a Git branch) where you can tweak ingredients or steps without altering the others.';

  @override
  String variantSelectorPrefix(String name) {
    return 'Variant: $name';
  }

  @override
  String get labelBaseRecipeDescription => 'Main base version of this recipe';

  @override
  String createVariantBranchingExplanation(
    String variantName,
    String branch,
    String hash,
  ) {
    return 'Starting from $variantName ($branch · #$hash). You can test changes to ingredients or steps without altering the original recipe.';
  }

  @override
  String get createVariantGitPreviewLabel => 'Git branch to create:';

  @override
  String recipeEditorEditingVariantBanner(String name) {
    return 'Editing variant: $name';
  }

  @override
  String get labelExperimentalVariant => 'Experimental variant';

  @override
  String get actionStartNewVariant => 'Start a new Variant';

  @override
  String deleteVariantLabel(String name) {
    return 'Delete variant $name';
  }

  @override
  String get deleteVariantDialogTitle => 'Delete variant?';

  @override
  String deleteVariantDialogMessage(String name) {
    return 'Are you sure you want to delete variant \"$name\"? This action cannot be undone.';
  }

  @override
  String get deleteVariantConfirmButton => 'Delete variant';

  @override
  String get createVariantTitle => 'Start a new Variant';

  @override
  String createVariantBranchingFrom(String hash, String branch) {
    return 'Branching from iteration $hash ($branch)';
  }

  @override
  String get createVariantExperimentPrompt =>
      'What are you experimenting with?';

  @override
  String get createVariantExperimentHint => 'e.g. More black pepper';

  @override
  String get createVariantBranchIdLabel => 'Branch ID';

  @override
  String get createVariantEditId => 'Edit branch ID';

  @override
  String get createVariantSubmitButton => 'Create Variant';

  @override
  String createVariantSuccessMessage(String name) {
    return 'Variant \"$name\" created';
  }

  @override
  String get createVariantConflictError =>
      'A variant with this name already exists';

  @override
  String deleteVariantSuccessMessage(String name) {
    return 'Variant \"$name\" deleted';
  }

  @override
  String get presetSpicier => '🌶 Spicier';

  @override
  String get presetPlantBased => '🌱 Plant-based';

  @override
  String get presetQuickWeeknight => '⚡ Quick weeknight';

  @override
  String get presetExtraRich => '🧀 Extra rich';

  @override
  String get presetMilder => '🧂 Less salt / mild';

  @override
  String get validationBranchEmpty => 'Branch name cannot be empty';

  @override
  String get validationBranchTooLong =>
      'Branch name must not exceed 50 characters';

  @override
  String get validationBranchReservedHead => 'Branch name cannot be \'HEAD\'';

  @override
  String get validationBranchInvalidFormat =>
      'Invalid branch format. Use lowercase alphanumeric and hyphens.';

  @override
  String get recipeEditorNewTitle => 'New Recipe';

  @override
  String get recipeEditorEditTitle => 'Edit Recipe';

  @override
  String get recipeEditorNameLabel => 'Recipe Name';

  @override
  String get recipeEditorNameHint => 'e.g. Traditional Carbonara';

  @override
  String get recipeEditorDescLabel => 'Description (optional)';

  @override
  String get recipeEditorDescHint => 'A brief culinary story or context...';

  @override
  String get recipeEditorVisibilityLabel => 'Visibility';

  @override
  String get recipeEditorVisibilityPublic => 'Public — Visible to everyone';

  @override
  String get recipeEditorVisibilityPrivate => 'Private — Only you can see this';

  @override
  String get recipeEditorServingsLabel => 'Servings';

  @override
  String get recipeEditorPrepMinutesLabel => 'Prep (min)';

  @override
  String get recipeEditorCookMinutesLabel => 'Cook (min)';

  @override
  String get recipeEditorDifficultyLabel => 'Difficulty';

  @override
  String get recipeEditorIngredientsSection => 'Ingredients';

  @override
  String get recipeEditorAddIngredient => 'Add ingredient';

  @override
  String get recipeEditorStepsSection => 'Cooking Steps';

  @override
  String get recipeEditorAddStep => 'Add step';

  @override
  String get recipeEditorIngredientNameHint => 'Ingredient name';

  @override
  String get recipeEditorAmountHint => 'Amount';

  @override
  String get recipeEditorPrepNoteHint => 'Preparation (e.g. diced)';

  @override
  String get recipeEditorUnitMass => 'Mass';

  @override
  String get recipeEditorUnitVolume => 'Volume';

  @override
  String get recipeEditorUnitCount => 'Count';

  @override
  String get recipeEditorUnitUnmeasured => 'Unmeasured';

  @override
  String get recipeEditorAnchorChip => '⚖️ Anchor';

  @override
  String get recipeEditorOptionalChip => 'Optional';

  @override
  String recipeEditorStepNumber(int number) {
    return 'Step $number';
  }

  @override
  String get recipeEditorStepInstructionHint =>
      'Describe what to do... Use @ingredient to mention items';

  @override
  String get recipeEditorMoveUp => 'Move step up';

  @override
  String get recipeEditorMoveDown => 'Move step down';

  @override
  String get recipeEditorDeleteStep => 'Delete step';

  @override
  String get recipeEditorDeleteIngredient => 'Delete ingredient';

  @override
  String get recipeEditorQuickInsertTimer => '+ ⏱ Timer';

  @override
  String get recipeEditorQuickInsertTemp => '+ 🌡 Temp';

  @override
  String get recipeEditorCoverageAllUsed =>
      'All ingredients mentioned in cooking steps';

  @override
  String recipeEditorCoverageMissing(String ingredients) {
    return '⚠️ Not yet mentioned in any step: $ingredients';
  }

  @override
  String get recipeEditorStagingSection => 'Review & Commit';

  @override
  String get recipeEditorWhatChangedLabel => 'What changed?';

  @override
  String get recipeEditorWhatChangedHint =>
      'e.g. Dialed back the black pepper, added extra pasta water';

  @override
  String get recipeEditorTastingNoteLabel => 'Why? / Tasting Note (optional)';

  @override
  String get recipeEditorTastingNoteHint =>
      'e.g. Pepper overpowered the egg emulsion last time. Result was much creamier.';

  @override
  String recipeEditorCharsRemaining(int count) {
    return '$count characters left';
  }

  @override
  String get recipeEditorRecordIteration => 'Record Iteration';

  @override
  String get recipeEditorCreateRecipe => 'Create Recipe';

  @override
  String get recipeEditorNoChangesHelper =>
      'Make at least one change to the ingredients, steps, or metadata to record a new iteration.';

  @override
  String get recipeEditorConflictTitle => 'Iteration Conflict';

  @override
  String get recipeEditorConflictSubtitle =>
      'Someone pushed changes to this branch while you were editing. Your draft is completely safe.';

  @override
  String get recipeEditorConflictSaveVariant =>
      'Save as a new Variant (Recommended)';

  @override
  String recipeEditorConflictSaveVariantDesc(String branch) {
    return 'Creates branch \'$branch\' with your changes without overwriting the latest commits.';
  }

  @override
  String get recipeEditorConflictReviewLatest =>
      'Review against latest version';

  @override
  String get recipeEditorConflictReviewLatestDesc =>
      'Update base comparison to latest head and review changes before committing.';

  @override
  String get recipeEditorValidationNoIngredients =>
      'At least one ingredient is required';

  @override
  String get recipeEditorValidationNoSteps => 'At least one step is required';

  @override
  String recipeEditorValidationDuplicateIngredient(String name) {
    return 'Duplicate ingredient name: $name';
  }

  @override
  String get recipeEditorValidationInvalidQuantity =>
      'Quantity must be greater than zero';

  @override
  String get recipeEditorValidationInvalidTime =>
      'Total time (prep + cook) must be greater than zero';

  @override
  String get recipeEditorValidationInvalidServings =>
      'Servings must be between 1 and 100';

  @override
  String get recipeEditorValidationPipeForbidden =>
      'Character \'|\' is not allowed in instructions or notes';

  @override
  String get historyTitle => 'Recipe Timeline';

  @override
  String get filterAllVariants => 'All variants';

  @override
  String get filterMainLineOnly => 'Main line only';

  @override
  String get actionBranchFromHere => 'Branch from here';

  @override
  String get historyEmptyTitle => 'No iterations yet';

  @override
  String get historyEmptyMessage =>
      'Commits to this recipe will appear along the timeline.';

  @override
  String tastingNotePrefix(String note) {
    return 'Why: $note';
  }

  @override
  String timelineCommitSemantics(String headline, String author, String time) {
    return 'Iteration $headline, by $author, $time';
  }

  @override
  String timelineMergeCommitSemantics(
    String headline,
    String author,
    String time,
  ) {
    return 'Merge iteration $headline, by $author, $time';
  }

  @override
  String get timelineSelectCommitPrompt =>
      'Select an iteration to inspect its culinary changes and snapshot.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profilePublicTitle => 'Chef Profile';

  @override
  String profileCookingSince(String date) {
    return 'Cooking on GastroGit since $date';
  }

  @override
  String profileCopyHandleSuccess(String handle) {
    return 'Copied @$handle to clipboard';
  }

  @override
  String get profileCopyHandleTooltip => 'Copy chef handle';

  @override
  String profileFilterAll(int count) {
    return 'All ($count)';
  }

  @override
  String profileFilterPublic(int count) {
    return 'Public ($count)';
  }

  @override
  String profileFilterPrivate(int count) {
    return 'Private ($count)';
  }

  @override
  String get profileEmptyRecipesTitle => 'No public recipes yet';

  @override
  String get profileEmptyRecipesMessage =>
      'This chef hasn\'t published any recipes yet.';

  @override
  String get profileMyRecipesEmptyTitle => 'No recipes yet';

  @override
  String get profileMyRecipesEmptyMessage =>
      'Start your culinary journey by creating your first recipe.';

  @override
  String get profileGuestTitle => 'Your Cook Profile';

  @override
  String get profileGuestDescription =>
      'Sign in to see your recipe repositories, starred dishes, and culinary contributions.';

  @override
  String get profileNotFoundTitle => 'Chef not found';

  @override
  String profileNotFoundMessage(String handle) {
    return 'The chef @$handle does not exist or may have been deleted.';
  }

  @override
  String get profileRecipesSection => 'Recipes';

  @override
  String get profileEditAvatarSemantics => 'Change profile photo';

  @override
  String get profileAvatarUpdatedSuccess => 'Profile photo updated';

  @override
  String get profileAvatarRemovedSuccess => 'Profile photo removed';

  @override
  String get forceUpdateTitle => 'Time to upgrade your kitchen tools';

  @override
  String forceUpdateMessage(
    String currentVersion,
    String minVersion,
    String latestVersion,
  ) {
    return 'Your app version (v$currentVersion) is no longer supported. Please update to at least v$minVersion (latest: v$latestVersion) to continue.';
  }

  @override
  String get forceUpdateRetry => 'Retry check';

  @override
  String get actionReportRecipe => 'Report recipe';

  @override
  String get reportRecipeTitle => 'Report recipe';

  @override
  String get reportRecipeSubtitle =>
      'Help keep the GastroGit kitchen welcoming and safe. Reports are reviewed within 24 hours.';

  @override
  String get reportReasonSpam => 'Spam or misleading';

  @override
  String get reportReasonInappropriate => 'Inappropriate or offensive content';

  @override
  String get reportReasonCopyright => 'Copyright or uncredited copy';

  @override
  String get reportReasonOther => 'Other reason';

  @override
  String get reportDetailsLabel => 'Details';

  @override
  String get reportDetailsHint => 'Describe what is wrong with this recipe...';

  @override
  String get reportDetailsRequiredHelper =>
      'Required when \"Other reason\" is selected';

  @override
  String get reportSubmit => 'Submit report';

  @override
  String get reportSuccess =>
      'Report submitted. Thank you for helping keep GastroGit safe.';

  @override
  String get requireAuthReportTitle => 'Sign in to report recipes';

  @override
  String get requireAuthReportPitch =>
      'Create an account or sign in to submit moderation reports.';

  @override
  String get actionReportChef => 'Report chef';

  @override
  String get reportChefTitle => 'Report chef';

  @override
  String get reportChefSubtitle =>
      'Help keep the GastroGit kitchen welcoming and safe. Reports are reviewed within 24 hours.';

  @override
  String get reportChefDetailsHint =>
      'Describe what is wrong with this profile...';

  @override
  String get requireAuthReportChefTitle => 'Sign in to report chefs';

  @override
  String actionBlockChef(String handle) {
    return 'Block @$handle';
  }

  @override
  String get actionUnblock => 'Unblock';

  @override
  String blockChefDialogTitle(String handle) {
    return 'Block @$handle?';
  }

  @override
  String blockChefDialogMessage(String handle) {
    return 'You will no longer see recipes from @$handle in Explore. You can unblock them anytime in Settings.';
  }

  @override
  String blockChefSuccess(String handle) {
    return 'Blocked @$handle';
  }

  @override
  String unblockChefSuccess(String handle) {
    return 'Unblocked @$handle';
  }

  @override
  String get requireAuthBlockTitle => 'Sign in to block chefs';

  @override
  String get requireAuthBlockPitch =>
      'Create an account or sign in to manage blocked chefs.';

  @override
  String get settingsBlockedChefs => 'Blocked chefs';

  @override
  String get blockedChefsTitle => 'Blocked chefs';

  @override
  String get blockedChefsEmptyTitle => 'No blocked chefs';

  @override
  String get blockedChefsEmptyMessage => 'You haven\'t blocked any chefs.';

  @override
  String chefBlockedNotice(String handle) {
    return 'You have blocked @$handle. Their recipes are hidden from your Explore feed.';
  }

  @override
  String get settingsExportData => 'Export my data (JSON)';

  @override
  String get dataExportTitle => 'Your GastroGit Data Export';

  @override
  String dataExportSummary(String date, int recipeCount, int commitCount) {
    return 'Exported on $date • $recipeCount recipes • $commitCount commits';
  }

  @override
  String get dataExportCopyJson => 'Copy JSON';

  @override
  String get dataExportCopied => 'Personal data JSON copied to clipboard';

  @override
  String get settingsAccountDeletionInfo => 'Account deletion policy';

  @override
  String get legalPrivacyTitle => 'Privacy Policy';

  @override
  String get legalPrivacyUpdated =>
      'Effective for GastroGit MVP • Zero third-party tracking';

  @override
  String get legalPrivacySection1Title => '1. Data We Collect';

  @override
  String get legalPrivacySection1Body =>
      'We store only the information required to run your recipe repository: your unique @handle, optional display name, email address for account recovery, the recipes, branches, and commits you author, and any optional photos you upload (recipe cover or step photos and profile picture). Uploaded photos have EXIF metadata stripped on your device before upload, are encrypted in transit, and are deleted when you delete your account.';

  @override
  String get legalPrivacySection2Title => '2. Authentication & Cookies';

  @override
  String get legalPrivacySection2Body =>
      'Access tokens are kept strictly in memory. Rotating refresh tokens are stored in your device\'s encrypted Keychain/Keystore on mobile, or in an HttpOnly, SameSite=Strict cookie on web.';

  @override
  String get legalPrivacySection3Title => '3. Zero Tracking or Ad Networks';

  @override
  String get legalPrivacySection3Body =>
      'GastroGit includes zero third-party advertising SDKs, behavioral analytics, or cross-app tracking. Error diagnostics automatically redact tokens and personal identifiers.';

  @override
  String get legalPrivacySection4Title => '4. Your Rights: Export & Deletion';

  @override
  String get legalPrivacySection4Body =>
      'You can export all your personal data in portable JSON format from Settings, or permanently delete your account and owned recipes at any time.';

  @override
  String get legalPrivacyExportCta => 'Open Settings to Export Data';

  @override
  String get legalPrivacyDeletionCta => 'Account Deletion Information';

  @override
  String get legalTermsTitle => 'Terms of Service';

  @override
  String get legalTermsUpdated =>
      'Community kitchen guidelines & recipe provenance';

  @override
  String get legalTermsSection1Title =>
      '1. Kitchen Community Guidelines & Zero Tolerance';

  @override
  String get legalTermsSection1Body =>
      'Treat fellow chefs with respect. Spam, harassment, hate speech, unlawful material, and uncredited copying of protected works are strictly prohibited.';

  @override
  String get legalTermsSection2Title =>
      '2. Content Reporting & Blocking (UGC Policy)';

  @override
  String get legalTermsSection2Body =>
      'You can report any public recipe from its menu or block any chef from their profile. All moderation reports are reviewed within 24 hours, and abusive content or accounts are removed promptly.';

  @override
  String get legalTermsSection3Title => '3. Recipe Versioning & Attribution';

  @override
  String get legalTermsSection3Body =>
      'Public recipes can be inspected and adapted with culinary lineage preserved. You retain ownership of your original recipes and tasting notes.';

  @override
  String get legalDeletionTitle => 'Account Deletion';

  @override
  String get legalDeletionIntro =>
      'You can delete your GastroGit account at any time in-app (Profile → Settings → Delete account) or directly from this page.';

  @override
  String get legalDeletionErasedTitle =>
      'What is permanently deleted immediately';

  @override
  String get legalDeletionErasedBody =>
      '• Your chef profile (@handle, display name, and email)\n• All active sessions and rotating refresh tokens\n• All owned recipes (public and private), branches, and commits belonging exclusively to your recipes';

  @override
  String get legalDeletionAnonymisedTitle =>
      'What is anonymised for lineage integrity';

  @override
  String get legalDeletionAnonymisedBody =>
      'If another chef forked one of your public recipes, commits already part of their fork\'s Merkle DAG remain intact with author set to null (\"deleted-chef\") so their recipe history is never corrupted.';

  @override
  String get legalDeletionCtaAuthenticated => 'Proceed to Delete Account';

  @override
  String get legalDeletionCtaGuest => 'Sign in to Delete Your Account';

  @override
  String get mediaUnavailable => 'Photo unavailable';

  @override
  String get mediaLightboxClose => 'Close photo';

  @override
  String get mediaPickerAddPhoto => 'Add photo';

  @override
  String get mediaPickerReplacePhoto => 'Replace photo';

  @override
  String get mediaPickerRemovePhoto => 'Remove photo';

  @override
  String get mediaPickerUploading => 'Uploading photo…';

  @override
  String mediaPickerUploadingProgress(int percent) {
    return 'Uploading… $percent%';
  }

  @override
  String get mediaPickerAltTextLabel => 'Caption (optional)';

  @override
  String get mediaPickerAltTextHint => 'Describe this photo for accessibility';

  @override
  String get mediaPickerAltTextTooLong =>
      'Caption must be 200 characters or fewer';

  @override
  String get mediaPickerAltTextPipeForbidden =>
      'Character \'|\' is not allowed in captions';

  @override
  String get mediaSourceSheetTitle => 'Photo options';

  @override
  String get mediaSourceCamera => 'Take photo';

  @override
  String get mediaSourceGallery => 'Choose from gallery';

  @override
  String get mediaSourceChooseFile => 'Choose photo';

  @override
  String get mediaSourceRemove => 'Remove photo';

  @override
  String get recipeEditorCoverPhotoLabel => 'Cover photo (optional)';

  @override
  String get recipeEditorAddCoverPhoto => 'Add cover photo';

  @override
  String get recipeEditorAddStepPhoto => 'Add step photo';

  @override
  String get recipeEditorCameraPermissionDenied =>
      'Camera permission denied. Enable it in Settings or choose from your gallery.';

  @override
  String get recipeEditorPhotoLibraryPermissionDenied =>
      'Photo library permission denied. Enable it in Settings to choose a photo.';

  @override
  String get recipeEditorPhotoPickFailed =>
      'Could not open the selected photo.';

  @override
  String recipeEditorPhotoCountLimit(int max) {
    return 'You can attach up to $max photos per recipe.';
  }

  @override
  String get recipeEditorWaitForUploads =>
      'Wait for photo uploads to finish before saving.';

  @override
  String get recipeDiffCoverPhotoChanged => 'Cover photo updated';

  @override
  String get mediaViewPhoto => 'View photo';
}
