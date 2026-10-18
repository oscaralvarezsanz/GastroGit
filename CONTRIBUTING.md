# Contributing to GastroGit

## Branching model: trunk-based

- `main` is always releasable and protected: no direct pushes, CI must pass, PRs are **squash-merged**.
- Work happens on short-lived branches cut from `main`, ideally lasting no more than a few days:

| Prefix | Use |
| --- | --- |
| `feat/<scope>-<short-desc>` | New feature, e.g. `feat/kitchen-quantities` |
| `fix/<short-desc>` | Bug fix |
| `docs/…`, `chore/…`, `ci/…`, `refactor/…`, `test/…` | Everything else |

- Releases are tags on `main` (`backend-vX.Y.Z`, `app-vX.Y.Z`). Staging deploys automatically from `main` (Phase 2+).

## Commit messages: Conventional Commits

```
<type>(<optional scope>): <imperative summary>

[optional body]

[optional footer, e.g. BREAKING CHANGE: ..., Refs: ADR-005]
```

- **Types:** `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
- **Scopes:** `backend`, `app`, `api`, `infra`, `docs`, `deps`, or a module name: `identity`, `versioning`, `kitchen`, `discovery`.
- The **PR title** is checked by CI (it becomes the squash commit on `main`).

Examples: `feat(versioning): reject non-fast-forward branch updates`, `ci: cache Flutter SDK`.

## Feature workflow (validation gates)

Each feature follows the gates in [PROJECT_PLAN.md §0](PROJECT_PLAN.md#0-working-agreement-mandatory-for-the-implementing-agent):

1. **G1 Domain model** and **G2 Behaviour** are approved before any domain code.
2. **G3 Contract** (OpenAPI) is approved before API code.
3. **G4 UX** is approved before frontend code.
4. Every approved decision is recorded as an ADR in [`docs/decisions/`](docs/decisions).

The Definition of Done is in [PROJECT_PLAN.md §9](PROJECT_PLAN.md#9-definition-of-done-per-feature).

## Code style

- `.editorconfig` applies everywhere: LF line endings, UTF-8.
- Java: `./mvnw spotless:apply` (palantir-java-format). Error Prone runs on every compile.
- Dart: `dart format` and `flutter analyze` (strict).
- Architecture rules are tests: see `backend/src/test/java/com/gastrogit/architecture`.
