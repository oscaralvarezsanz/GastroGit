# Decision Records

Short records of architecture and domain decisions. Each approved gate (G1–G4) or significant technical choice gets one.

- File name: `NNN-kebab-title.md`, numbered in sequence and never reused.
- Once a record is **Accepted** it is never rewritten. To change a decision, write a new ADR and mark the old one **Superseded by ADR-NNN**.
- Use [`000-template.md`](000-template.md).

| ADR | Title | Status |
| --- | --- | --- |
| [001](001-hexagonal-modular-monolith.md) | Hexagonal modular monolith on Spring Boot 4 / Java 21 | Accepted |
| [002](002-frontend-stack-flutter.md) | Frontend stack: Flutter | Accepted |
| [003](003-authentication-spring-security-tokens.md) | Authentication: Spring Security with access and refresh tokens | Accepted (completed by [ADR-014](014-identity-auth-and-account-deletion.md)) |
| [004](004-domain-model-style-lombok.md) | Domain model style: Lombok `@Value` / `@Builder` | Accepted |
| [005](005-repository-and-delivery-conventions.md) | Monorepo, trunk-based development, CI | Accepted |
| [006](006-quantities-and-units.md) | Quantities & Units domain model and behaviour | Accepted |
| [007](007-ingredients-identity-and-model.md) | Ingredient identity and `RecipeIngredient` model | Accepted |
| [008](008-cooking-steps-and-temperature.md) | Cooking Steps, `StepId`, and `Temperature` domain model | Accepted |
| [009](009-recipe-snapshot-and-metadata.md) | `RecipeSnapshot`, `CookingMetadata`, and canonical SHA-256 hashing | Accepted |
| [010](010-recipe-repository-domain-model.md) | `Recipe` (Repository) domain model and visibility rules | Accepted |
| [011](011-commit-model-and-merkle-hashing.md) | `Commit` domain model and Merkle DAG SHA-256 hashing | Accepted |
| [012](012-branch-model-and-fast-forward-rules.md) | `Branch` domain model, naming rules, and fast-forward semantics | Accepted |
| [013](013-commit-graph-history-and-lca.md) | `CommitGraph`, history traversal, and in-memory LCA | Accepted |
| [014](014-identity-auth-and-account-deletion.md) | Identity domain model, password hashing, token lifecycle, and account deletion | Accepted |
| [015](015-persistence-schema-ltree-and-cas.md) | PostgreSQL persistence schema, `ltree` path materialisation, and content-addressed commit reuse | Accepted |
| [016](016-rest-api-contract-and-error-handling.md) | REST API contract, atomic recipe creation, cursor pagination, and RFC 9457 Problem Details | Accepted |
| [017](017-brand-identity-and-design-system.md) | Brand identity and design system ("kitchen meets terminal") | Accepted |
| [018](018-flutter-app-shell-architecture.md) | Flutter app shell architecture, navigation, session handling and offline behaviour | Accepted |
| [019](019-phase-4-mvp-app-ux.md) | Phase 4 MVP app features UX — "Kitchen First, Git Under the Hood" | Accepted |
| [020](020-phase-5-hardening-observability-ugc-and-release.md) | Phase 5 MVP hardening, OpenTelemetry observability, UGC compliance, and self-contained release | Accepted |
| [021](021-phase-6-semantic-diff-and-forks.md) | Phase 6 Semantic Diff engine, unit normalisation, hybrid step matching, and Fork lineage | Accepted |
