/// Strongly-typed constants for every brand asset, custom glyph, and
/// illustration shipped with GastroGit (ADR-017).
abstract final class BrandAssets {
  // Brand identity (`assets/brand/`)
  static const String symbol = 'assets/brand/symbol.svg';
  static const String symbolDark = 'assets/brand/symbol_dark.svg';
  static const String symbolMono = 'assets/brand/symbol_mono.svg';
  static const String wordmarkLight = 'assets/brand/wordmark_light.svg';
  static const String wordmarkDark = 'assets/brand/wordmark_dark.svg';
  static const String appIcon = 'assets/brand/app_icon.svg';
  static const String appIconForeground =
      'assets/brand/app_icon_foreground.svg';
  static const String appIconBackground =
      'assets/brand/app_icon_background.svg';
  static const String appIconMaskable = 'assets/brand/app_icon_maskable.svg';
  static const String splashLight = 'assets/brand/splash_light.svg';
  static const String splashDark = 'assets/brand/splash_dark.svg';

  // Custom 24x24 glyphs (`assets/icons/`)
  static const String iconCommit = 'assets/icons/commit.svg';
  static const String iconBranch = 'assets/icons/branch.svg';
  static const String iconFork = 'assets/icons/fork.svg';
  static const String iconMerge = 'assets/icons/merge.svg';
  static const String iconHistory = 'assets/icons/history.svg';
  static const String iconRecipeRepo = 'assets/icons/recipe_repo.svg';
  static const String iconNavExplore = 'assets/icons/nav_explore.svg';
  static const String iconNavRecipes = 'assets/icons/nav_recipes.svg';
  static const String iconNavProfile = 'assets/icons/nav_profile.svg';

  // Line illustrations (`assets/illustrations/`)
  static const String illustrationWelcome = 'assets/illustrations/welcome.svg';
  static const String illustrationEmptyRecipes =
      'assets/illustrations/empty_recipes.svg';
  static const String illustrationEmptySearch =
      'assets/illustrations/empty_search.svg';
  static const String illustrationOffline = 'assets/illustrations/offline.svg';
  static const String illustrationError = 'assets/illustrations/error.svg';
  static const String illustrationNotFound =
      'assets/illustrations/not_found.svg';

  // Font licenses (`assets/fonts/`)
  static const String licenseFraunces = 'assets/fonts/fraunces/OFL.txt';
  static const String licenseInter = 'assets/fonts/inter/OFL.txt';
  static const String licenseJetBrainsMono =
      'assets/fonts/jetbrains_mono/OFL.txt';

  /// All brand SVGs in `assets/brand/`.
  static const List<String> brandSvgs = [
    symbol,
    symbolDark,
    symbolMono,
    wordmarkLight,
    wordmarkDark,
    appIcon,
    appIconForeground,
    appIconBackground,
    appIconMaskable,
    splashLight,
    splashDark,
  ];

  /// All custom 24x24 icon glyph SVGs in `assets/icons/`.
  static const List<String> iconSvgs = [
    iconCommit,
    iconBranch,
    iconFork,
    iconMerge,
    iconHistory,
    iconRecipeRepo,
    iconNavExplore,
    iconNavRecipes,
    iconNavProfile,
  ];

  /// All illustration SVGs in `assets/illustrations/`.
  static const List<String> illustrationSvgs = [
    illustrationWelcome,
    illustrationEmptyRecipes,
    illustrationEmptySearch,
    illustrationOffline,
    illustrationError,
    illustrationNotFound,
  ];

  /// All SVG assets across brand, icons, and illustrations.
  static const List<String> allSvgs = [
    ...brandSvgs,
    ...iconSvgs,
    ...illustrationSvgs,
  ];

  /// All font license files.
  static const List<String> fontLicenses = [
    licenseFraunces,
    licenseInter,
    licenseJetBrainsMono,
  ];

  /// Every asset path declared in [BrandAssets].
  static const List<String> all = [...allSvgs, ...fontLicenses];
}
