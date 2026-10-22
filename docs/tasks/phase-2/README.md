# Phase 2 — Persistence, REST API & Security: Task Specifications

> **Goal:** Expose the Phase 1 pure domain core through a secure, documented REST API backed by PostgreSQL 17 (`ltree`, `JSONB`, recursive CTEs, Compare-And-Swap branch updates), API-first OpenAPI 3.1 (`Web*` DTOs + MapStruct), Spring Security self-issued tokens (RS256 access JWT + rotating opaque refresh tokens), RFC 9457 Problem Details, and Testcontainers integration tests.

Each task file in this directory is a self-contained, executable specification created after passing **Gate G1/G2 (Domain & Persistence)** and **Gate G3 (Contract)** with the developer.

## Execution Workflow

1. **Validate G1 + G2 + G3** for the feature and record the ADR in [`docs/decisions/`](../../decisions/README.md).
2. **Generate the task spec** (`NN-<feature-slug>.md`) in this folder.
3. **Implement & verify** following the task spec on branch `feat/<module>-<short-desc>`:
   - Run `mvn -f backend/pom.xml spotless:apply test` for unit + ArchUnit tests.
   - Run `mvn -f backend/pom.xml spotless:apply verify` to include `*IT` Testcontainers integration tests.
4. Proceed to the next feature only when the current feature passes all acceptance criteria.

## Phase 2 Feature Index

| # | Feature | Module | ADR | Spec File | Status |
| --- | --- | --- | --- | --- | --- |
| 01 | **Identity Domain & Application Core** | `identity` | [ADR-003](../../decisions/003-authentication-spring-security-tokens.md), [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md) | [01-identity-domain-and-application.md](01-identity-domain-and-application.md) | Spec Ready |
| 02 | **Database Schema & Flyway Migrations (`ltree`, `JSONB`)** | `infra / db` | [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md) | [02-database-schema-and-migrations.md](02-database-schema-and-migrations.md) | Spec Ready |
| 03 | **OpenAPI Contract, Codegen (`Web*`) & Problem Details** | `api / cross-cutting` | [ADR-001](../../decisions/001-hexagonal-modular-monolith.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md) | [03-openapi-contract-and-error-handling.md](03-openapi-contract-and-error-handling.md) | Spec Ready |
| 04 | **Identity Persistence, Spring Security (RS256 + Refresh Rotation) & Auth API** | `identity` | [ADR-003](../../decisions/003-authentication-spring-security-tokens.md), [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md) | [04-identity-persistence-security-and-api.md](04-identity-persistence-security-and-api.md) | Spec Ready |
| 05 | **Versioning Persistence Adapters (`JSONB` Snapshot, `ltree`, CAS)** | `versioning` | [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md) | [05-versioning-persistence-adapters.md](05-versioning-persistence-adapters.md) | Spec Ready |
| 06 | **Recipes Application & REST API (Atomic Create, Visibility, Delete)** | `versioning` | [ADR-010](../../decisions/010-recipe-repository-domain-model.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md) | [06-recipes-application-and-api.md](06-recipes-application-and-api.md) | Spec Ready |
| 07 | **Commits, Branches & History Application & REST API** | `versioning` | [ADR-011](../../decisions/011-commit-model-and-merkle-hashing.md), [ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md), [ADR-013](../../decisions/013-commit-graph-history-and-lca.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md) | [07-commits-branches-history-api.md](07-commits-branches-history-api.md) | Spec Ready |
| 08 | **Discovery (Explore/Search), Seed Data & End-to-End Verification** | `discovery` | [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md) | [08-discovery-seed-and-e2e-verification.md](08-discovery-seed-and-e2e-verification.md) | Spec Ready |
