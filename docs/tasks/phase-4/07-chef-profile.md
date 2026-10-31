# Task 07 — Chef Profile & Public Chef Page (`/profile`, `/users/:handle`)

- **Phase:** Phase 4 — MVP Features in the App
- **Area:** `app/lib/features/profile`
- **Decision Record:** [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)
- **Depends On:** [Task 01](01-culinary-domain-services-and-repositories.md), [Task 02](02-explore-and-my-recipes.md)
- **Suggested Branch:** `feat/app-chef-profile`

---

## 1. Objective

Replace `ProfilePlaceholderScreen` (`/profile`) and add the public chef profile route (`/users/:handle`) so users can:
1. View their own **Chef Profile (`/profile`)**:
   - Displays `GgAvatar(size: 56)`, display name (`Fraunces`), `@handle` (`tokens.mono`), joined date, quick links to **Settings (`/settings`)** (appearance, language, sign out, **delete account**), and the chef's paginated recipe repositories (with Public/Private filter chips and a *New Recipe* button).
   - When viewed as a guest, displays `GuestPromptView` while keeping the AppBar **Settings** button accessible so guests can still change theme and language ([ADR-018 §6](../../decisions/018-flutter-app-shell-architecture.md)).
2. View any chef's **Public Profile (`/users/:handle`)** when tapping a `ChefChip` or `RecipeAddress` owner handle from Explore, Recipe View, or History:
   - Fetches `GET /api/v1/users/{handle}` and `GET /api/v1/users/{handle}/recipes` (cursor-paginated).
   - Renders the chef's header and public recipe cards (`RecipeCard`).

---

## 2. Constraints

1. **Route Disambiguation (`AppRoutes`):**
   - Public chef profiles use `/users/:handle` (`AppRoutes.userProfile(handle)`) so they never collide with static top-level routes or `/:owner/:slug` two-segment recipe URLs.
2. **Store Compliance Accessibility (PROJECT_PLAN.md §8):**
   - From `/profile`, **Settings** (`theme`, `language`, `Sign out`, and **`Delete account`**) is always reachable in 1 tap via the AppBar action and profile header button.

---

## 3. Files to Create / Modify

```text
app/lib/features/profile/
├── presentation/
│   ├── chef_profile_controller.dart                 # @riverpod family controller for own profile & public /users/:handle
│   ├── profile_screen.dart                          # replaces ProfilePlaceholderScreen (/profile)
│   ├── public_chef_profile_screen.dart              # /users/:handle screen
│   └── widgets/
│       └── chef_profile_header.dart                 # GgAvatar(56), displayName, @handle, joined date, recipe count / actions

app/lib/core/routing/
├── app_routes.dart                                  # add userProfilePattern = '/users/:handle' & AppRoutes.userProfile(handle)
└── app_router.dart                                  # wire ProfileScreen & PublicChefProfileScreen
app/widgetbook/lib/features/profile/
└── chef_profile_use_case.dart
app/test/features/profile/presentation/
├── profile_screen_test.dart
└── public_chef_profile_screen_test.dart
app/test/goldens/features/profile/
└── chef_profile_golden_test.dart
```

---

## 4. Detailed Specifications

### 4.1 `ChefProfileHeader`
- Props: `ChefProfile profile`, `bool isOwnProfile`, `VoidCallback? onSettingsTap`, `VoidCallback? onNewRecipeTap`.
- Layout inside a warm surface container:
  - `GgAvatar(name: profile.displayName, seed: profile.handle, size: 56)`
  - `profile.displayName` (`headlineMedium` Fraunces)
  - `@${profile.handle}` (`tokens.mono`, copyable on tap)
  - `"Cooking on GastroGit since <Month Year>"` (`DateFormat.yMMMM(locale)`)
  - When `isOwnProfile`: action buttons for *New Recipe* (`GgButton.primary`) and *Settings* (`GgButton.secondary`).

### 4.2 `ProfileScreen` (`/profile`)
- Watches `authControllerProvider`:
  - Guest: `Scaffold` with Settings icon button in `AppBar` and `GuestPromptView(redirectUri: AppRoutes.profile, ...)` body.
  - Authenticated: renders `ChefProfileHeader` + paginated list/grid of the user's recipes (reusing `RecipeCard(showVisibility: true)` from Task 02) with pull-to-refresh and cursor pagination.

### 4.3 `PublicChefProfileScreen` (`/users/:handle`)
- Validates `!AppRoutes.isReservedHandle(handle)` (renders `NotFoundScreen` if reserved).
- Fetches `ProfileRepository.getPublicProfile(handle)` and `RecipesRepository.listUserRecipes(ownerHandle: handle)` in parallel.
- If `404 NotFoundFailure` → renders `NotFoundScreen`.
- Renders `ChefProfileHeader(isOwnProfile: currentUser?.handle == handle)` + the chef's public recipes (`RecipeCard(showVisibility: false)`).

---

## 5. Required Tests

1. **`profile_screen_test`:**
   - Guest sees `GuestPromptView` and can tap the AppBar Settings icon to navigate to `/settings`.
   - Authenticated user (`@oscar`) sees `ChefProfileHeader`, their public & private recipes, and can navigate to `/settings` and `/recipes/new`.
2. **`public_chef_profile_screen_test`:**
   - Navigating to `/users/oscar` renders Oscar's profile header and public recipes (`Carbonara Clásica`, `Cacio e Pepe`).
   - Navigating to `/users/unknown-chef` (when repository returns `NotFoundFailure`) renders `NotFoundScreen` / `GgEmptyState(notFound)`.
3. **Goldens (`chef_profile_golden_test`):**
   - `ProfileScreen` (authenticated with recipes + guest state) and `PublicChefProfileScreen` in light + dark.

---

## 6. Verification Checklist

```powershell
cd app
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
```

- [ ] Tapping `@oscar` on any recipe card or commit opens `/users/oscar`, and `/profile` displays the signed-in chef's profile and recipes.
