# Chef Profile & Public Chef Page Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the full Chef Profile (`/profile`) and Public Chef Profile (`/users/:handle`) routes replacing `ProfilePlaceholderScreen`, featuring `ChefProfileHeader`, paginated recipe repositories, visibility filter chips, guest mode handling with 1-tap store compliance settings accessibility, reserved handle protection, and 404 handling ([ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)).

**Architecture:**
- **State Management:** Riverpod AsyncNotifier family `ChefProfileController([String? handle])` that retrieves the profile (`getMyProfile()` or `getPublicProfile(handle)`) and cursor-paginated recipes (`listMyRecipes()` or `listUserRecipes(ownerHandle: handle)`), exposing filterable recipes, cursor pagination, and pull-to-refresh.
- **Routing & Disambiguation:** `/users/:handle` (`AppRoutes.userProfilePattern` & `AppRoutes.userProfile(handle)`) distinct from static routes and `/:owner/:slug` recipes, guarding against reserved handles (e.g. `admin`, `api`, `explore`).
- **Presentation:**
  - `ChefProfileHeader`: Warm surface container displaying `GgAvatar(56)`, Fraunces display name, monospace copyable `@handle`, localized joined date ("Cooking on GastroGit since <Month Year>"), and action buttons (*New Recipe*, *Settings*) when viewing own profile.
  - `ProfileScreen`: Tab route (`/profile`) showing `GuestPromptView` for guests (retaining AppBar settings button for 1-tap store compliance) or `ChefProfileHeader` + filtered recipe list/grid with pull-to-refresh for authenticated chefs.
  - `PublicChefProfileScreen`: Route `/users/:handle` displaying the chef's public header and public `RecipeCard`s, gracefully rendering `NotFoundScreen` on reserved handles or `NotFoundFailure`.

**Tech Stack:** Flutter 3.29+, Dart 3.9+, Riverpod 2.6 (`AsyncNotifier`), GoRouter 14.8, Freezed 2.5, Intl (`DateFormat`), Alchemist (goldens), Widgetbook 3.

**Spec:** `docs/tasks/phase-4/07-chef-profile.md` (and references `ADR-014`, `ADR-016`, `ADR-017`, `ADR-018`, `ADR-019`).

## Global Constraints

- **Route Disambiguation (ADR-014 §4, ADR-018 §4):** Public chef profile URLs must use `/users/:handle` (`AppRoutes.userProfile(handle)`) to avoid collisions with root static routes and `/:owner/:slug` recipes.
- **Store Compliance & Account Settings (PROJECT_PLAN.md §8, ADR-018 §6):** From `/profile`, Settings (`theme`, `language`, `Sign out`, `Delete account`) must be reachable in 1 tap via the AppBar action for both authenticated users and guests, and via the header action button for authenticated users.
- **Reserved Handle Rejection (ADR-014 §4):** Navigating to `/users/:handle` where `handle` is one of the 19 reserved handles must render `NotFoundScreen` without firing network requests.
- **Design System Fidelity (ADR-017 §7):** `GgAvatar(size: 56)` with deterministic lane color seed; display name in `headlineMedium` Fraunces; `@handle` in monospace with tap-to-copy; joined date formatted as `"Cooking on GastroGit since <Month Year>"` (`DateFormat.yMMMM(locale)`).
- **Responsive Recipe Grid:** Displays 1 column on compact mobile viewports and 2 columns on wide viewports (`>= 600`), reusing `RecipeCard`.

## Review Focus

1. **Reserved handles rejection:** Navigating to `/users/explore`, `/users/admin`, or other reserved handles immediately renders `NotFoundScreen` without API queries.
2. **NotFoundFailure handling:** When `ProfileRepository.getPublicProfile(handle)` fails with a 404 or `NotFoundFailure`, `PublicChefProfileScreen` renders `NotFoundScreen` cleanly without crashing.
3. **Guest access & 1-tap settings:** A guest navigating to `/profile` sees `GuestPromptView` with the AppBar Settings icon interactive, allowing instant navigation to `/settings` without forced authentication.
4. **DisplayName fallback & null safety:** When `displayName` is null or empty, `ChefProfileHeader` gracefully falls back to `@handle` or capitalized handle without displaying `null` or empty strings.
5. **Own profile detection on public URL:** Navigating to `/users/{handle}` where `{handle}` matches the authenticated user displays own-profile action buttons (*New Recipe*, *Settings*) while respecting public recipe view constraints.

