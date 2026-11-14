# GastroGit — Project Plan & Roadmap

> A distributed version-control system for cooking. Recipes are versioned as structured, immutable snapshots (commits) organised in repositories, branches and forks, with semantic diffs, merges and "Cook Runs".

This document is the **master guide** for the whole project. It defines scope, technical decisions, phases and the working agreement between the developer and the implementing agent. It deliberately stays at the level of features, modules and responsibilities — not individual classes. The original concept (in Spanish) lives in [plan.md](plan.md) and remains the functional reference.

---

## 0. Working Agreement (Mandatory for the Implementing Agent)

The developer is a backend engineer. The agent owns frontend quality and must drive every design decision proactively, but **domain decisions are always validated by the developer**.

### 0.1 Feature-by-feature delivery
The system is built **one feature at a time** (e.g. *Quantity & Units* → *Recipe Snapshot* → *Commit* → *Branch* → *History* …). A feature is only started when the previous one is done (see Definition of Done, §9).

### 0.2 Validation gates (must stop and ask)
Before writing implementation code for any feature, the agent **must present and get explicit approval** for:

| Gate | What the agent presents | When |
| --- | --- | --- |
| **G1 – Domain model** | Concepts, attributes, value objects, aggregates, relationships and invariants (in plain language + a small diagram). | Before any domain code. |
| **G2 – Behaviour** | Operations, business rules, edge cases and **concrete examples** (Given/When/Then with real recipes, e.g. Carbonara). | Before any domain code. |
| **G3 – Contract** | REST endpoints / OpenAPI changes and error cases for the feature. | Before API implementation. |
| **G4 – UX** | Screen flow, wireframe-level description or mock, and how it fits the design system. | Before frontend implementation. |

Rules:
- Never assume domain behaviour that is not written in this plan or approved in a gate. **Ask.**
- If a later feature forces a change to an already-approved model, raise it explicitly and re-validate.
- Record every approved decision in `docs/decisions/` as a short ADR (Architecture/Domain Decision Record).

---

## 1. Product Scope

### 1.1 Domain glossary (Git → Kitchen)

| Git concept | GastroGit concept | Summary |
| --- | --- | --- |
| Repository | **Recipe (Dish)** | Logical container of a dish, addressed as `owner/recipe-name`. |
| Commit | **Iteration** | Immutable snapshot (ingredients, steps, times, temperatures, metadata), identified by a SHA-256 content hash. |
| Branch | **Variant** | Movable pointer to a commit (`main`, `exp/more-pepper`, `exp/lactose-free`). |
| Fork | **Adaptation** | Copy of another chef's recipe history into your space, keeping attribution. |
| Diff | **Culinary Comparator** | Semantic deltas between any two commits (`+15 g guanciale`, `step 3: 180 °C → 200 °C`). |
| Pull Request | **Improvement Proposal** | Request to merge a fork/branch change into the original recipe. |
| CI run | **Cook Run** | Execution log tied to a commit: photos, tasting notes, rating. |
| — | **Cookbook** | User-curated collection of recipes (not a Git concept). |

### 1.2 MVP definition (reduced)
The MVP proves the core idea: **"I can version a recipe, branch it and browse its full history of iterations."**

**In MVP**
- User accounts & authentication (incl. store-mandated account deletion).
- Recipes (repositories): create, list, view, public/private visibility.
- Commits: create a new iteration from the current head; view any commit.
- Branches: create, list, switch, fast-forward-only updates with optimistic locking.
- History: linear/branch history graph of a recipe.
- Basic explore/search by name.

**Out of MVP (post-MVP phases)**
Semantic diff between commits (ingredients with unit normalisation + steps), forking public recipes with attribution, three-way merge & conflicts, Improvement Proposals, scaling & baker's percentages, Cook Runs (checklist, timers, photos), Cookbooks, trending/popularity (CQRS), advanced JSONB search, social features (stars, follows, comments).

---

## 2. Technology Decisions

