# Routing & Responsive App Shell Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the responsive application shell (`AdaptiveScaffold` + `TwoPaneLayout`) and the `go_router` navigation architecture supporting deep links, path URL strategy on web, reserved handle validation, guest vs authenticated route guards, and branded placeholder screens.

**Architecture:** A top-level Riverpod-managed `GoRouter` configured with `StatefulShellRoute.indexedStack` inside an `AdaptiveScaffold` (switching between `NavigationBar`, `NavigationRail`, and extended rail across compact, medium, and expanded breakpoints). Route guards observe an `authControllerProvider` via a `Listenable` bridge, redirecting auth-only routes to `/sign-in?from=...` and guest-only routes to `/explore`. Deep link routes (`/:owner/:slug`, `tree/:branch`, `commits/:hash`, `history`) parse and validate URL parameters while reserving static top-level routes against the 19 reserved handles from ADR-014.

**Tech Stack:** Flutter 3.29+, Riverpod 2 (`riverpod_annotation`, `flutter_riverpod`), `go_router` 14+, `flutter_svg`, `alchemist` (goldens), `widgetbook`.

**Spec:** [docs/tasks/phase-3/08-routing-and-responsive-shell.md](file:///E:/dev/Projects/GastroGit/docs/tasks/phase-3/08-routing-and-responsive-shell.md)

---

## Global Constraints

- **Path URLs on Web:** Must call `usePathUrlStrategy()` via conditional import so mobile/unit test compilation succeeds without web plugins.
- **Reserved handle disambiguation (ADR-014 / ADR-018):** Static top-level routes (`/welcome`, `/sign-in`, `/sign-up`, `/explore`, `/me/recipes`, `/profile`, `/settings`, `/settings/delete-account`) must be matched before `/:owner/:slug`. `:owner` must never match any of the 19 reserved handles: `admin`, `api`, `auth`, `explore`, `health`, `login`, `logout`, `me`, `null`, `profile`, `recipes`, `register`, `root`, `search`, `settings`, `signup`, `system`, `undefined`, `users`.
- **Guest browsing first-class:** Guests can browse `/explore` and all recipe/commit/tree/history routes. Navigating to `/me/recipes` or `/profile` inside the shell displays `GuestPromptView` inline with `?from=` parameters. `/settings/delete-account` redirects to `/sign-in?from=/settings/delete-account`.
- **Responsive breakpoints (ADR-017 §7):**
  - Compact (`< 600`): bottom `NavigationBar`, single pane.
  - Medium (`600–1023`): collapsed `NavigationRail`, single pane with centered max-width container (`1200`).
  - Expanded (`>= 1024`): extended `NavigationRail` with `BrandAssets.wordmarkLight`/`Dark` + symbol header, and `TwoPaneLayout` (380 px list pane + 1 px divider + flexible detail pane).
- **Keyboard shortcuts:** Web and desktop support `Alt+1`, `Alt+2`, `Alt+3` to switch top-level tabs.
- **Shell hosts:** `AdaptiveScaffold` wraps the screen body in `OfflineBannerHost` and `EnvRibbon`.

---

## Review Focus

1. **Branch names with slashes (e.g. `exp/more-pepper`):** Encoded as `exp%2Fmore-pepper` in URI, must be cleanly decoded by the router to `exp/more-pepper`.
2. **Reserved handle collision in recipe routes (e.g. `/admin/carbonara`):** Route guard must identify `admin` as reserved and direct to `NotFoundScreen` rather than rendering a recipe detail for a non-existent reserved user.
3. **Deep link redirection preserving `?from=` query parameter:** A guest navigating directly to `/settings/delete-account` must redirect to `/sign-in?from=%2Fsettings%2Fdelete-account`. When authenticated, `/sign-in?from=...` must redirect to the original destination.
4. **Invalid commit hash format in deep links (e.g. `/oscar/carbonara/commits/xyz` or hash length < 7 or > 64 hex characters):** Must route to `NotFoundScreen` instead of crashing placeholder widgets.
5. **Keyboard shortcut handling across web/desktop vs mobile:** Shortcuts `Alt+1..3` should only trigger tab changes and not disrupt text input or fire unexpectedly.

---

### Task 1: Package Dependencies & Web URL Strategy

**Files:**
- Modify: `app/pubspec.yaml`
- Create: `app/lib/core/routing/url_strategy.dart`
- Create: `app/lib/core/routing/url_strategy_stub.dart`
- Create: `app/lib/core/routing/url_strategy_web.dart`
- Modify: `app/lib/bootstrap.dart`
- Test: `app/test/core/routing/url_strategy_test.dart`

**Interfaces:**
- Produces: `void configureAppUrlStrategy()`

- [ ] **Step 1: Write test for URL strategy execution**

```dart
// app/test/core/routing/url_strategy_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/routing/url_strategy.dart';

void main() {
  test('configureAppUrlStrategy executes without throwing on non-web platforms', () {
    expect(configureAppUrlStrategy, returnsNormally);
  });
}
```

- [ ] **Step 2: Add `go_router: ^14.8.1` to `pubspec.yaml` and run `flutter pub get`**

Add `go_router: ^14.8.1` under `dependencies` in `app/pubspec.yaml`.
Run: `cd app; flutter pub get`

- [ ] **Step 3: Implement `url_strategy_stub.dart`, `url_strategy_web.dart`, and `url_strategy.dart`**

`url_strategy_stub.dart`:
```dart
void configureUrlStrategy() {
  // No-op on mobile/desktop/testing environments.
}
```

`url_strategy_web.dart`:
```dart
import 'package:flutter_web_plugins/url_strategy.dart';

void configureUrlStrategy() {
  usePathUrlStrategy();
}
```

`url_strategy.dart`:
```dart
import 'url_strategy_stub.dart' if (dart.library.js_interop) 'url_strategy_web.dart' as impl;

void configureAppUrlStrategy() {
  impl.configureUrlStrategy();
}
```

Update `app/lib/bootstrap.dart` to call `configureAppUrlStrategy()` inside `bootstrapApp()`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/core/routing/url_strategy_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/pubspec.yaml app/pubspec.lock app/lib/core/routing/url_strategy* app/lib/bootstrap.dart app/test/core/routing/url_strategy_test.dart
git commit -m "feat(routing): add go_router dependency and web path url strategy"
```

---

### Task 2: Responsive Shell Components (`MaxWidthBox`, `TwoPaneLayout`, `AdaptiveScaffold`)

**Files:**
- Create: `app/lib/design_system/layout/max_width_box.dart`
- Create: `app/lib/design_system/layout/two_pane_layout.dart`
- Create: `app/lib/design_system/layout/adaptive_scaffold.dart`
- Modify: `app/lib/design_system/design_system.dart`
- Test: `app/test/core/routing/adaptive_scaffold_test.dart`
- Test: `app/test/core/routing/two_pane_layout_test.dart`

**Interfaces:**
- Produces:
  - `class MaxWidthBox extends StatelessWidget`: receives `maxWidth = 1200.0`, `padding`, `child`.
  - `class TwoPaneLayout extends StatelessWidget`: receives `primary`, `secondary`, `primaryWidth = 380.0`, `emptySecondary`.
  - `class AdaptiveScaffoldDestination`: value object with `label`, `icon`, `selectedIcon`.
  - `class AdaptiveScaffold extends StatelessWidget`: receives `currentIndex`, `onDestinationSelected`, `destinations`, `body`.

- [ ] **Step 1: Write failing tests for layout widgets**

In `app/test/core/routing/adaptive_scaffold_test.dart`:
- Viewport `390x844` renders `NavigationBar` and no `NavigationRail`.
- Viewport `800x1024` renders collapsed `NavigationRail` (`extended == false`) and no `NavigationBar`.
- Viewport `1280x800` renders extended `NavigationRail` (`extended == true`) with brand wordmark and symbol.
- Alt+1, Alt+2, Alt+3 trigger `onDestinationSelected(0)`, `(1)`, `(2)`.

In `app/test/core/routing/two_pane_layout_test.dart`:
- Compact (<600) and Medium (600-1023) viewports render only `primary` when `secondary` is null, or `secondary` when primary is omitted/detail selected.
- Expanded (>=1024) viewport renders both `primary` and `secondary` side-by-side separated by a 1 px divider.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/core/routing/adaptive_scaffold_test.dart test/core/routing/two_pane_layout_test.dart`
Expected: FAIL (files do not exist)

- [ ] **Step 3: Implement `MaxWidthBox`, `TwoPaneLayout`, and `AdaptiveScaffold`**

1. `max_width_box.dart`:
   - Enforces max width `GastroBreakpoints.maxContentWidth` (1200 dp) centered in a `BoxConstraints` / `ConstrainedBox`.
   - Includes horizontal responsive padding (default `GastroSpacing.md`).

2. `two_pane_layout.dart`:
   - Checks `WindowSize.of(context)`.
   - If `WindowSize.compact` or `WindowSize.medium`, returns `secondary ?? primary`.
   - If `WindowSize.expanded`, returns `Row(children: [SizedBox(width: primaryWidth, child: primary), VerticalDivider(width: 1, color: theme.colorScheme.outlineVariant), Expanded(child: secondary ?? emptySecondary ?? const SizedBox.shrink())])`.

3. `adaptive_scaffold.dart`:
   - Wraps child in `Shortcuts` and `Actions` handling `Alt+1` (tab 0), `Alt+2` (tab 1), `Alt+3` (tab 2).
   - If `WindowSize.compact`: `Scaffold(bottomNavigationBar: NavigationBar(...), body: EnvRibbon(child: OfflineBannerHost(child: body)))`.
   - If `WindowSize.medium`: `Scaffold(body: EnvRibbon(child: OfflineBannerHost(child: Row(children: [NavigationRail(extended: false, ...), VerticalDivider(width: 1), Expanded(child: MaxWidthBox(child: body))]))))`.
   - If `WindowSize.expanded`: `Scaffold(body: EnvRibbon(child: OfflineBannerHost(child: Row(children: [NavigationRail(extended: true, leading: _BrandHeader(), ...), VerticalDivider(width: 1), Expanded(child: body)]))))`.
   - `_BrandHeader` renders `SvgPicture.asset(isDark ? BrandAssets.wordmarkDark : BrandAssets.wordmarkLight)` and symbol.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd app; flutter test test/core/routing/adaptive_scaffold_test.dart test/core/routing/two_pane_layout_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/design_system/layout/ app/lib/design_system/design_system.dart app/test/core/routing/adaptive_scaffold_test.dart app/test/core/routing/two_pane_layout_test.dart
git commit -m "feat(design-system): implement MaxWidthBox, TwoPaneLayout and AdaptiveScaffold"
```

---

### Task 3: Auth State Contract & GuestPromptView

**Files:**
- Create: `app/lib/features/auth/domain/auth_state.dart`
- Create: `app/lib/features/auth/presentation/auth_controller.dart`
- Create: `app/lib/features/auth/presentation/widgets/guest_prompt_view.dart`
- Test: `app/test/features/auth/presentation/widgets/guest_prompt_view_test.dart`

**Interfaces:**
- Produces:
  - `sealed class AuthState`: `AuthState.initializing()`, `AuthState.guest()`, `AuthState.authenticated({required String handle, String? displayName, String? email})`.
  - `authControllerProvider`: `NotifierProvider<AuthController, AuthState>`.
  - `class GuestPromptView extends StatelessWidget`: receives `title`, `description`, `redirectPath`, `onSignIn`, `onSignUp`.

- [ ] **Step 1: Write test for `GuestPromptView`**

Verify that:
- `GuestPromptView` renders `BrandAssets.illustrationWelcome` or illustration.
- Displays the custom or default pitch and title.
- Tapping *Sign In* or *Create Account* buttons calls provided callbacks or triggers navigation with `?from=` destination parameter.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/auth/presentation/widgets/guest_prompt_view_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement `auth_state.dart`, `auth_controller.dart`, and `guest_prompt_view.dart`**

`auth_state.dart`:
```dart
sealed class AuthState {
  const AuthState();
  const factory AuthState.initializing() = AuthInitializing;
  const factory AuthState.guest() = AuthGuest;
  const factory AuthState.authenticated({
    required String handle,
    String? displayName,
    String? email,
  }) = AuthAuthenticated;

  bool get isAuthenticated => this is AuthAuthenticated;
  bool get isGuest => this is AuthGuest;
  bool get isInitializing => this is AuthInitializing;
}
```

`auth_controller.dart`:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState.guest();

  void setAuthenticated({required String handle, String? displayName, String? email}) {
    state = AuthState.authenticated(handle: handle, displayName: displayName, email: email);
  }

  void setGuest() {
    state = const AuthState.guest();
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);
```

`guest_prompt_view.dart`:
- Renders `GgIllustration(BrandAssets.illustrationWelcome, height: 180)`
- Headline text and pitch description
- Primary `GgButton` for "Sign in"
- Outlined `GgButton` for "Create account"
- Accepts `redirectUri` so clicking buttons navigates to `/sign-in?from=${Uri.encodeComponent(redirectUri)}` and `/sign-up?from=...`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/auth/presentation/widgets/guest_prompt_view_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/auth/ app/test/features/auth/
git commit -m "feat(auth): implement AuthState, AuthController and GuestPromptView"
```

---

### Task 4: Branded Placeholder Screens & NotFoundScreen

**Files:**
- Create: `app/lib/core/routing/not_found_screen.dart`
- Create: `app/lib/features/explore/presentation/explore_shell_placeholder_screen.dart`
- Create: `app/lib/features/recipes/presentation/my_recipes_placeholder_screen.dart`
- Create: `app/lib/features/recipes/presentation/recipe_detail_placeholder_screen.dart`
- Create: `app/lib/features/recipes/presentation/commit_detail_placeholder_screen.dart`
- Create: `app/lib/features/recipes/presentation/recipe_history_placeholder_screen.dart`
- Create: `app/lib/features/profile/presentation/profile_placeholder_screen.dart`
- Test: `app/test/core/routing/placeholder_screens_test.dart`

**Interfaces:**
- Produces:
  - `NotFoundScreen({super.key, this.path})`
  - `ExploreShellPlaceholderScreen({super.key})`
  - `MyRecipesPlaceholderScreen({super.key})` (checks `authControllerProvider`: shows `GuestPromptView` if guest, empty recipes view if signed in)
  - `RecipeDetailPlaceholderScreen({super.key, required this.owner, required this.slug, this.branch})`
  - `CommitDetailPlaceholderScreen({super.key, required this.owner, required this.slug, required this.hash})`
  - `RecipeHistoryPlaceholderScreen({super.key, required this.owner, required this.slug, this.branch})`
  - `ProfilePlaceholderScreen({super.key})` (checks `authControllerProvider`: shows `GuestPromptView` + settings button if guest, profile card + settings button if signed in)

- [ ] **Step 1: Write test for placeholder screens and 404**

Test that:
- `NotFoundScreen` renders `GgEmptyState` with `BrandAssets.illustrationNotFound` and a button to return home `/explore`.
- `RecipeDetailPlaceholderScreen` shows `owner`, `slug`, and `branch`.
- `CommitDetailPlaceholderScreen` displays `CommitHash` widget with the hash.
- `MyRecipesPlaceholderScreen` renders `GuestPromptView` when `AuthState.guest` and empty state when `AuthState.authenticated`.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/core/routing/placeholder_screens_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement placeholder screens and `NotFoundScreen`**

Build the widgets using GastroGit design system components (`GgEmptyState`, `GgButton`, `GgCard`, `CommitHash`, `BranchPill`, `RecipeAddress`).

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/core/routing/placeholder_screens_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/core/routing/not_found_screen.dart app/lib/features/ app/test/core/routing/placeholder_screens_test.dart
git commit -m "feat(routing): implement NotFoundScreen and shell placeholder screens"
```

---

### Task 5: App Routes, Router Refresh Notifier, GoRouter Setup & App Wiring

**Files:**
- Create: `app/lib/core/routing/app_routes.dart`
- Create: `app/lib/core/routing/router_refresh_notifier.dart`
- Create: `app/lib/core/routing/app_router.dart`
- Modify: `app/lib/app.dart`
- Test: `app/test/core/routing/app_router_test.dart`

**Interfaces:**
- Produces:
  - `abstract final class AppRoutes`:
    - Constants: `welcome = '/welcome'`, `signIn = '/sign-in'`, `signUp = '/sign-up'`, `explore = '/explore'`, `myRecipes = '/me/recipes'`, `profile = '/profile'`, `settings = '/settings'`, `deleteAccount = '/settings/delete-account'`, `recipePattern = '/:owner/:slug'`, `recipeBranchPattern = '/:owner/:slug/tree/:branch'`, `commitPattern = '/:owner/:slug/commits/:hash'`, `historyPattern = '/:owner/:slug/history'`.
    - Builders: `recipe(String owner, String slug)`, `recipeBranch(String owner, String slug, String branch)`, `commit(String owner, String slug, String hash)`, `history(String owner, String slug, {String? branch})`.
    - Reserved handles check: `static bool isReservedHandle(String handle)`.
    - Hex hash validation: `static bool isValidCommitHash(String hash)`.
  - `class RouterRefreshNotifier extends ChangeNotifier`: listens to `authControllerProvider`.
  - `appRouterProvider`: `Provider<GoRouter>`.

- [ ] **Step 1: Write comprehensive router tests (`app_router_test.dart`)**

Test the 6 required scenarios from Task 08 Section 5:
1. Navigating to `/` redirects to `/explore`.
2. Deep link `/oscar/carbonara-clasica/commits/a3f8a80` resolves to `CommitDetailPlaceholderScreen` with `owner = 'oscar'`, `slug = 'carbonara-clasica'`, `hash = 'a3f8a80'`.
3. Branch with slash `/oscar/carbonara-clasica/tree/exp%2Fmore-pepper` decodes `branch = 'exp/more-pepper'`.
4. Unknown path `/unknown/path/xyz` or reserved owner `/admin/foo` or invalid commit hash renders `NotFoundScreen` (404).
5. Guest visiting `/me/recipes` sees `GuestPromptView`; tapping *Sign in* navigates to `/sign-in?from=%2Fme%2Frecipes`.
6. Signed-in user visiting `/sign-in?from=%2Fme%2Frecipes` redirects to `/me/recipes`.
7. Guest visiting `/settings/delete-account` redirects to `/sign-in?from=%2Fsettings%2Fdelete-account`.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/core/routing/app_router_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement `app_routes.dart`, `router_refresh_notifier.dart`, `app_router.dart`, and update `app.dart`**

1. `app_routes.dart`:
   - Contains route string paths, named routes, and builder helpers with proper `Uri.encodeComponent` / `Uri.decodeComponent`.
   - Validates handles against the 19 reserved handles list.
   - Validates commit hashes (7 to 64 hex characters, `^[0-9a-fA-F]{7,64}$`).

2. `router_refresh_notifier.dart`:
   - Implements `Listenable`. Listens to Riverpod `ref.listen<AuthState>(authControllerProvider, ...)`. Calls `notifyListeners()`.

3. `app_router.dart`:
   - Configures `GoRouter`:
     - `refreshListenable: RouterRefreshNotifier(ref)`
     - `initialLocation: AppRoutes.explore`
     - Global `redirect` logic:
       - `/` -> `/explore`
       - If authenticated and on `/welcome` or `/sign-in` or `/sign-up`: redirect to `state.uri.queryParameters['from'] ?? AppRoutes.explore`
       - If guest and on `/settings/delete-account`: redirect to `/sign-in?from=${Uri.encodeComponent(state.uri.toString())}`
     - Routes:
       - Static guest routes: `/welcome`, `/sign-in`, `/sign-up`
       - Static settings routes: `/settings`, `/settings/delete-account`
       - `StatefulShellRoute.indexedStack`:
         - Branches:
           - Branch 0: `/explore` -> `ExploreShellPlaceholderScreen`
           - Branch 1: `/me/recipes` -> `MyRecipesPlaceholderScreen`
           - Branch 2: `/profile` -> `ProfilePlaceholderScreen`
         - Builder wraps in `AdaptiveScaffold`.
       - Dynamic recipe routes with reserved-handle checks:
         - `/:owner/:slug/commits/:hash`
         - `/:owner/:slug/tree/:branch`
         - `/:owner/:slug/history`
         - `/:owner/:slug`
         - If `AppRoutes.isReservedHandle(owner)` or invalid hash -> redirect or return `NotFoundScreen`.
     - `errorBuilder: (context, state) => NotFoundScreen(path: state.uri.toString())`.

4. `app.dart`:
   - Replace `home: const _AppShellHome()` with `MaterialApp.router(routerConfig: ref.watch(appRouterProvider), ...)`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/core/routing/app_router_test.dart`
Expected: PASS

- [ ] **Step 5: Run all existing tests to ensure no regressions**

Run: `cd app; flutter test --exclude-tags golden`
Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add app/lib/core/routing/ app/lib/app.dart app/test/core/routing/
git commit -m "feat(routing): implement GoRouter navigation shell and deep link routing"
```

---

### Task 6: Widgetbook Use Cases & Golden Tests

**Files:**
- Create: `app/widgetbook/lib/layout/adaptive_scaffold_use_case.dart`
- Create: `app/widgetbook/lib/layout/two_pane_layout_use_case.dart`
- Create: `app/test/goldens/design_system/layout/adaptive_scaffold_golden_test.dart`

**Interfaces:**
- Produces:
  - Widgetbook use-cases for `AdaptiveScaffold` and `TwoPaneLayout`.
  - Golden tests capturing `AdaptiveScaffold` across Compact (390 px), Medium (768 px), and Expanded (1280 px) in Light and Dark themes.

- [ ] **Step 1: Write Widgetbook use case files**

Create `app/widgetbook/lib/layout/adaptive_scaffold_use_case.dart` and `two_pane_layout_use_case.dart` annotated with `@widgetbook.UseCase`.
Run build_runner in widgetbook:
`cd app/widgetbook; dart run build_runner build -d`

- [ ] **Step 2: Write Golden test in `app/test/goldens/design_system/layout/adaptive_scaffold_golden_test.dart`**

Using `alchemist`:
- Test scenarios for `AdaptiveScaffold`:
  - `Compact (390x844)` in Light and Dark.
  - `Medium (768x1024)` in Light and Dark.
  - `Expanded (1280x800)` in Light and Dark.

- [ ] **Step 3: Run golden test to generate/verify goldens**

Run: `cd app; flutter test test/goldens/design_system/layout/adaptive_scaffold_golden_test.dart --update-goldens` (if generating) and `flutter test --tags golden`.
Expected: PASS

- [ ] **Step 4: Commit**

```bash
git add app/widgetbook/ app/test/goldens/design_system/layout/
git commit -m "test(layout): add widgetbook use cases and golden tests for AdaptiveScaffold"
```

---

### Task 7: Full Verification Checklist

**Files:** None (verification step)

- [ ] **Step 1: Run `flutter analyze` across `app` and `app/widgetbook`**

Run: `cd app; flutter analyze`
Expected: "No issues found!"

- [ ] **Step 2: Run all unit and widget tests**

Run: `cd app; flutter test --exclude-tags golden`
Expected: All tests pass.

- [ ] **Step 3: Run golden tests**

Run: `cd app; flutter test --tags golden`
Expected: All golden tests pass.

- [ ] **Step 4: Verify git status is clean and ready**

Run: `git status`
Expected: Working tree clean.
