# Phase 1 — Pure Domain Core: Task Specifications

> **Goal:** Build the "Git for cooking" engine running in memory, 100 % unit-tested (`JUnit 5` + `AssertJ`), with zero framework dependencies (`java.*` and `lombok.*` only, enforced by `HexagonalArchitectureTest`).

Each task file in this directory is a self-contained, executable specification created after passing **Gate G1 (Domain Model)** and **Gate G2 (Behaviour)** with the developer.

## Execution Workflow

1. **Validate G1 + G2** for the next feature in order and record the ADR in [`docs/decisions/`](../../decisions/README.md).
2. **Generate the task spec** (`NN-<feature-slug>.md`) in this folder.
3. **Implement & verify** following the task spec on branch `feat/<module>-<short-desc>`:
   - Run `mvn -f backend/pom.xml spotless:apply test` to format, compile with Error Prone, and run unit + ArchUnit tests.
4. Proceed to the next feature only when the current feature passes all acceptance criteria.

## Phase 1 Feature Index

| # | Feature | Module | ADR | Spec File | Status |
| --- | --- | --- | --- | --- | --- |
| 01 | **Quantities & Units** | `kitchen` | [ADR-006](../../decisions/006-quantities-and-units.md) | [01-quantities-and-units.md](01-quantities-and-units.md) | Spec Ready |
| 02 | **Ingredients** | `kitchen` | [ADR-007](../../decisions/007-ingredients-identity-and-model.md) | [02-ingredients.md](02-ingredients.md) | Spec Ready |
| 03 | **Cooking Steps** | `kitchen` | [ADR-008](../../decisions/008-cooking-steps-and-temperature.md) | [03-cooking-steps.md](03-cooking-steps.md) | Spec Ready |
| 04 | **Recipe Snapshot & Metadata (incl. SHA-256)** | `kitchen` | [ADR-009](../../decisions/009-recipe-snapshot-and-metadata.md) | [04-recipe-snapshot-and-metadata.md](04-recipe-snapshot-and-metadata.md) | Spec Ready |
| 05 | **Recipe (Repository)** | `versioning` | [ADR-010](../../decisions/010-recipe-repository-domain-model.md) | [05-recipe-repository.md](05-recipe-repository.md) | Spec Ready |
| 06 | **Commit** | `versioning` | [ADR-011](../../decisions/011-commit-model-and-merkle-hashing.md) | [06-commit.md](06-commit.md) | Spec Ready |
| 07 | **Branch** | `versioning` | [ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md) | [07-branch.md](07-branch.md) | Spec Ready |
| 08 | **History & DAG Traversal** | `versioning` | [ADR-013](../../decisions/013-commit-graph-history-and-lca.md) | [08-history.md](08-history.md) | Spec Ready |
