# Phase 6 — Semantic Diff & Forks: Task Specifications

> **Goal:** Deliver the first post-MVP increment across Backend (`backend/`), OpenAPI Contract (`api/openapi.yaml`), and Flutter App (`app/`) as approved in [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md): **Same-Dimension Unit Normalisation** (`0.15 kg ≡ 150 g`), **Pure-Domain Semantic Diff Engine** (`SemanticRecipeDiffService` with absolute + percentage ingredient deltas, hybrid `StepId` + normalised Levenshtein step matching, time/temperature deltas, and metadata deltas), **Fork Creation & Lineage Persistence** (starting from the source head commit with immutable attribution that survives if the original recipe is deleted), **Diff & Fork REST Endpoints** (intra-recipe and cross-fork comparisons), **Responsive Culinary Comparator UI** (`/:owner/:slug/compare`, side-by-side on wide screens / stacked on phones), and **Fork ("Adapt Recipe") Flow & Attribution Banner**.

Each task file in this directory is a self-contained, executable specification created after passing **Gates G1–G4, D5, D6 & R1** with the developer ([ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md)).

## Execution Workflow

1. All Phase 6 domain, persistence, API contract, and UX decisions are recorded in [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md). Any deviation requires a new ADR.
2. **Implement & verify** each task in order on branch `feat/<scope>-<short-desc>`:
   - **Backend tasks (01–03):**
     - `mvn -f backend/pom.xml spotless:apply test` (unit + ArchUnit tests)
     - `mvn -f backend/pom.xml spotless:apply verify` (`*IT` Testcontainers integration tests, Spotless, Error Prone, JaCoCo)
   - **Frontend tasks (04–06):**
     - Regenerate API client (`./tool/openapi/generate_api.sh` or `.\tool\openapi\generate_api.ps1`) when `api/openapi.yaml` changes
     - `flutter gen-l10n`
     - `dart run build_runner build --delete-conflicting-outputs`
     - `dart format --output=none --set-exit-if-changed lib test`
     - `flutter analyze`
     - `flutter test --exclude-tags golden`
     - `flutter test --tags golden`
3. Proceed to the next task only when the current task passes all acceptance criteria.

## Phase 6 Task Index

| # | Task | Area | ADR | Spec File | Depends On | Status |
| --- | --- | --- | --- | --- | --- | --- |
| 01 | **Unit Normalisation (`kitchen`) & Semantic Diff Engine (`versioning`) in Pure Domain** | `com.gastrogit.kitchen.domain`, `com.gastrogit.versioning.domain` | [ADR-006](../../decisions/006-quantities-and-units.md)–[ADR-009](../../decisions/009-recipe-snapshot-and-metadata.md), [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md) | [01-unit-normalisation-and-semantic-diff-domain.md](01-unit-normalisation-and-semantic-diff-domain.md) | Phase 5 | Spec Ready |
| 02 | **Fork Domain (`ForkAttribution`), Flyway Lineage Migration & Persistence Adapters (`D5`)** | `com.gastrogit.versioning.{domain,infrastructure}`, `com.gastrogit.discovery`, `db/migration` | [ADR-010](../../decisions/010-recipe-repository-domain-model.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md), [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md) | [02-fork-domain-and-persistence-lineage.md](02-fork-domain-and-persistence-lineage.md) | 01 | Spec Ready |
| 03 | **OpenAPI Contract (`G3`), Diff & Fork Application Services & REST API Controllers** | `api/openapi.yaml`, `com.gastrogit.versioning.{application,infrastructure.in.web}`, `discovery` | [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md) | [03-diff-and-fork-openapi-and-backend-api.md](03-diff-and-fork-openapi-and-backend-api.md) | 01, 02 | Spec Ready |
| 04 | **App OpenAPI Client Regeneration, Diff/Fork Domain Models, Normalized Comparator & Repositories** | `app/packages/gastrogit_api`, `app/lib/features/recipes/{domain,data}` | [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md), [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md) | [04-app-api-client-and-diff-fork-repositories.md](04-app-api-client-and-diff-fork-repositories.md) | 03 | Spec Ready |
| 05 | **App Culinary Comparator Screen (`/:owner/:slug/compare`), Side-by-Side / Stacked Diff Widgets & Entry Points** | `app/lib/core/routing`, `app/lib/features/recipes/presentation/compare` | [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md), [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md) | [05-app-culinary-comparator-screen-and-widgets.md](05-app-culinary-comparator-screen-and-widgets.md) | 04 | Spec Ready |
| 06 | **App Fork ("Adapt Recipe") Flow, Attribution Banner, Forks Sheet & Phase 6 Exit Verification** | `app/lib/features/recipes/presentation/{forks,widgets}`, `cross-cutting` | [ADR-017](../../decisions/017-brand-identity-and-design-system.md)–[ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md) | [06-app-fork-flow-attribution-and-phase6-exit.md](06-app-fork-flow-attribution-and-phase6-exit.md) | 04, 05 | Spec Ready |

> [!NOTE]
> Backend Tasks 01 and 02 can be developed in sequence, followed by Task 03 (OpenAPI + REST API). Once Task 03 and Task 04 (Client & Repositories) are complete, Tasks 05 and 06 complete the multi-platform frontend and exit verification.

## Phase 6 Exit Criteria (from `PROJECT_PLAN.md` §5 & [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md))

- **Pure Domain Semantic Diff (`G1/G2`):** Same-dimension unit normalisation (`0.15 kg ≡ 150 g`, `2 tbsp ≡ 30 ml`), ingredient deltas (`ADDED`, `REMOVED`, `MODIFIED` with absolute + `%` delta), hybrid step matching (`StepId` pass + `>= 0.75` normalised Levenshtein similarity pass) with `ADDED`, `REMOVED`, `MODIFIED`, and `REORDERED` deltas (including duration and temperature deltas), and metadata deltas — 100 % unit-tested in pure Java.
- **Fork Lineage & Survival (`G1/G2/D5`):** Forking a public recipe creates a new recipe starting from a single root commit copied from the source branch head commit, with both nullable foreign keys (`ON DELETE SET NULL`) and an immutable attribution snapshot (`sourceOwnerHandle`, `sourceRecipeSlug`, `sourceRecipeName`, `sourceCommitHash`) so deleting the original recipe keeps the fork intact and attributed.
- **REST API (`G3`):** `POST /api/v1/recipes/{owner}/{slug}/forks`, `GET /api/v1/recipes/{owner}/{slug}/forks`, and `GET /api/v1/recipes/{owner}/{slug}/diff?base=...&target=...` (supporting intra-recipe and cross-fork `<owner>/<slug>@<ref>` comparisons) implemented and verified with Testcontainers (`*IT`).
- **App UX (`G4`):** Responsive **Culinary Comparator** (`/:owner/:slug/compare`, side-by-side on wide screens `>= 840 px`, stacked on phones `< 840 px`), **Adapt Recipe (Fork)** sheet, **Fork Attribution Banner** with one-tap *"Compare with original"*, and *"Compare…"* entry points from Recipe View, Commit View, and History Graph verified on iOS, Android, and Web (`en` and `es`, light and dark).
