# Task 02 — Explore & My Recipes (Search, Cursor Pagination, `RecipeCard`)

- **Phase:** Phase 4 — MVP Features in the App
- **Area:** `app/lib/features/explore`, `app/lib/features/recipes/presentation/list`
- **Decision Record:** [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)
- **Depends On:** [Task 01](01-culinary-domain-services-and-repositories.md)
- **Suggested Branch:** `feat/app-explore-and-my-recipes`

---

## 1. Objective

Replace `ExploreShellPlaceholderScreen` (`/explore`) and `MyRecipesPlaceholderScreen` (`/me/recipes`) with production screens backed by `ExploreRepository` and `RecipesRepository`:
- A shared, on-brand **`RecipeCard`** widget displaying the dish title (`Fraunces`), optional description, monospace `RecipeAddress` (`oscar/carbonara-clasica`), `ChefChip`, `VisibilityBadge` (on My Recipes), and relative creation/update time.
- **Explore Screen (`/explore`):** `GgSearchField` (300 ms debounce over `?q=`), responsive 1-column / 2-column grid of public recipes, infinite cursor pagination (`nextCursor`), pull-to-refresh, `GgSkeletonList` loading state, `GgEmptyState(emptySearch)` when no dishes match, and `GgErrorState` with retry.
- **My Recipes Screen (`/me/recipes`):** shows `GuestPromptView` for guests; for signed-in chefs, lists their public and private recipes with a filter chip bar (*All*, *Public*, *Private*), a primary **New Recipe** button (navigating to the Recipe Composer from Task 05), and `GgEmptyState(emptyMyRecipes)` with a *Create first recipe* CTA when empty.

---

## 2. Constraints

1. **Kitchen-First, Git Under the Hood (ADR-019 §1):**
   - Primary card heading is the culinary dish name (`Carbonara Clásica` in `titleLarge` / `Fraunces`), while `oscar/carbonara-clasica` (`RecipeAddress`) sits quietly above or below as a monospace margin note.
2. **Cursor Pagination Resilience:**
   - Trigger `loadNextPage()` when scrolling within 200 px of the bottom only when `hasMore == true` and a page load is not already in flight.
   - If `loadNextPage()` fails while items are already displayed, keep existing items visible and show a compact inline retry row at the bottom (never wipe the already-loaded list).
3. **Responsive Grid (`WindowSize` from ADR-017 §7):**
   - `compact` (`< 600`): single-column list (`MaxWidthBox`).
   - `medium` / `expanded` (`>= 600`): 2-column responsive grid (`SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 560, mainAxisExtent: ...)` or adaptive wrap) so wide screens make editorial use of space while surviving `200 %` text scaling without overflow.

---

## 3. Files to Create / Modify

```text
app/lib/
├── core/l10n/arb/
│   ├── app_en.arb                                      # add explore/my-recipes strings
│   └── app_es.arb
└── features/
    ├── recipes/presentation/
    │   ├── widgets/
    │   │   └── recipe_card.dart                        # reusable RecipeCard widget
    │   ├── controllers/
    │   │   └── my_recipes_controller.dart              # @riverpod AsyncNotifier with cursor pagination & visibility filter
    │   └── my_recipes_screen.dart                      # replaces MyRecipesPlaceholderScreen
    └── explore/presentation/
        ├── explore_controller.dart                     # @riverpod AsyncNotifier with query + cursor pagination
        └── explore_screen.dart                         # replaces ExploreShellPlaceholderScreen

app/lib/core/routing/app_router.dart                    # wire ExploreScreen & MyRecipesScreen
app/widgetbook/lib/features/explore/
└── explore_and_recipe_card_use_case.dart
app/test/features/
├── explore/presentation/
│   ├── explore_controller_test.dart
│   └── explore_screen_test.dart
└── recipes/presentation/
    ├── recipe_card_test.dart
    └── my_recipes_screen_test.dart
app/test/goldens/features/explore/
└── explore_and_my_recipes_golden_test.dart
```

---

## 4. Detailed Specifications

### 4.1 `RecipeCard`
- Props: `RecipeSummary recipe`, `bool showVisibility = false`, `VoidCallback? onTap`, `VoidCallback? onOwnerTap`.
- Layout inside `GgCard(onTap: onTap)`:
  - Top row: `Expanded(child: RecipeAddress(ownerHandle: recipe.ownerHandle, slug: recipe.slug, onOwnerTap: onOwnerTap))` + optional `VisibilityBadge(isPublic: recipe.isPublic)` when `showVisibility` is true.
  - Dish title: `Text(recipe.name, style: theme.textTheme.headlineSmall)` (Fraunces, max 2 lines, ellipsis).
  - Description (when non-null/non-blank): `Text(recipe.description!, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant), maxLines: 2, overflow: TextOverflow.ellipsis)`.
  - Footer row (`Wrap` so 200% text scale never overflows): `ChefChip(handle: recipe.ownerHandle, onTap: onOwnerTap)` + `RelativeTimeFormatter.format(recipe.createdAt, l10n, locale)`.