### 2.1 Backend
| Area | Choice | Notes |
| --- | --- | --- |
| Language | **Java 21 (LTS)** | Records, sealed types, pattern matching for the pure domain. |
| Framework | **Spring Boot 4.1.x** | Only in `application` (as wiring) and `infrastructure`. Chosen over 3.x, whose OSS support has ended (ADR-001). |
| Build | Maven, single module | Strict module/layer packages enforced by ArchUnit (ADR-001). |
| Architecture | **Hexagonal (Ports & Adapters), modular monolith** | Follows the `hexagonal-spring-boot` skill conventions (see §3). |
| API | **API-first OpenAPI 3** + `openapi-generator-maven-plugin` | Generated DTOs prefixed `Web*`. The same spec generates the frontend client. |
| Mapping | MapStruct | Web ↔ domain and domain ↔ persistence. |
| Database | **PostgreSQL 16+** with `ltree`, `JSONB` (GIN), recursive CTEs | See §4. |
| Migrations | Flyway | Versioned, never edited once applied. |
| Persistence | Spring Data JPA and/or jOOQ / JdbcClient for graph queries | Recursive CTEs and `ltree` operators are easier in plain SQL. |
| Auth | **Spring Security, self-issued tokens** | Short-lived JWT access token + rotating, revocable refresh token. No external IdP (ADR-003). |
| Errors | RFC 9457 Problem Details | Stable error codes consumed by the app (e.g. `NON_FAST_FORWARD`). Global controller advice. |
| Testing | JUnit 5, AssertJ, ArchUnit, Testcontainers (PostgreSQL), REST-assured | Domain at ~100 % coverage; adapters with real Postgres. |
| Media (post-MVP) | S3-compatible object storage (MinIO locally) | For Cook Run photos. |
| Ops | Docker Compose for local dev; GitHub Actions CI; Actuator + OpenTelemetry | |

### 2.2 Frontend (iOS, Android, Web)
| Area | Choice | Reasoning |
| --- | --- | --- |
| Framework | **Flutter 3 (Dart)** | One codebase for iOS, Android and Web with pixel-consistent rendering — ideal for a strong visual identity and for custom-drawn components (commit graph, diff viewer). Mature store tooling. |
| State management | Riverpod | Testable, compile-safe, scales well. |
| Navigation | go_router | Deep links / web URLs like `/oscar/carbonara/commits/<hash>`. |
| Networking | Dio + client generated from the backend OpenAPI spec | Single source of truth for the contract. |
| Models | freezed + json_serializable | Immutable UI models. |
| Design system | Custom theme on top of Material 3 + own component library | See Phase 3. |
| Graph & diff | `CustomPainter`-based commit graph; custom side-by-side diff widgets | |
| i18n | `flutter_localizations` / ARB — **Spanish and English** from day one | |
| Testing | Unit, widget and golden tests; integration tests on emulators | |
| Delivery | Fastlane / Codemagic or GitHub Actions; TestFlight + Play internal testing; web on static hosting/CDN | |

---

## 3. Architecture Overview

### 3.1 Modular monolith with bounded contexts
Each module follows `domain` / `application` / `infrastructure` packages and only talks to other modules through their application ports (or domain events).

| Module | Responsibility | Phase |
| --- | --- | --- |
| `identity` | Users, profiles, handles (`oscar`), account deletion. | MVP |
| `versioning` | Recipes (repositories), commits, branches, history, diff, fork, merge. **The core.** | MVP (diff, fork, merge post-MVP) |
| `kitchen` | Units, quantities, normalisation, scaling, baker's percentages. Pure domain library used by `versioning`. | MVP (normalisation for diff and scaling post-MVP) |
| `proposals` | Improvement Proposals (PRs), reviews. | Post-MVP |
| `cookruns` | Cook Runs, ratings, tasting notes, media. | Post-MVP |
| `cookbooks` | Recipe collections. | Post-MVP |
| `discovery` | Search, trending, read models (CQRS projections). | MVP (basic) → Post-MVP |

```mermaid
flowchart LR
    App["Flutter app (iOS / Android / Web)"] -->|"REST + JWT (OpenAPI)"| API["infrastructure.in (controllers)"]
    API --> Ports["application ports & services"]
    Ports --> Domain["domain (pure Java 21)"]
    Ports --> Out["infrastructure.out adapters"]
    Out --> PG[("PostgreSQL: ltree, JSONB, CTE")]
    Out --> S3[("Object storage (post-MVP)")]
    Ports -. "domain events" .-> Proj["discovery projections (post-MVP)"]
```

### 3.2 Architecture rules
- **Domain is pure Java**: no Spring, no JPA, no Jackson annotations. Immutable models with Lombok `@Value`/`@Builder(toBuilder = true)` per the skill. Lombok is the only allowed non-JDK dependency (ADR-004).
- Complex algorithms (hashing, diff, merge, LCA on in-memory graphs, scaling) live in **pure domain services**, fully unit-tested.
- Application services orchestrate use cases, transactions and ports; incoming ports are `*Port`, outgoing ports are `*Repository` (skill convention).
- Infrastructure contains controllers, mappers, persistence entities/queries, security, config.
- Rules are enforced automatically with **ArchUnit** tests in CI.
- Commits are **never updated or deleted** (except as part of legally required user-data deletion — see §8).