---

### Task 1: ARB Localizations for Chef Profile

**Files:**
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`

**Interfaces:**
- Produces:
  - English and Spanish ARB translation keys for profile titles, joined dates, copy-to-clipboard notifications, recipe filters, and empty states.

- [ ] **Step 1: Add profile translation keys to `app_en.arb` and `app_es.arb`**

Keys to add:
- `profileTitle`: "Profile" / "Perfil"
- `profilePublicTitle`: "Chef Profile" / "Perfil de chef"
- `profileCookingSince`: "Cooking on GastroGit since {date}" / "Cocinando en GastroGit desde {date}" (placeholder `date`)
- `profileCopyHandleSuccess`: "Copied @{handle} to clipboard" / "@{handle} copiado al portapapeles" (placeholder `handle`)
- `profileFilterAll`: "All ({count})" / "Todas ({count})" (placeholder `count`)
- `profileFilterPublic`: "Public ({count})" / "Públicas ({count})" (placeholder `count`)
- `profileFilterPrivate`: "Private ({count})" / "Privadas ({count})" (placeholder `count`)
- `profileEmptyRecipesTitle`: "No public recipes yet" / "Aún no hay recetas públicas"
- `profileEmptyRecipesMessage`: "This chef hasn't published any recipes yet." / "Este chef aún no ha publicado ninguna receta."
- `profileMyRecipesEmptyTitle`: "No recipes yet" / "Aún no tienes recetas"
- `profileMyRecipesEmptyMessage`: "Start your culinary journey by creating your first recipe." / "Comienza tu viaje culinario creando tu primera receta."
- `profileGuestTitle`: "Your Cook Profile" / "Tu perfil culinario"
- `profileGuestDescription`: "Sign in to see your recipe repositories, starred dishes, and culinary contributions." / "Inicia sesión para ver tus repositorios de recetas, platos destacados y contribuciones culinarias."
- `profileNotFoundTitle`: "Chef not found" / "Chef no encontrado"
- `profileNotFoundMessage`: "The chef @{handle} does not exist or may have been deleted." / "El chef @{handle} no existe o puede haber sido eliminado." (placeholder `handle`)

- [ ] **Step 2: Generate Flutter localizations**

Run: `cd app && flutter gen-l10n`
Expected: Success, generates updated `AppLocalizations`.

- [ ] **Step 3: Commit**

```bash
git add app/lib/core/l10n/arb/app_en.arb app/lib/core/l10n/arb/app_es.arb
git commit -m "feat(l10n): add localization keys for chef profile and public chef page"
```

---

### Task 2: Route Disambiguation & AppRouter Wiring

**Files:**
- Modify: `app/lib/core/routing/app_routes.dart`
- Modify: `app/lib/core/routing/app_router.dart`
- Test: `app/test/core/routing/app_router_test.dart`

**Interfaces:**
- Produces:
  - `AppRoutes.userProfilePattern = '/users/:handle'`
  - `AppRoutes.userProfile(String handle) => '/users/$handle'`
  - Router configuration mapping `AppRoutes.userProfilePattern` to `PublicChefProfileScreen` and `AppRoutes.profile` to `ProfileScreen`.

- [ ] **Step 1: Write test in `app/test/core/routing/app_router_test.dart` verifying `/users/:handle` route navigation and reserved handle rejection**

Verify that navigating to `/users/oscar` navigates without error, while navigating to `/users/admin` renders `NotFoundScreen`.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/core/routing/app_router_test.dart`
Expected: FAIL (route or screens not yet declared/wired).

- [ ] **Step 3: Update `AppRoutes` and `appRouter`**