- Semantics: announces dish name, chef handle, visibility (if shown), and description as a single cohesive button.

### 4.2 `ExploreController` & `ExploreScreen` (`/explore`)
- State model `ExploreFeedState`: `{String query, List<RecipeSummary> items, String? nextCursor, bool hasMore, bool isLoadingMore, AppFailure? loadMoreFailure}`.
- `setQuery(String q)`: updates query and reloads from page 1 (`cursor: null`).
- `refresh()`: reloads current query from page 1.
- `loadNextPage()`: no-op if `!hasMore || isLoadingMore`; appends new items and updates `nextCursor` / `hasMore`.
- Header:
  - App bar with `GastroGit` title and tagline subtitle (`"Version your recipes like code."`).
  - Pinned or top `GgSearchField` with hint `l10n.exploreSearchHint` (*"Search recipes, dishes or @chefs…"* / *"Buscar recetas, platos o @chefs…"*).
- States:
  - Initial loading: `GgSkeletonList` of 4 card skeletons.
  - Empty with non-empty `query`: `GgEmptyState(illustration: GgIllustrationType.emptySearch, title: l10n.emptySearchTitle, message: l10n.emptySearch, actionLabel: l10n.actionClear, onAction: clearSearch)`.
  - Empty with blank `query`: `GgEmptyState(illustration: GgIllustrationType.emptyRecipes, title: l10n.exploreEmptyTitle, message: l10n.exploreEmptyMessage)`.
  - Error on initial load: `FailureView(failure: err, onRetry: refresh)`.
- Tapping a `RecipeCard` navigates to `AppRoutes.recipe(recipe.ownerHandle, recipe.slug)`.
- Tapping `ChefChip` / owner handle navigates to `/users/${recipe.ownerHandle}` (wired in Task 07).

### 4.3 `MyRecipesController` & `MyRecipesScreen` (`/me/recipes`)
- Watches `authControllerProvider`:
  - When `AuthState.isGuest`: renders `GuestPromptView(redirectUri: AppRoutes.myRecipes, ...)`.
  - When `AuthState.isAuthenticated`: fetches `RecipesRepository.listMyRecipes()`.
- Filter chips above the list: *All*, *Public*, *Private* (client-side filter over loaded items, with count badges).
- AppBar / Floating action button: primary `GgButton` (*"New recipe"* / *"Nueva receta"*, icon `Icons.add_rounded`) navigating to `/recipes/new` (Task 05).
- Empty state (when user has 0 recipes): `GgEmptyState(illustration: GgIllustrationType.emptyRecipes, title: l10n.emptyMyRecipesTitle, message: l10n.emptyMyRecipes, actionLabel: l10n.actionNewRecipe, onAction: () => context.push(AppRoutes.newRecipe))`.

---

## 5. Required Tests

1. **`recipe_card_test`:**
   - Renders dish name, `owner/slug`, description, and `VisibilityBadge` when `showVisibility: true`.
   - Fires `onTap` when card is tapped and `onOwnerTap` when owner handle is tapped.
   - Survives `TextScaler.linear(2.0)` on a `375×667` viewport without overflow.
2. **`explore_screen_test`:**
   - Initial load renders skeleton then Carbonara & Cacio e Pepe cards from mocked `ExploreRepository`.
   - Typing `"carbonara"` in `GgSearchField` (after 300 ms debounce) calls `exploreRecipes(query: 'carbonara')` and updates the list.
   - Empty search result shows `GgEmptyState` with *Clear* button that resets the search.
   - Scrolling to bottom when `hasMore: true` fetches page 2 with `nextCursor` and appends items.
3. **`my_recipes_screen_test`:**
   - Guest sees `GuestPromptView`.
   - Authenticated user with recipes sees `VisibilityBadge` on each card and can filter by *Public* / *Private*.
   - Authenticated user with 0 recipes sees `emptyMyRecipes` state with *New recipe* CTA.
4. **Goldens (`explore_and_my_recipes_golden_test`):**
   - `ExploreScreen` (populated, empty search) and `MyRecipesScreen` (populated with public+private badges, empty state) in light + dark.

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

- [ ] `/explore` and `/me/recipes` work end-to-end against seeded backend data (`oscar/carbonara-clasica`, `oscar/cacio-e-pepe`).
