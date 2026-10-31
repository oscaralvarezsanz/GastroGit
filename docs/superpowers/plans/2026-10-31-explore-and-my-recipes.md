# Explore & My Recipes Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the production Explore feed (`/explore`) and My Recipes (`/me/recipes`) screens with responsive 1/2-column grid, infinite cursor pagination, debounce search, client-side visibility filter, guest prompts, and reusable `RecipeCard` widget backed by `ExploreRepository` and `RecipesRepository`.

**Architecture:** 
- Presentation layer: Reusable domain widget `RecipeCard` built with `GgCard`, monospace `RecipeAddress`, `ChefChip`, `VisibilityBadge`, and `RelativeTimeFormatter`.
- State layer: Riverpod AsyncNotifiers (`ExploreController`, `MyRecipesController`) managing cursor pagination, debounced query, loading states, and inline failure recovery.
- Responsive layout: Single-column on compact viewports (`< 600`), 2-column adaptive grid on medium/expanded (`>= 600`), with MaxWidthBox constraints and 200% text scale overflow resilience.
- Routing: Replace placeholder shell screens (`ExploreShellPlaceholderScreen`, `MyRecipesPlaceholderScreen`) in `app_router.dart` with production screens and deep link navigation.

**Tech Stack:** Flutter 3.29+, Dart 3.9+, Riverpod 2.6 (`@riverpod`, `AsyncNotifier`), GoRouter 14.8, Freezed 2.5, Alchemist (goldens), Widgetbook.

**Spec:** `docs/tasks/phase-4/02-explore-and-my-recipes.md` (and references `ADR-016`, `ADR-017`, `ADR-018`, `ADR-019`).

## Global Constraints

- **Kitchen-First, Git Under the Hood (ADR-019 §1):** Primary card heading is culinary dish title (`headlineSmall` / Fraunces), monospace `owner/slug` (`RecipeAddress`) sits above as a quiet margin note.
- **Cursor Pagination Resilience (ADR-016, ADR-019 §2):** Scroll trigger at within 200 px of list bottom; no-ops when `!hasMore || isLoadingMore`; failure during pagination keeps existing items and displays compact inline retry row (`GgErrorState.compact`) without wiping loaded items.
- **Responsive Grid (ADR-017 §7):** Compact (`< 600`): single-column list. Medium/Expanded (`>= 600`): 2-column responsive layout (`maxCrossAxisExtent: 560`) bounded by `MaxWidthBox`.
- **Text Scalability:** All cards and screens must survive `TextScaler.linear(2.0)` on a 375×667 viewport without overflow.
- **Guest-Aware:** `/explore` is public and accessible without authentication. `/me/recipes` displays `GuestPromptView(redirectUri: AppRoutes.myRecipes)` for unauthenticated/guest users.

## Review Focus

1. **Inline pagination failure recovery:** When `loadNextPage()` fails on page 2, previously loaded items stay intact on screen and an inline compact retry button is rendered at the list bottom.
2. **Search debounce timing & empty query reset:** Typing `"carbonara"` debounces for 300 ms before querying `ExploreRepository.exploreRecipes(query: "carbonara")`; clearing the input resets immediately or after debounce back to page 1 of all recipes.
3. **Card interaction routing:** Tapping anywhere on `RecipeCard` navigates to `/:owner/:slug`, but tapping specifically on `ChefChip` or `ownerHandle` triggers `onOwnerTap` to `/users/:owner` without triggering card navigation.
4. **My Recipes filter chip counts & badge states:** Switching filter between All, Public, and Private immediately filters the view without dropping pagination state or failing when counts are 0.
5. **No infinite scroll bounce loop:** When `hasMore == false` or `isLoadingMore == true`, scroll notifications never dispatch duplicate network requests.

---

### Task 1: ARB Localizations & Route Definition