Add `userProfilePattern` and `userProfile(handle)` in `app_routes.dart` (aliasing `user(handle)` to `userProfile(handle)`).
Wire `GoRoute(path: AppRoutes.userProfilePattern, ...)` checking `AppRoutes.isReservedHandle(handle)` in `app_router.dart`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app && flutter test test/core/routing/app_router_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/core/routing/app_routes.dart app/lib/core/routing/app_router.dart app/test/core/routing/app_router_test.dart
git commit -m "feat(routing): declare userProfile route pattern and wire router"
```

---

### Task 3: Chef Profile Controller & State

**Files:**
- Create: `app/lib/features/profile/presentation/chef_profile_controller.dart`
- Test: `app/test/features/profile/presentation/chef_profile_controller_test.dart`

**Interfaces:**
- Produces:
  - `class ChefProfileState`:
    - `required ChefProfile profile`
    - `required List<RecipeSummary> recipes`
    - `String? nextCursor`
    - `bool hasMore`
    - `bool isLoadingMore`
    - `AppFailure? loadMoreFailure`
    - `RecipeVisibilityFilter filter`
    - getters: `allCount`, `publicCount`, `privateCount`, `filteredRecipes`
  - `@riverpod class ChefProfileController extends _$ChefProfileController`:
    - `build(String? handle)`
    - `refresh()`
    - `loadNextPage()`
    - `setFilter(RecipeVisibilityFilter filter)`

- [ ] **Step 1: Write failing unit test for `ChefProfileController` in `chef_profile_controller_test.dart`**

Test scenarios:
- `build(null)` fetches `getMyProfile()` and `listMyRecipes()`, computes counts, and sets state.
- `build('oscar')` fetches `getPublicProfile('oscar')` and `listUserRecipes(ownerHandle: 'oscar')`.
- `setFilter(RecipeVisibilityFilter.publicOnly)` filters recipes correctly.
- `loadNextPage()` appends items when `hasMore` is true.
- Handles `NotFoundFailure` when chef is not found.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/features/profile/presentation/chef_profile_controller_test.dart`
Expected: FAIL (controller does not exist yet).

- [ ] **Step 3: Implement `ChefProfileController` and `ChefProfileState`**

Implement in `app/lib/features/profile/presentation/chef_profile_controller.dart` using `@freezed` and `@riverpod`.
Run code generator:
`cd app && dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app && flutter test test/features/profile/presentation/chef_profile_controller_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/profile/presentation/chef_profile_controller* app/test/features/profile/presentation/chef_profile_controller_test.dart
git commit -m "feat(profile): implement ChefProfileController and state with cursor pagination"
```

---

### Task 4: `ChefProfileHeader` Component

**Files:**
- Create: `app/lib/features/profile/presentation/widgets/chef_profile_header.dart`
- Test: `app/test/features/profile/presentation/widgets/chef_profile_header_test.dart`

**Interfaces:**
- Produces:
  - `class ChefProfileHeader extends StatelessWidget`:
    - `required ChefProfile profile`
    - `required bool isOwnProfile`
    - `VoidCallback? onSettingsTap`
    - `VoidCallback? onNewRecipeTap`
    - `int? recipeCount`

- [ ] **Step 1: Write failing widget test for `ChefProfileHeader`**

Test scenarios:
- Displays `GgAvatar(size: 56)` with initial letters from display name or handle.
- Displays `displayName` in `headlineMedium` (or handle if displayName is null).
- Displays `@handle` in monospace; tapping it copies to clipboard and shows SnackBar.
- Formats `"Cooking on GastroGit since <Month Year>"` localized date.
- When `isOwnProfile == true`, shows *New Recipe* and *Settings* buttons; tapping triggers callbacks.
- When `isOwnProfile == false`, hides *New Recipe* and *Settings* action buttons.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/features/profile/presentation/widgets/chef_profile_header_test.dart`
Expected: FAIL (`ChefProfileHeader` does not exist).

- [ ] **Step 3: Implement `ChefProfileHeader`**

Implement according to design specs:
- Surface container with subtle border (`tokens.borders.subtle`) or surface card background.
- Row with avatar + name + handle + joined date.
- Monospace `@handle` with `Clipboard.setData(ClipboardData(text: '@${profile.handle}'))` and SnackBar.
- Action button row with `GgButton` primary and secondary.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app && flutter test test/features/profile/presentation/widgets/chef_profile_header_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/profile/presentation/widgets/chef_profile_header.dart app/test/features/profile/presentation/widgets/chef_profile_header_test.dart
git commit -m "feat(profile): implement ChefProfileHeader component with clipboard copy and action buttons"
```

---

### Task 5: `ProfileScreen` (`/profile`)

**Files:**
- Create: `app/lib/features/profile/presentation/profile_screen.dart`
- Remove / Replace: `app/lib/features/profile/presentation/profile_placeholder_screen.dart`
- Test: `app/test/features/profile/presentation/profile_screen_test.dart`

**Interfaces:**
- Produces:
  - `class ProfileScreen extends ConsumerWidget`

- [ ] **Step 1: Write failing widget test for `ProfileScreen`**

