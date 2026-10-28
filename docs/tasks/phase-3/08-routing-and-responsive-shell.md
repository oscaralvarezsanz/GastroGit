# Task 08 — Routing & Responsive App Shell

- **Phase:** Phase 3 — Brand Identity, Design System & App Shell
- **Area:** `app/lib/core/routing`, `app/lib/design_system/layout`, placeholder feature screens
- **Decision Record:** [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md)
- **Depends On:** [Task 05](05-foundation-and-state-components.md), [Task 07](07-api-client-networking-offline.md)
- **Suggested Branch:** `feat/app-routing-responsive-shell`

---

## 1. Objective

Implement the responsive application shell (`AdaptiveScaffold` + `TwoPaneLayout`) and the `go_router` navigation configuration supporting deep links (`/oscar/carbonara-clasica/commits/<hash>`), path URL strategy on web, guest vs authenticated route guards (`?from=` redirect), and branded placeholder screens for the Phase 4 routes so every route in the sitemap can be navigated and tested end-to-end.

---

## 2. Constraints

1. **Path URLs on Web:** Call `usePathUrlStrategy()` from `flutter_web_plugins/url_strategy.dart` (via conditional import so mobile/test targets compile without web plugins).
2. **Reserved handle disambiguation (ADR-014 / ADR-018):** Static top-level routes (`/welcome`, `/sign-in`, `/sign-up`, `/explore`, `/me/recipes`, `/profile`, `/settings`, `/settings/delete-account`) are declared **before** the parameterized `/:owner/:slug` routes, and the `:owner` parameter validates against the reserved handle list so `/explore` or `/settings` never match `/:owner`.
3. **Guest browsing first-class:**
   - Guests can freely navigate `/explore` and all `/:owner/:slug*` routes.
   - Navigating to `/me/recipes` or `/profile` inside the shell as a guest shows an inline guest gate (`GuestPromptView`: illustration + pitch + *Sign in* / *Create account* buttons that pass `?from=<current-uri>`), while `/settings/delete-account` redirects to `/sign-in?from=...`.
4. **Responsive breakpoints (ADR-017 §7):**
   - `compact` (`< 600`): bottom `NavigationBar`, single pane.
   - `medium` (`600–1023`): collapsed `NavigationRail` (icons + labels), single pane with centered max-width container (`1200`).
   - `expanded` (`≥ 1024`): extended `NavigationRail` with the `GastroGit` wordmark at the top, and `TwoPaneLayout` support (380 px list pane + flexible detail pane separated by 1 px `outlineVariant` divider).

---

## 3. Files to Create / Modify

```text
app/lib/
├── design_system/layout/
│   ├── adaptive_scaffold.dart         # bottom bar / rail / extended rail with wordmark
│   ├── two_pane_layout.dart           # responsive single-pane on compact/medium, split on expanded
│   └── max_width_box.dart             # constrains content to 1200 px with responsive horizontal padding
├── core/routing/
│   ├── app_routes.dart                # typed route path constants & builders (AppRoutes.recipe(owner, slug)...)
│   ├── app_router.dart                # @Riverpod(keepAlive: true) GoRouter with refreshListenable
│   ├── router_refresh_notifier.dart   # bridges Riverpod auth state → GoRouter refresh
│   ├── url_strategy_stub.dart
│   ├── url_strategy_web.dart
│   └── not_found_screen.dart          # branded 404 screen using GgEmptyState(not_found)
└── features/
    ├── auth/presentation/widgets/
    │   └── guest_prompt_view.dart     # reusable sign-in/sign-up prompt for guests on auth tabs
    ├── explore/presentation/
    │   └── explore_shell_placeholder_screen.dart   # Phase 3 shell screen (replaced in Phase 4 Task 01)
    ├── recipes/presentation/
    │   ├── my_recipes_placeholder_screen.dart      # shows GuestPromptView when guest, empty state when signed in
    │   ├── recipe_detail_placeholder_screen.dart   # displays :owner/:slug and optional :branch
    │   ├── commit_detail_placeholder_screen.dart   # displays :owner/:slug + CommitHash(:hash)
    │   └── recipe_history_placeholder_screen.dart  # displays :owner/:slug history placeholder
    └── profile/presentation/
        └── profile_placeholder_screen.dart         # links to /settings; shows GuestPromptView when guest

app/widgetbook/lib/layout/
├── adaptive_scaffold_use_case.dart
└── two_pane_layout_use_case.dart

app/test/core/routing/
├── app_router_test.dart
└── adaptive_scaffold_test.dart
app/test/goldens/design_system/layout/
└── adaptive_scaffold_golden_test.dart
```