---

## 4. Data & Persistence Strategy (guidelines)

The DDL in [plan.md §3](plan.md) is the starting point. Guidelines and points to validate:

- **Content-addressable commits:** `commit_hash` = SHA-256 of a **canonical** JSON of the snapshot + parent hash(es). Canonicalisation rules (key ordering, number formatting, unit normalisation) are a domain decision → **G1/G2 gate**.
- **`ltree` tree_path** materialises the *first-parent* ancestry for fast ancestor/descendant queries (GiST index). Labels must be `ltree`-safe (e.g. short hash prefix or sequence). Merge parents are handled with `WITH RECURSIVE` over `parent_id` + `merge_parent_id`.
- **`JSONB` snapshot** with GIN (`jsonb_path_ops`) for queries like "recipes using Grana Padano under 20 minutes" (post-MVP search).
- **Branch heads** are moved with an atomic **compare-and-swap** `UPDATE … WHERE head_commit_id = :expected`; 0 rows → `NonFastForwardException` → HTTP 409 with code `NON_FAST_FORWARD`.
- **Forks (Phase 6):** decide (gate) whether a fork *copies* commit rows into the new repository or *shares* content-addressed commits across repositories. Attribution (`forked_from_repo_id`) is mandatory either way; the column can exist from the MVP schema to avoid a later migration.
- **Visibility & ownership** columns (public/private, owner) are needed from the MVP for authorization and store compliance.
- Read models for popularity/trending (post-MVP) via domain events + transactional **outbox** → materialized views or projection tables.

---

## 5. Phased Roadmap

```mermaid
flowchart LR
    P0["P0 Foundations"] --> P1["P1 Domain core"]
    P1 --> P2["P2 Persistence & API"]
    P2 --> P3["P3 Design identity & app shell"]
    P3 --> P4["P4 MVP app features"]
    P4 --> P5["P5 MVP hardening & release"]
    P5 --> P6["P6 Semantic Diff & Forks"]
    P6 --> P7["P7 Merge & Proposals"]
    P7 --> P8["P8 Scaling"]
    P8 --> P9["P9 Cook Runs"]
    P9 --> P10["P10 Cookbooks, Discovery & Trending"]
```

> P3 (design identity) can start in parallel with P2 once the P1 domain is approved, since it does not depend on the API.

---

### Phase 0 — Foundations
**Goal:** a working skeleton and agreed conventions.
- [x] Monorepo layout: `backend/`, `app/` (Flutter), `api/` (OpenAPI spec, shared), `docs/` (ADRs, diagrams), `infra/` (Docker Compose).
- [x] Git repository, branching strategy (trunk-based), Conventional Commits, `.editorconfig`, README, CONTRIBUTING.
- [x] Backend skeleton: Spring Boot 4.1 + Java 21, Flyway (`ltree` baseline), Testcontainers, ArchUnit baseline, health endpoint.
- [x] Local environment: Docker Compose with PostgreSQL 17 (`ltree` enabled).
- [x] CI pipeline: build, tests, static analysis (Spotless + Error Prone), dependency review + Dependabot.
- [x] Confirm frontend framework decision (§2.2) and authentication approach (ADR-002, ADR-003).
- [ ] **Exit:** CI green on GitHub on an empty-but-structured project; ADR-001 (architecture), ADR-002 (frontend stack) ✅.

---

## Part A — Backend MVP

### Phase 1 — Pure Domain Core (no Spring, no DB)
**Goal:** the "Git for cooking" engine running in memory, 100 % unit-tested.

Features, in order (each one passes gates **G1 + G2** before coding):

1. **Quantities & Units** — mass, volume, count, "to taste"; precision/rounding rules; canonical representation needed for hashing (full normalisation/conversion for comparison arrives with the diff in Phase 6).
2. **Ingredients** — identity of an ingredient (free text vs. catalogue vs. slug), optional/garnish flags, anchor ingredient (prepares Phase 8).
3. **Cooking Steps** — stable step identifiers, text, duration, temperature, ordering.
4. **Recipe Snapshot & Metadata** — servings, prep/cook time, difficulty; snapshot invariants; **canonical serialisation and SHA-256 hashing**.
5. **Recipe (Repository)** — ownership, naming/slug rules, visibility, default branch.
6. **Commit** — immutability, parent(s), message, author, hash integrity.
7. **Branch** — naming rules, head pointer, fast-forward-only semantics, `NonFastForward` rule.
8. **History** — traversal from a head to root, ancestor checks, in-memory LCA (used later by merge).

