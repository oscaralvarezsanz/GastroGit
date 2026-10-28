# Phase 3 — Brand Identity, Design System & App Shell: Task Specifications

> **Goal:** Give GastroGit a recognisable, accessible identity ("kitchen meets terminal", warm editorial) and a production-ready Flutter shell (theme, components, routing with deep links, generated API client, typed errors, auth with guest browsing, es/en, offline-tolerant). It runs on the iOS simulator, the Android emulator and the web, ready for Phase 4 features.

Each task file in this directory is a self-contained, executable specification created after passing **Gate G4 (UX)** with the developer ([G4 proposal approved 2026-10-28](../../decisions/017-brand-identity-and-design-system.md)).

## Execution Workflow

1. G4 is already approved and recorded in [ADR-017](../../decisions/017-brand-identity-and-design-system.md) (brand & design system) and [ADR-018](../../decisions/018-flutter-app-shell-architecture.md) (app shell). Any deviation needs a new ADR.
2. **Implement & verify** each task in order on branch `feat/app-<short-desc>`. Run from `app/`:
   - `dart run build_runner build --delete-conflicting-outputs` (once code generation is introduced in Task 03)
   - `flutter analyze`
   - `flutter test` (unit + widget)
   - `flutter test --tags golden` (from Task 04 onwards; update with `--update-goldens` only for intentional visual changes)
3. Tasks that produce visual output (01, 05, 06, 08, 09) end with a **visual review** by the developer (screenshots or a Widgetbook build) before being marked done.
4. Proceed to the next task only when the current one passes all acceptance criteria.

## Phase 3 Task Index

| # | Task | Area | ADR | Spec File | Depends On | Status |
| --- | --- | --- | --- | --- | --- | --- |
| 01 | **Brand Assets (logo, icons, splash, fonts, illustrations)** | `assets / platform` | [ADR-017](../../decisions/017-brand-identity-and-design-system.md) | [01-brand-assets.md](01-brand-assets.md) | — | Spec Ready |
| 02 | **Design Tokens & Theme (light/dark)** | `design_system` | [ADR-017](../../decisions/017-brand-identity-and-design-system.md) | [02-design-tokens-and-theme.md](02-design-tokens-and-theme.md) | 01 | Spec Ready |
| 03 | **App Core: Structure, Config, Localisation & Failures** | `core` | [ADR-018](../../decisions/018-flutter-app-shell-architecture.md) | [03-app-core-config-l10n-failures.md](03-app-core-config-l10n-failures.md) | 02 | Spec Ready |
| 04 | **Widgetbook Catalogue & Golden-Test Harness** | `tooling / CI` | [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md) | [04-widgetbook-and-golden-harness.md](04-widgetbook-and-golden-harness.md) | 02, 03 | Spec Ready |
| 05 | **Foundation & State Components** | `design_system` | [ADR-017](../../decisions/017-brand-identity-and-design-system.md) | [05-foundation-and-state-components.md](05-foundation-and-state-components.md) | 04 | Spec Ready |
| 06 | **Domain Components** | `design_system/domain` | [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-006](../../decisions/006-quantities-and-units.md)–[ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md) | [06-domain-components.md](06-domain-components.md) | 05 | Spec Ready |
| 07 | **Generated API Client, Networking & Offline** | `core/network` | [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md) | [07-api-client-networking-offline.md](07-api-client-networking-offline.md) | 03 | Spec Ready |
| 08 | **Routing & Responsive Shell** | `core/routing` | [ADR-018](../../decisions/018-flutter-app-shell-architecture.md) | [08-routing-and-responsive-shell.md](08-routing-and-responsive-shell.md) | 05, 07 | Spec Ready |
| 09 | **Authentication Flow, Guest Mode & Settings** | `features/auth`, `features/settings` | [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md) | [09-authentication-flow-and-settings.md](09-authentication-flow-and-settings.md) | 06, 08 | Spec Ready |
| 10 | **Accessibility Audit, CI & Phase 3 Exit Verification** | `cross-cutting` | [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md) | [10-accessibility-and-exit-verification.md](10-accessibility-and-exit-verification.md) | 01–09 | Spec Ready |

> [!NOTE]
> Tasks 04–06 (design system) and Task 07 (networking) are independent once Task 03 is done, so they can run in parallel.

## Phase 3 Exit Criteria (from `PROJECT_PLAN.md`)

- Approved identity + design system (ADR-017), visible in the Widgetbook catalogue.
- Shell running on the **iOS simulator, Android emulator and web** against the local backend (seeded Carbonara data).
