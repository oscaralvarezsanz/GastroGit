# Task 08 — Phase 4 Integration Journeys, Accessibility & Multi-Platform Exit Verification

- **Phase:** Phase 4 — MVP Features in the App
- **Area:** Cross-cutting quality, accessibility (`200 %` dynamic type, WCAG AA contrast, semantics), E2E integration journeys, Widgetbook catalogue
- **Decision Record:** [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)
- **Depends On:** [Task 01](01-culinary-domain-services-and-repositories.md)–[Task 07](07-chef-profile.md)
- **Suggested Branch:** `feat/app-phase4-exit-verification`

---

## 1. Objective

Complete Phase 4 by:
1. Removing the obsolete Phase 3 `*PlaceholderScreen` files and verifying zero dead code.
2. Extending the automated **accessibility, 200 % dynamic text scaling, keyboard navigation, and reduce-motion test suites** (`app/test/accessibility/`) to cover every new Phase 4 screen and culinary widget (`ExploreScreen`, `MyRecipesScreen`, `RecipeDetailScreen`, `CommitDetailScreen`, `ConnectedStepCard`, `CulinaryVisualDiffCard`, `RecipeEditorScreen`, `RecipeHistoryScreen`, `VariantSwitcherSheet`, `CreateVariantSheet`, `ProfileScreen`, `PublicChefProfileScreen`).
3. Writing comprehensive **end-to-end integration journey tests** (`app/test/integration_smoke/phase4_mvp_journey_test.dart`) exercising the complete MVP story.
4. Verifying the complete MVP application on **iOS Simulator, Android Emulator, and Web** against the running backend with seeded Carbonara data.

---

## 2. Constraints

1. **Zero Placeholder Screens Remaining:**
   - Delete `explore_shell_placeholder_screen.dart`, `my_recipes_placeholder_screen.dart`, `recipe_detail_placeholder_screen.dart`, `commit_detail_placeholder_screen.dart`, `recipe_history_placeholder_screen.dart`, and `profile_placeholder_screen.dart`.
2. **200 % Text Scaling & Guidelines Mandatory:**
   - Every Phase 4 screen must pump at `TextScaler.linear(2.0)` on a `375×667` viewport in both `en` and `es` with zero `RenderFlex` overflow errors.
   - Every Phase 4 screen must pass `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, and `textContrastGuideline` in both light and dark modes.
3. **Architecture Import Rules Enforced:**
   - `test/architecture/import_rules_test.dart` must pass across all new Phase 4 files.

---

## 3. Files to Create / Modify / Delete

```text
# Delete obsolete Phase 3 placeholders:
app/lib/features/explore/presentation/explore_shell_placeholder_screen.dart      (DELETE)
app/lib/features/recipes/presentation/my_recipes_placeholder_screen.dart         (DELETE)
app/lib/features/recipes/presentation/recipe_detail_placeholder_screen.dart      (DELETE)
app/lib/features/recipes/presentation/commit_detail_placeholder_screen.dart      (DELETE)
app/lib/features/recipes/presentation/recipe_history_placeholder_screen.dart     (DELETE)
app/lib/features/profile/presentation/profile_placeholder_screen.dart            (DELETE)

# Update & add cross-cutting tests:
app/test/accessibility/
├── a11y_guidelines_suite_test.dart          # add all Phase 4 screens & sheets (light + dark)
├── text_scaling_200_test.dart               # add all Phase 4 screens & CulinaryVisualDiffCard / ConnectedStepCard at 2.0x scale
├── keyboard_navigation_test.dart            # add RecipeEditorScreen & VariantSwitcher keyboard traversal
└── reduce_motion_suite_test.dart            # verify zero animations on Phase 4 screens when disableAnimations: true

app/test/integration_smoke/
└── phase4_mvp_journey_test.dart             # full end-to-end MVP user journey test
```

---

## 4. Detailed Specifications

### 4.1 End-to-End MVP Journey Test (`phase4_mvp_journey_test.dart`)
Exercises the full user journey in a single integration test:
1. **Guest Explore & Search:**
   - Launches on `/explore`, sees `Carbonara Clásica` and `Cacio e Pepe`.
   - Searches `"carbonara"` → filters to `Carbonara Clásica`.
2. **Recipe View, Connected Steps & Display Scaling:**
   - Taps `Carbonara Clásica` → lands on `/oscar/carbonara-clasica`.
   - Verifies `@Guanciale · 150 g` inline connected step pill and `⏱ 8 min` timer pill.
   - Taps `2×` scaling chip → verifies both the ingredient row and the inline `@Guanciale · 300 g` step pill double automatically; taps `⚖️ Baker's %` → verifies `100%` on `Spaghetti` (anchor).
3. **Sign In & Variant Creation:**
   - Signs in as `@oscar`.
   - Opens `VariantSwitcherSheet` → taps *Start a new Variant* → selects preset *🌶 Spicier* (`exp/spicier`) → creates variant and lands on `/oscar/carbonara-clasica/tree/exp%2Fspicier`.
4. **Recipe Editor, Culinary Visual Diff & Tasting Note Commit:**
   - Taps *Edit Dish* → changes `Guanciale` from `150 g` to `180 g`, changes Step 1 temperature from `160 °C` to `150 °C`.
   - Verifies the live **`CulinaryVisualDiffCard`** shows `+ Guanciale · 150 g → 180 g (+20%)` and `🌡 Temp Change: 160 °C → 150 °C`.
   - Fills in **What changed?**: `"Increase guanciale to 180g and lower rendering heat"` and **Why? / Tasting Note**: `"Slower render keeps guanciale tender inside"`.
   - Taps *Record Iteration* → verifies commit succeeds and updates the branch head.
5. **Multi-Lane History Graph & Commit Inspection:**
   - Taps *Timeline (History)* → lands on `/oscar/carbonara-clasica/history`.
   - Verifies the multi-lane graph renders the new commit with its Tasting Note preview and `exp/spicier` `BranchPill`.
   - Taps the commit node → verifies `CommitDetailScreen` displays the `TastingNoteCallout` and `CulinaryVisualDiffCard`.
6. **Profile & Visibility Toggle:**
   - Navigates to `/profile` → sees `@oscar`'s profile and recipes.

---

## 5. Phase 4 Exit Gate Checklist

Run from the repository root:

```powershell
# 1. Backend up with Carbonara seed data
docker compose -f infra/docker-compose.yml up -d
mvn -f backend/pom.xml spring-boot:run "-Dspring-boot.run.profiles=local"

# 2. Frontend full verification suite
cd app
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
flutter build web --release --dart-define-from-file=env/prod.json
```

- [x] **[ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)** is accepted and linked in `docs/decisions/README.md`.
- [x] All unit, widget, architecture import, accessibility, 200 % text scale, performance (1,000-commit graph), integration journey, and golden tests pass with zero warnings.
- [x] **Web (Chrome):** Complete MVP journey verified across compact (`390 px`), medium (`768 px`), and expanded (`1280 px` two-pane) widths, including browser back/forward and direct deep links.
- [x] **Android Emulator & iOS Simulator:** Complete MVP journey verified against the backend, including offline cache fallback for viewed recipes and commits.
- [x] **Widgetbook:** Catalogue includes use cases for every Phase 4 screen and culinary widget in light/dark and `en`/`es`.
- [x] GitHub Actions CI is green.