Test scenarios:
- Guest state: renders `GuestPromptView(redirectUri: AppRoutes.profile)` and AppBar Settings button; tapping Settings button navigates to `/settings`.
- Authenticated state: renders `ChefProfileHeader` for current user, filter chips (`All`, `Public`, `Private`), and user's recipe cards with `showVisibility: true`.
- Tapping *New Recipe* navigates to `/recipes/new`.
- Tapping *Settings* navigates to `/settings`.
- Pull-to-refresh triggers controller refresh.
- Scrolling near bottom triggers `loadNextPage`.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/features/profile/presentation/profile_screen_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `ProfileScreen` and update router reference**

Implement `ProfileScreen` in `app/lib/features/profile/presentation/profile_screen.dart`.
Update `app_router.dart` and any imports referencing `ProfilePlaceholderScreen`. Remove obsolete placeholder file.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app && flutter test test/features/profile/presentation/profile_screen_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/profile/presentation/profile_screen.dart app/lib/core/routing/app_router.dart app/test/features/profile/presentation/profile_screen_test.dart
git commit -m "feat(profile): implement ProfileScreen with guest prompt, recipe list, and filter chips"
```

---

### Task 6: `PublicChefProfileScreen` (`/users/:handle`)

**Files:**
- Create: `app/lib/features/profile/presentation/public_chef_profile_screen.dart`
- Test: `app/test/features/profile/presentation/public_chef_profile_screen_test.dart`

**Interfaces:**
- Produces:
  - `class PublicChefProfileScreen extends ConsumerWidget`:
    - `final String handle`

- [ ] **Step 1: Write failing widget test for `PublicChefProfileScreen`**

Test scenarios:
- Navigating to `/users/oscar` renders Oscar's profile header and public recipes (`showVisibility: false`).
- When authenticated as `@oscar`, `ChefProfileHeader` indicates own profile.
- When authenticated as `@alice`, `ChefProfileHeader` indicates public profile (no edit/settings buttons).
- When chef does not exist (`NotFoundFailure`), renders `NotFoundScreen` / empty state.
- When reserved handle is provided, renders `NotFoundScreen`.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/features/profile/presentation/public_chef_profile_screen_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `PublicChefProfileScreen`**

Implement in `app/lib/features/profile/presentation/public_chef_profile_screen.dart`.
Include reserved handle validation, watching `chefProfileControllerProvider(handle)`, and rendering responsive recipe grid.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app && flutter test test/features/profile/presentation/public_chef_profile_screen_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/profile/presentation/public_chef_profile_screen.dart app/test/features/profile/presentation/public_chef_profile_screen_test.dart
git commit -m "feat(profile): implement PublicChefProfileScreen with 404 handling and public recipe grid"
```

---

### Task 7: Widgetbook Use Case, Golden Tests & Complete Verification

**Files:**
- Create: `app/widgetbook/lib/features/profile/chef_profile_use_case.dart`
- Create: `app/test/goldens/features/profile/chef_profile_golden_test.dart`

**Interfaces:**
- Produces:
  - Widgetbook use cases for `ChefProfileHeader`, `ProfileScreen` (authenticated & guest), and `PublicChefProfileScreen`.
  - Golden test suite covering `ProfileScreen` (authenticated with recipes and guest state) and `PublicChefProfileScreen` in light and dark themes.

- [ ] **Step 1: Implement Widgetbook use case in `chef_profile_use_case.dart`**

Create `app/widgetbook/lib/features/profile/chef_profile_use_case.dart` with mock repositories for Widgetbook preview.

- [ ] **Step 2: Implement Golden tests in `chef_profile_golden_test.dart`**

Create `app/test/goldens/features/profile/chef_profile_golden_test.dart` using `gastroGoldenGroup`.
Include scenarios:
- `profile_screen_authenticated` (light & dark)
- `profile_screen_guest` (light & dark)
- `public_chef_profile_screen` (light & dark)

- [ ] **Step 3: Run code generation and generate golden image files**

```powershell
cd app
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter test --update-goldens test/goldens/features/profile/chef_profile_golden_test.dart
```
Expected: PASS, golden image files generated.

- [ ] **Step 4: Run full project verification checklist**

```powershell
cd app
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test widgetbook
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
```
Expected: All checks pass with 0 errors.

- [ ] **Step 5: Commit**

```bash
git add app/widgetbook/lib/features/profile/ app/test/goldens/features/profile/
git commit -m "feat(profile): add widgetbook use case and golden tests for chef profile"
```