---

## 4. Detailed Specifications

### 4.1 Route Table (`AppRoutes`)
| Name | Path | Auth Required | Notes |
| --- | --- | --- | --- |
| `welcome` | `/welcome` | Guest only (redirects to `/explore` if signed in) | First-run / signed-out entry |
| `signIn` | `/sign-in` | Guest only (honours `?from=`) | Implemented in Task 09 |
| `signUp` | `/sign-up` | Guest only (honours `?from=`) | Implemented in Task 09 |
| `explore` | `/explore` | Public (Shell branch 0) | Default home route (`/` redirects to `/explore`) |
| `myRecipes` | `/me/recipes` | Shell branch 1 (Guest sees `GuestPromptView`) | |
| `profile` | `/profile` | Shell branch 2 (Guest sees `GuestPromptView` + link to Settings for theme/language) | |
| `settings` | `/settings` | Public (theme/language always accessible; account section only when signed in) | Implemented in Task 09 |
| `deleteAccount` | `/settings/delete-account` | Signed-in only (redirects to `/sign-in?from=/settings/delete-account`) | Implemented in Task 09 |
| `recipe` | `/:owner/:slug` | Public | Deep link to default branch head |
| `recipeBranch` | `/:owner/:slug/tree/:branch` | Public | `:branch` URL-encoded (`exp%2Fmore-pepper`) |
| `commit` | `/:owner/:slug/commits/:hash` | Public | 7..64 hex chars |
| `history` | `/:owner/:slug/history` | Public | Optional `?branch=` query param |

### 4.2 `AdaptiveScaffold`
- Receives `currentIndex`, `onDestinationSelected`, `destinations` (Explore `explore`, My Recipes `menu_book`, Profile `person`), and `body`.
- Wraps `body` in `OfflineBannerHost` (from Task 07) and `EnvRibbon` (from Task 03) so every screen gets offline feedback and the environment badge automatically.
- On `expanded` (`≥ 1024`), header of the extended `NavigationRail` renders `SvgPicture.asset(BrandAssets.wordmarkLight / wordmarkDark)` + Fork Graph symbol.
- Keyboard shortcuts on web/desktop: `Alt+1`, `Alt+2`, `Alt+3` switch top-level tabs.

### 4.3 `TwoPaneLayout`
- `TwoPaneLayout({required Widget primary, Widget? secondary, double primaryWidth = 380})`.
- On `compact` and `medium`, renders `primary` (or `secondary` if a detail route is pushed).
- On `expanded`, renders `Row` with `SizedBox(width: primaryWidth, child: primary)`, `VerticalDivider(width: 1)`, and `Expanded(child: secondary ?? emptyDetailPlaceholder)`.

---

## 5. Required Tests

1. **`app_router_test`:**
   - Navigating to `/` lands on `/explore`.
   - Deep link `/oscar/carbonara-clasica/commits/a3f8a80` resolves to `CommitDetailPlaceholderScreen` with `owner = 'oscar'`, `slug = 'carbonara-clasica'`, `hash = 'a3f8a80'`.
   - Branch with slash `/oscar/carbonara-clasica/tree/exp%2Fmore-pepper` decodes `branch = 'exp/more-pepper'`.
   - Unknown path `/ unknown / path / xyz` or reserved owner `/admin/foo` renders `NotFoundScreen` (404).
   - Guest visiting `/me/recipes` sees `GuestPromptView`; tapping *Sign in* navigates to `/sign-in?from=%2Fme%2Frecipes`.
   - Signed-in user visiting `/sign-in?from=%2Fme%2Frecipes` redirects to `/me/recipes`.
2. **`adaptive_scaffold_test`:**
   - Viewport `390×844` renders `NavigationBar` and no `NavigationRail`.
   - Viewport `800×1024` renders collapsed `NavigationRail`.
   - Viewport `1280×800` renders extended `NavigationRail` with the brand wordmark.
3. **Goldens (`adaptive_scaffold_golden_test`):** compact (390 px), medium (768 px), and expanded (1280 px) shell in light + dark.

---

## 6. Verification Checklist

```powershell
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
```

- [ ] Browser back/forward buttons and direct URL entry work on Web for `/explore`, `/oscar/carbonara-clasica`, and `/oscar/carbonara-clasica/commits/a3f8a80`.
- [ ] Resizing the window smoothly transitions between bottom bar, rail, and extended rail.
