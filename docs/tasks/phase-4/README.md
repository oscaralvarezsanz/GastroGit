# Phase 4 — MVP Features in the App: Task Specifications

> **Goal:** Deliver the complete GastroGit MVP user journey across iOS, Android, and Web on top of the Phase 2 REST API and Phase 3 App Shell, following the **"Kitchen First, Git Under the Hood"** design philosophy ([ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)): Explore & My Recipes, Recipe & Commit View (with Connected `@ingredient` / `[timer]` Step Blocks and read-only Scaling / Baker's % preview), Recipe Editor & Commit Composer (with the **Culinary Visual Diff Card**, Two-Prompt **Tasting Note** commit messages, and graceful `NON_FAST_FORWARD` conflict recovery), Multi-Lane **History Graph** (`CustomPainter`), **Variants (Branches)** management, and **Chef Profile**.

Each task file in this directory is a self-contained, executable specification created after passing **Gate G4 (UX)** with the developer ([ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)).

## Execution Workflow

1. Gate G4 is approved and recorded in [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md) (building on [ADR-017](../../decisions/017-brand-identity-and-design-system.md) and [ADR-018](../../decisions/018-flutter-app-shell-architecture.md)). Any deviation requires a new ADR.
2. **Implement & verify** each task in order on branch `feat/app-<short-desc>`. Run from `app/`:
   - `flutter gen-l10n` (when ARB strings are added/updated)
   - `dart run build_runner build --delete-conflicting-outputs`
   - `dart format --output=none --set-exit-if-changed lib test`
   - `flutter analyze`
   - `flutter test --exclude-tags golden` (unit, widget, and architecture import rules)
   - `flutter test --tags golden` (update with `--update-goldens` only for intentional visual additions)
3. Tasks that introduce new screens or visual components (02–07) include **Widgetbook use cases** and **golden tests** (light + dark, en + es where applicable) for visual review.
4. Proceed to the next task only when the current task passes all acceptance criteria.

## Phase 4 Task Index

| # | Task | Area | ADR | Spec File | Depends On | Status |
| --- | --- | --- | --- | --- | --- | --- |
| 01 | **Culinary Domain Services, Mappers & Repositories (`@ingredient` parser, `TastingNoteMessageCodec`, `CulinarySnapshotComparator`, Scaling/Baker's %)** | `features/recipes/domain`, `features/recipes/data`, `features/explore/data` | [ADR-006](../../decisions/006-quantities-and-units.md)–[ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md) | [01-culinary-domain-services-and-repositories.md](01-culinary-domain-services-and-repositories.md) | Phase 3 | Spec Ready |
| 02 | **Explore & My Recipes (Search, Cursor Pagination, `RecipeCard`)** | `features/explore`, `features/recipes` | [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md) | [02-explore-and-my-recipes.md](02-explore-and-my-recipes.md) | 01 | Spec Ready |
| 03 | **Recipe View & Historical Commit View (Connected `@ingredient` & `[timer]` Step Blocks, Display Scaling & Baker's % Bar, Tasting Note & Culinary Visual Diff)** | `features/recipes/presentation` | [ADR-006](../../decisions/006-quantities-and-units.md)–[ADR-011](../../decisions/011-commit-model-and-merkle-hashing.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md) | [03-recipe-and-commit-view.md](03-recipe-and-commit-view.md) | 01, 02 | Spec Ready |
| 04 | **Branches / Variants (Variant Switcher, Friendly Variant Creator with Presets, Delete Variant)** | `features/recipes/presentation/branches` | [ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md) | [04-branches-and-variants.md](04-branches-and-variants.md) | 01, 03 | Spec Ready |
| 05 | **Recipe Editor, Commit Composer & Culinary Visual Diff Card (Connected Step Editor, Unused-Ingredient Coverage, Two-Prompt Tasting Note, `NON_FAST_FORWARD` Recovery)** | `features/recipes/presentation/editor` | [ADR-006](../../decisions/006-quantities-and-units.md)–[ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md) | [05-recipe-editor-and-commit-composer.md](05-recipe-editor-and-commit-composer.md) | 01, 03, 04 | Spec Ready |
| 06 | **Multi-Lane History Graph (`CustomPainter` DAG Layout, Timeline Screen, Two-Pane Commit Inspection)** | `features/recipes/presentation/history` | [ADR-013](../../decisions/013-commit-graph-history-and-lca.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md) | [06-history-graph-and-timeline.md](06-history-graph-and-timeline.md) | 01, 03, 04 | Spec Ready |
| 07 | **Chef Profile & Public Chef Page (`/profile`, `/users/:handle`)** | `features/profile` | [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md) | [07-chef-profile.md](07-chef-profile.md) | 01, 02 | Spec Ready |
| 08 | **Phase 4 Integration Journeys, Accessibility & Multi-Platform Exit Verification** | `cross-cutting` | [ADR-017](../../decisions/017-brand-identity-and-design-system.md)–[ADR-019](../../decisions/019-phase-4-mvp-app-ux.md) | [08-integration-and-phase4-exit.md](08-integration-and-phase4-exit.md) | 01–07 | Spec Ready |

> [!NOTE]
> Once Task 01 (Domain Services & Repositories) is complete, Tasks 02 (Explore & My Recipes), 03 (Recipe & Commit View), and 07 (Profile) can be developed in sequence or parallel, followed by Tasks 04–06 (Variants, Editor/Composer, History Graph) and Task 08 (Exit Verification).

## Phase 4 Exit Criteria (from `PROJECT_PLAN.md`)

- All 6 MVP feature areas replace the Phase 3 route placeholders and pass Gate G4 ([ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)).
- Complete MVP journey (browse/search → view recipe, connected steps, scaling & Baker's % → switch/create/delete variants → create recipe & commit iterations with Culinary Visual Diff & Tasting Note → handle `NON_FAST_FORWARD` conflict → inspect multi-lane history graph → profile & settings) verified on **iOS simulator, Android emulator, and Web** against the backend.