- **Exit:** all domain features approved and covered by tests (JUnit 5 + AssertJ), including the Carbonara example scenarios from [plan.md](plan.md).

### Phase 2 — Persistence, REST API & Security
**Goal:** expose the domain through a secure, documented API backed by PostgreSQL.
- Flyway migrations for the MVP schema (users, repositories, commits, branches) with `ltree`, `JSONB`, GiST/GIN indexes.
- Persistence adapters per outgoing port; recursive-CTE/`ltree` queries for history; **CAS branch updates**.
- OpenAPI spec (gate **G3** per feature) and controllers for:
  - Recipes: create, get, list mine, list public, update visibility, delete (owner).
  - Commits: create on branch (with expected head), get by hash, history (paginated).
  - Branches: create from commit, list, get, delete (not default).
  - Explore: basic search by name/owner.
  - Users: profile/handle, **delete account**.
- Authentication & authorization with Spring Security (ADR-003): sign-up/sign-in with username and password, JWT access tokens, rotating refresh tokens, sign-out/revocation; ownership/visibility checks.
- Cross-cutting: Problem Details error model, cursor pagination, validation, rate limiting, CORS for web, request logging/tracing, OpenAPI docs UI.
- Seed data: a few showcase recipes with history (Carbonara family) for demos and frontend development.
- Integration tests with Testcontainers; contract tests against the OpenAPI spec.
- **Exit:** full MVP flow executable via HTTP (e.g. Bruno/Postman collection), deployed to a staging environment.

---

## Part B — Frontend MVP

### Phase 3 — Brand Identity, Design System & App Shell
**Goal:** a modern, robust app with a recognisable identity from the very first screen. The agent leads all design decisions and presents them via gate **G4**.
- **Brand identity:** name confirmation (GastroGit / CommitCook / Fork & Knife), logo & app icon, colour palette (light + dark), typography, iconography, illustration and tone of voice ("kitchen meets terminal").
- **Design tokens** (colour, spacing, radius, elevation, motion) and a **component library**: buttons, inputs, ingredient row, quantity chip, step card, commit node, branch pill, empty states, skeleton loaders, error states (diff components are added in Phase 6).
- Responsive layouts: phone, tablet, desktop/web (side-by-side panels on wide screens).
- App shell: navigation, routing with deep links, theming, localisation (es/en), environment config, generated API client, error handling, offline/poor-network behaviour (graceful messages, retry, caching of viewed recipes).
- Authentication flow (sign up / sign in / sign out / **delete account**), including **Sign in with Apple** if any third-party social login is offered.
- Accessibility baseline: dynamic type, contrast (WCAG AA), screen-reader labels, tap-target sizes.
- Golden tests for core components; a component catalogue (e.g. Widgetbook) for review.
- **Exit:** approved identity + design system; shell running on iOS simulator, Android emulator and web.

### Phase 4 — MVP Features in the App
Each feature passes **G4** before implementation, built in the same order as the backend:
1. **Explore & My Recipes** — lists, search, recipe cards.
2. **Recipe view** — current head of a branch: ingredients, steps, metadata; branch switcher.
3. **Recipe editor / Commit composer** — edit ingredients & steps with unit-aware inputs, write a commit message, handle `NON_FAST_FORWARD` conflicts gracefully.
4. **History graph** — GitKraken/GitHub-network-style commit graph with branches; tap a node to view the commit.
5. **Branches** — create from any commit, list, delete.
6. **Profile** — user's recipes, settings, language, theme, delete account.
- **Exit:** complete MVP journey on all three platforms against staging.

### Phase 5 — MVP Hardening & Release
- [x] End-to-end tests of the main journeys; performance checks (graph rendering with long histories, API latency).
- [x] Security review (authz on every endpoint, input validation, secrets management, token-bucket rate limiting).
- [x] Observability in production: structured ECS logs, OpenTelemetry metrics & traces, privacy-safe crash boundary in the app.
- [x] **Store readiness** (see §8 checklist): privacy policy, terms & web account-deletion routes, App Store privacy labels / Play Data Safety, descriptions (es/en), age rating, review demo account (`docs/release/`).
- [x] Self-contained release packaging (`backend/Dockerfile`, `app/Dockerfile`, `infra/docker-compose.prod.yml`, `.github/workflows/release.yml`).
- **Exit:** MVP hardened and packaged for iOS, Android and web ([ADR-020](docs/decisions/020-phase-5-hardening-observability-ugc-and-release.md)).