**Files:**
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`
- Modify: `app/lib/core/routing/app_routes.dart`

**Interfaces:**
- Produces:
  - ARB keys: `exploreSearchHint`, `exploreEmptyTitle`, `exploreEmptyMessage`, `emptySearchTitle`, `emptyMyRecipesTitle`, `actionNewRecipe`, `filterAll`, `filterPublic`, `filterPrivate`, `loadMoreError`.
  - `AppRoutes.newRecipe`: `static const String newRecipe = '/recipes/new';`
  - `AppRoutes.user`: `static String user(String handle) => '/users/$handle';`

- [ ] **Step 1: Add new ARB keys to `app_en.arb` and `app_es.arb`**
- [ ] **Step 2: Add `newRecipe` and `user` helper to `AppRoutes`**
- [ ] **Step 3: Run `flutter gen-l10n` and verify generation passes**
- [ ] **Step 4: Commit**

```bash
git add app/lib/core/l10n/arb/app_en.arb app/lib/core/l10n/arb/app_es.arb app/lib/core/routing/app_routes.dart
git commit -m "feat(l10n): add explore and my recipes localized strings and routes"
```

---

### Task 2: `RecipeCard` Component & Unit Tests

**Files:**
- Create: `app/lib/features/recipes/presentation/widgets/recipe_card.dart`
- Create: `app/test/features/recipes/presentation/recipe_card_test.dart`

**Interfaces:**
- Consumes: `RecipeSummary`, `RecipeAddress`, `VisibilityBadge`, `ChefChip`, `RelativeTimeFormatter`, `GgCard`.
- Produces:
  - `RecipeCard`: `const RecipeCard({required RecipeSummary recipe, bool showVisibility = false, VoidCallback? onTap, VoidCallback? onOwnerTap, super.key})`

- [ ] **Step 1: Write failing unit tests for `RecipeCard` in `recipe_card_test.dart`**
  - Verify dish title renders with `headlineSmall` style.
  - Verify `RecipeAddress` renders owner handle and slug.
  - Verify `VisibilityBadge` renders when `showVisibility: true` and is omitted when `false`.
  - Verify description renders when present, omitted when null.
  - Verify `ChefChip` and relative time are rendered.
  - Verify card `onTap` and owner `onOwnerTap` callbacks.
  - Verify `TextScaler.linear(2.0)` on 375×667 does not cause RenderFlex overflow.
- [ ] **Step 2: Run test to verify failure**
- [ ] **Step 3: Implement `RecipeCard` in `app/lib/features/recipes/presentation/widgets/recipe_card.dart`**
- [ ] **Step 4: Run test to verify it passes**
- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/widgets/recipe_card.dart app/test/features/recipes/presentation/recipe_card_test.dart
git commit -m "feat(recipes): implement reusable RecipeCard component with a11y and text scale resilience"
```

---

### Task 3: `ExploreController` & Unit Tests

**Files:**
- Create: `app/lib/features/explore/presentation/explore_controller.dart`
- Create: `app/test/features/explore/presentation/explore_controller_test.dart`

**Interfaces:**
- Consumes: `ExploreRepository`, `exploreRepositoryProvider`, `CursorPage<RecipeSummary>`, `AppFailure`.
- Produces:
  - `ExploreFeedState`: Freezed class `{String query, List<RecipeSummary> items, String? nextCursor, bool hasMore, bool isLoadingMore, AppFailure? loadMoreFailure}`.
  - `ExploreController`: `@riverpod class ExploreController extends _$ExploreController` with `setQuery(String q)`, `refresh()`, `loadNextPage()`.

- [ ] **Step 1: Write failing unit tests in `explore_controller_test.dart`**
  - Verify initial load fetches recipes with empty query.
  - Verify `setQuery` resets items and loads new query results.
  - Verify `refresh` reloads current query.
  - Verify `loadNextPage` appends new items and updates `nextCursor`.
  - Verify `loadNextPage` sets `loadMoreFailure` on error while keeping existing items.
  - Verify `loadNextPage` does nothing when `!hasMore` or `isLoadingMore`.
