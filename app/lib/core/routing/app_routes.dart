/// Typed route constants, parameterised URI builders and reserved handle validations
/// aligned with ADR-014 and ADR-018.
abstract final class AppRoutes {
  // Static top-level routes
  static const String root = '/';
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String explore = '/explore';
  static const String myRecipes = '/me/recipes';
  static const String newRecipe = '/recipes/new';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String blockedUsers = '/settings/blocked-users';
  static const String deleteAccount = '/settings/delete-account';
  static const String forceUpdate = '/force-update';
  static const String privacy = '/privacy';
  static const String terms = '/terms';
  static const String accountDeletion = '/account-deletion';

  // Route path patterns for GoRoute declaration
  static const String recipePattern = '/:owner/:slug';
  static const String editRecipePattern = '/:owner/:slug/edit';
  static const String recipeBranchPattern = '/:owner/:slug/tree/:branch';
  static const String commitPattern = '/:owner/:slug/commits/:hash';
  static const String historyPattern = '/:owner/:slug/history';
  static const String userProfilePattern = '/users/:handle';

  /// Builds a deep link to a recipe's default branch head.
  static String recipe(String owner, String slug) => '/$owner/$slug';

  /// Builds a link to edit a recipe or record a new iteration, optionally on a specific [branch].
  static String editRecipe(String owner, String slug, {String? branch}) {
    if (branch == null || branch.isEmpty) {
      return '/$owner/$slug/edit';
    }
    return '/$owner/$slug/edit?branch=${Uri.encodeComponent(branch)}';
  }

  /// Builds a link to a chef profile by [handle] (ADR-014, ADR-018).
  static String userProfile(String handle) => '/users/$handle';

  /// Builds a link to a chef profile by [handle]. Alias for [userProfile].
  static String user(String handle) => userProfile(handle);

  /// Builds a deep link to a specific recipe branch with URL encoding.
  static String recipeBranch(String owner, String slug, String branch) =>
      '/$owner/$slug/tree/${Uri.encodeComponent(branch)}';

  /// Builds a deep link to a specific recipe commit by hash (7..64 hex characters).
  static String commit(String owner, String slug, String hash) =>
      '/$owner/$slug/commits/$hash';

  /// Builds a link to a recipe's commit history, optionally filtered by branch.
  static String history(String owner, String slug, {String? branch}) {
    if (branch == null || branch.isEmpty) {
      return '/$owner/$slug/history';
    }
    return '/$owner/$slug/history?branch=${Uri.encodeComponent(branch)}';
  }

  /// Builds a sign-in route URL preserving return location in `?from=`.
  static String signInWithFrom(String from) =>
      '$signIn?from=${Uri.encodeComponent(from)}';

  /// Builds a sign-up route URL preserving return location in `?from=`.
  static String signUpWithFrom(String from) =>
      '$signUp?from=${Uri.encodeComponent(from)}';

  /// Reserved handles from ADR-014 and legal routes rejected as valid recipe owner handles.
  static const Set<String> reservedHandles = {
    'account-deletion',
    'admin',
    'api',
    'auth',
    'explore',
    'health',
    'login',
    'logout',
    'me',
    'null',
    'privacy',
    'profile',
    'recipes',
    'register',
    'root',
    'search',
    'settings',
    'signup',
    'system',
    'terms',
    'undefined',
    'users',
  };

  /// Returns true if [handle] is in the reserved handle list (case-insensitive).
  static bool isReservedHandle(String handle) {
    return reservedHandles.contains(handle.trim().toLowerCase());
  }

  static final RegExp _commitHashRegex = RegExp(r'^[0-9a-fA-F]{7,64}$');

  /// Validates whether [hash] is a valid 7..64 character hex commit digest.
  static bool isValidCommitHash(String hash) {
    return _commitHashRegex.hasMatch(hash);
  }
}