---

## Part C — Post-MVP

### Phase 6 — Semantic Diff & Forks
First post-MVP increment; merge (Phase 7) depends on the diff engine built here.
- **Semantic Diff** — Domain (G1/G2): unit normalisation for comparison (0.15 kg ≡ 150 g), ingredient deltas (added / removed / quantity changed, absolute + %), step matching and deltas (added / removed / modified / reordered, time & temperature changes), metadata deltas.
- **Fork** — Domain (G1/G2): semantics of copying (or sharing) history and mandatory attribution to the original author/recipe.
- Persistence: fork storage strategy (D5), `forked_from_repo_id` lineage.
- API (G3): diff between any two commits (same recipe or across forks); fork a public recipe.
- App (G4): **Diff viewer** — side-by-side (wide screens) / stacked (phones), green for added/increased, red for removed/reduced, clear time/temperature changes; **Fork** action with attribution visible on the recipe and in the graph; "compare with…" entry points from history graph and commit view.

### Phase 7 — Three-Way Merge & Improvement Proposals
- Domain (G1/G2): LCA over the commit DAG, three-way merge of ingredients/steps/metadata, conflict model and conflict resolution rules, merge commits with two parents.
- Persistence: DAG traversal with `WITH RECURSIVE` including `merge_parent_id`.
- Proposals module: open/close/merge proposals from a fork or branch, review comments.
- App: merge preview, conflict resolution UI, proposals inbox.

### Phase 8 — Scaling & Baker's Percentages
- Domain (G1/G2): anchor ingredient, percentages relative to anchor, scaling by servings or by available quantity of an ingredient ("I only have 230 g of pasta"), rounding per unit type, non-linear rules if any (e.g. salt, spices, cooking times).
- API: on-the-fly scaling of any commit (no new commit unless the user saves it).
- App: scaling controls in recipe view and kitchen mode.

### Phase 9 — Cook Runs (Kitchen Mode)
- Domain (G1/G2): Cook Run tied to a commit hash, status, rating, tasting notes, photos.
- Interactive checklist with timers extracted from steps (keep screen awake, local notifications for timers).
- Media upload to object storage with resizing; **content moderation & reporting** (UGC requirements).
- App: kitchen mode UI optimised for use while cooking (large targets, high contrast).

### Phase 10 — Cookbooks, Discovery & Trending
- Cookbooks: collections of recipes, public/private.
- Social: stars/likes, follows (optional, validate scope).
- Advanced search using JSONB GIN (ingredients, time, difficulty).
- **CQRS-light:** domain events + outbox → projections/materialized views for popularity, fork trees, Cook Run success rates, best-rated variants.
- App: discovery feed, trending, recipe family tree.

---

## 6. Cross-Cutting Quality Standards
- **Testing pyramid:** domain unit tests (fast, exhaustive) → adapter integration tests (Testcontainers) → API contract tests → app widget/golden tests → a small set of E2E tests.
- **API evolution:** additive changes only; versioning strategy defined before first public release (mobile apps cannot be force-updated instantly — keep backward compatibility and add a minimum-supported-version check in the app).
- **Security:** OWASP ASVS basics, least privilege, no secrets in repo, dependency updates (Dependabot/Renovate).
- **Performance targets (initial):** p95 < 200 ms for reads, history of 1 000 commits renders smoothly.
- **Documentation:** ADRs, OpenAPI as living contract, README per module, domain glossary kept in sync with this plan.

---

## 7. Environments
| Environment | Purpose |
| --- | --- |
| Local | Docker Compose (Postgres, MinIO later, identity provider if self-hosted). |
| Staging | Auto-deployed from `main`; used by the app's internal builds. |
| Production | Tagged releases; backups and point-in-time recovery for PostgreSQL. |

Hosting provider to be decided in Phase 2/5 (container platform + managed PostgreSQL that supports `ltree`).

---