- [ ] **Step 2: Run test to verify failure**
- [ ] **Step 3: Implement `ExploreFeedState` and `ExploreController`**
- [ ] **Step 4: Run `dart run build_runner build --delete-conflicting-outputs` to generate Riverpod code**
- [ ] **Step 5: Run tests to verify they pass**
- [ ] **Step 6: Commit**

```bash
git add app/lib/features/explore/presentation/explore_controller* app/test/features/explore/presentation/explore_controller_test.dart
git commit -m "feat(explore): implement ExploreController with query debouncing and cursor pagination"
```

---

### Task 4: `ExploreScreen` & Router Integration

**Files:**
- Create: `app/lib/features/explore/presentation/explore_screen.dart`
- Modify: `app/lib/core/routing/app_router.dart`
- Create: `app/test/features/explore/presentation/explore_screen_test.dart`

**Interfaces:**
- Consumes: `exploreControllerProvider`, `ExploreFeedState`, `RecipeCard`, `GgSearchField`, `GgSkeletonList`, `GgEmptyState`, `GgErrorState`.
- Produces:
  - `ExploreScreen`: `const ExploreScreen({super.key})`

- [ ] **Step 1: Write failing widget tests in `explore_screen_test.dart`**
  - Skeletons shown during initial loading.
  - Initial load renders recipe cards from repository.
  - Typing in search field invokes search debounced and updates list.
  - Empty search query shows `GgEmptyState` with Clear button; tapping Clear resets.
  - Empty explore feed shows `exploreEmptyTitle` / `exploreEmptyMessage`.
  - Initial load error shows `GgErrorState` with retry.
  - Scrolling near bottom triggers `loadNextPage()`.
  - Inline pagination error displays compact retry row without wiping items.
  - Tapping card navigates to recipe deep link.
- [ ] **Step 2: Run test to verify failure**
- [ ] **Step 3: Implement `ExploreScreen` in `app/lib/features/explore/presentation/explore_screen.dart`**
- [ ] **Step 4: Update `app_router.dart` to use `ExploreScreen` instead of `ExploreShellPlaceholderScreen`**
- [ ] **Step 5: Run tests to verify they pass**
- [ ] **Step 6: Commit**

```bash
git add app/lib/features/explore/presentation/explore_screen.dart app/lib/core/routing/app_router.dart app/test/features/explore/presentation/explore_screen_test.dart
git commit -m "feat(explore): implement ExploreScreen with responsive grid, debounce search and pagination"
```

---

### Task 5: `MyRecipesController` & Unit Tests

**Files:**
- Create: `app/lib/features/recipes/presentation/controllers/my_recipes_controller.dart`
- Create: `app/test/features/recipes/presentation/controllers/my_recipes_controller_test.dart`

**Interfaces:**
- Consumes: `RecipesRepository`, `recipesRepositoryProvider`, `CursorPage<RecipeSummary>`, `AppFailure`.
- Produces:
  - `RecipeVisibilityFilter`: enum `{ all, publicOnly, privateOnly }`.
  - `MyRecipesState`: Freezed class `{List<RecipeSummary> items, String? nextCursor, bool hasMore, bool isLoadingMore, AppFailure? loadMoreFailure, RecipeVisibilityFilter filter}`.
  - `MyRecipesController`: `@riverpod class MyRecipesController extends _$MyRecipesController` with `setFilter(RecipeVisibilityFilter filter)`, `refresh()`, `loadNextPage()`.

- [ ] **Step 1: Write failing unit tests in `my_recipes_controller_test.dart`**
  - Verify initial load fetches user's recipes.
  - Verify `setFilter` updates visibility filter.
  - Verify `filteredItems` and count getters partition by public/private.
  - Verify `loadNextPage` appends items and handles inline error.
- [ ] **Step 2: Run test to verify failure**
- [ ] **Step 3: Implement `MyRecipesState` and `MyRecipesController`**
- [ ] **Step 4: Run build_runner to generate code**
- [ ] **Step 5: Run tests to verify they pass**
- [ ] **Step 6: Commit**

```bash
git add app/lib/features/recipes/presentation/controllers/my_recipes_controller* app/test/features/recipes/presentation/controllers/my_recipes_controller_test.dart
git commit -m "feat(recipes): implement MyRecipesController with client filter and cursor pagination"
```

---

### Task 6: `MyRecipesScreen` & Router Integration

**Files:**
- Create: `app/lib/features/recipes/presentation/my_recipes_screen.dart`
- Modify: `app/lib/core/routing/app_router.dart`
- Create: `app/test/features/recipes/presentation/my_recipes_screen_test.dart`

**Interfaces:**
- Consumes: `authControllerProvider`, `myRecipesControllerProvider`, `RecipeCard`, `GuestPromptView`, `GgEmptyState`, `GgButton`.
- Produces:
  - `MyRecipesScreen`: `const MyRecipesScreen({super.key})`

- [ ] **Step 1: Write failing widget tests in `my_recipes_screen_test.dart`**
  - Guest user sees `GuestPromptView` with `redirectUri: /me/recipes`.
  - Authenticated user with recipes sees filter chips (All, Public, Private with counts) and `VisibilityBadge` on cards.
  - Authenticated user with 0 recipes sees empty state with "New recipe" action button.
  - New recipe button navigates to `AppRoutes.newRecipe`.
  - Changing filter chips switches between All, Public only, and Private only.
- [ ] **Step 2: Run test to verify failure**
- [ ] **Step 3: Implement `MyRecipesScreen` in `app/lib/features/recipes/presentation/my_recipes_screen.dart`**
- [ ] **Step 4: Update `app_router.dart` to use `MyRecipesScreen` instead of `MyRecipesPlaceholderScreen`**
- [ ] **Step 5: Run tests to verify they pass**
- [ ] **Step 6: Commit**

```bash
git add app/lib/features/recipes/presentation/my_recipes_screen.dart app/lib/core/routing/app_router.dart app/test/features/recipes/presentation/my_recipes_screen_test.dart
git commit -m "feat(recipes): implement MyRecipesScreen with guest fallback, visibility filter and new recipe CTA"
```

---

### Task 7: Widgetbook Use Case & Golden Tests

**Files:**
- Create: `app/widgetbook/lib/features/explore/explore_and_recipe_card_use_case.dart`
- Create: `app/test/goldens/features/explore/explore_and_my_recipes_golden_test.dart`

**Interfaces:**
- Produces:
  - Widgetbook use cases for `RecipeCard`, `ExploreScreen`, `MyRecipesScreen`.
  - Golden scenarios in `explore_and_my_recipes_golden_test.dart`:
    - `ExploreScreen` (populated and empty search).
    - `MyRecipesScreen` (populated with badges and empty state).
    - Light and dark themes tested via `gastroGoldenGroup`.

- [ ] **Step 1: Implement `explore_and_recipe_card_use_case.dart` in Widgetbook**
- [ ] **Step 2: Implement `explore_and_my_recipes_golden_test.dart` with golden scenarios**
- [ ] **Step 3: Run golden test command to generate/verify goldens**
- [ ] **Step 4: Commit**

```bash
git add app/widgetbook/lib/features/explore/explore_and_recipe_card_use_case.dart app/test/goldens/features/explore/
git commit -m "test(goldens): add Explore and My Recipes golden tests and widgetbook use cases"
```

---

### Task 8: Complete Verification Checklist

**Verification Steps:**
- [ ] **Step 1: Run `flutter gen-l10n`**
- [ ] **Step 2: Run `dart run build_runner build --delete-conflicting-outputs`**
- [ ] **Step 3: Run `dart format --output=none --set-exit-if-changed lib test`**
- [ ] **Step 4: Run `flutter analyze`**
- [ ] **Step 5: Run `flutter test --exclude-tags golden`**
- [ ] **Step 6: Run `flutter test --tags golden`**
- [ ] **Step 7: Final commit and verify git tree is clean**