## 8. App Store & Play Store Compliance Track
Considered from the MVP onwards, not at the end:
- [x] **Account deletion** available inside the app (Apple 5.1.1(v); Google Play account-deletion policy, plus a web deletion URL `/account-deletion` for Play).
- [x] **Sign in with Apple** offered if any third-party/social login is offered (Apple 4.8) — N/A in MVP (first-party credentials only).
- [x] Privacy policy & terms accessible in-app (`/privacy`, `/terms`) and in store listings; accurate **App Privacy labels** and **Play Data Safety** form (`docs/release/store-compliance-and-privacy.md`).
- [x] Minimum functionality: the app must provide real native value, not be a thin web wrapper (Apple 4.2).
- [x] **User-generated content** (public recipes, photos, comments): report content (`POST /api/v1/reports`), block users (`PUT/DELETE/GET /api/v1/users/me/blocks`), moderation process and contact info (Apple 1.2) — required as soon as content is public.
- [x] Permissions requested only when needed with clear purpose strings (camera/photos in Phase 9, notifications for timers).
- [ ] Target the latest required Android API level; iOS built with the required Xcode/SDK (verified in store submission CI).
- [x] Demo account (`@oscar`) and review notes for App Review (`docs/release/store-compliance-and-privacy.md`).
- [x] Age rating questionnaire; no tracking without ATT consent (avoid tracking SDKs in MVP).
- [x] Accessibility and localisation (es/en) in listings and app.
- [x] GDPR: data export/deletion (`GET /api/v1/users/me/export`, `DELETE /api/v1/users/me`), legal basis, anonymisation of surviving fork commits on account deletion ([ADR-014](docs/decisions/014-identity-auth-and-account-deletion.md)).

---

## 9. Definition of Done (per feature)
1. Domain model and behaviour approved (G1, G2) and recorded in an ADR.
2. Domain code pure and unit-tested; ArchUnit rules pass.
3. API contract approved (G3), implemented, integration- and contract-tested.
4. UX approved (G4), implemented with design-system components, localised (es/en), accessible, with loading/empty/error states.
5. Works on iOS, Android and web.
6. CI green; documentation updated.

---

## 10. Open Decisions & Risks
| # | Topic | Status |
| --- | --- | --- |
| D1 | Frontend framework (Flutter recommended vs. React Native/Expo). | ✅ Flutter — [ADR-002](docs/decisions/002-frontend-stack-flutter.md) |
| D2 | Identity provider (self-hosted Keycloak vs. managed). | ✅ No external IdP: Spring Security access + refresh tokens — [ADR-003](docs/decisions/003-authentication-spring-security-tokens.md) (details in P2) |
| D3 | Domain model style: Java records vs. Lombok `@Value` (skill convention). | ✅ Lombok `@Value`/`@Builder` — [ADR-004](docs/decisions/004-domain-model-style-lombok.md) |
| D4 | Ingredient identity: free text vs. curated catalogue (affects diff quality, search, i18n). | ✅ Deterministic slug + display name — [ADR-007](docs/decisions/007-ingredients-identity-and-model.md) |
| D5 | Fork storage: copy commits vs. share content-addressed commits. | ✅ Start fork from source head commit + immutable attribution snapshot (`ON DELETE SET NULL` keeps fork if original is deleted) — [ADR-021](docs/decisions/021-phase-6-semantic-diff-and-forks.md) |
| D6 | Step matching strategy for diff: stable IDs vs. similarity (Levenshtein/Jaro-Winkler) vs. hybrid. | ✅ Hybrid: exact `StepId` pass + normalised Levenshtein similarity (`>= 0.75`) fallback — [ADR-021](docs/decisions/021-phase-6-semantic-diff-and-forks.md) |
| D7 | Final product name and brand. | ✅ GastroGit, warm editorial "kitchen meets terminal" — [ADR-017](docs/decisions/017-brand-identity-and-design-system.md) |
| D8 | Hosting provider & release strategy. | ✅ Self-contained Docker + Nginx + OTel stack & CI release pipelines — [ADR-020](docs/decisions/020-phase-5-hardening-observability-ugc-and-release.md) |
| R1 | Unit normalisation across volume↔mass needs ingredient densities — scope carefully (Phase 6: start without cross-dimension conversion). | ✅ Mitigated in P6: same-dimension normalisation (`MASS` in `g`, `VOLUME` in `ml`, identical `COUNT` unit) — [ADR-021](docs/decisions/021-phase-6-semantic-diff-and-forks.md) |
| R2 | Commit-graph rendering performance on low-end devices with long histories. | Risk |
| R3 | Store rejection due to UGC/moderation gaps once recipes are public. | Risk — mitigated by §8 |
