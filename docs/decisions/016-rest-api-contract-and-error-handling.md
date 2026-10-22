# ADR-016: REST API contract, atomic recipe creation, cursor pagination, and RFC 9457 Problem Details

- **Status:** Accepted
- **Date:** 2026-10-22
- **Gate:** G3 (Contract)
- **Feature / Phase:** Phase 2 – Feature 5, 6, 7 & 8 (REST API & Cross-Cutting)

## Context

Phase 2 exposes the `identity`, `versioning`, and `discovery` modules over HTTP following our API-first OpenAPI 3.1 workflow (`/api/openapi.yaml` → `openapi-generator-maven-plugin` generating `Web*` DTOs and controller interfaces). We need uniform conventions for resource addressing, recipe creation, pagination, and machine-readable error responses (RFC 9457 Problem Details).

## Decision

### 1. API Versioning & Resource Addressing

- All business endpoints live under `/api/v1`.
- Recipes are addressed either by their canonical chef/slug coordinates (`/api/v1/recipes/{ownerHandle}/{recipeSlug}`) or by `UUID` where appropriate, keeping URLs human-readable and aligned with `go_router` deep links (`/oscar/carbonara-clasica/commits/<hash>`).
- Commits inside a recipe can be fetched by full 64-char `commitHash` (or UUID).

### 2. Atomic Recipe Creation (`POST /api/v1/recipes`)

- Because `Branch` requires a non-null `headCommitId` ([ADR-012](012-branch-model-and-fast-forward-rules.md)), a recipe is never created in an empty/unborn state.
- `POST /api/v1/recipes` accepts:
  - Recipe metadata (`name`, optional `description`, `visibility`).
  - Initial commit payload (`initialCommitMessage` defaulting to `"Initial recipe"`, and `initialSnapshot` containing `ingredients`, `steps`, `metadata`).
- In a single `@Transactional` use case (`CreateRecipePort`):
  1. Creates and persists `Recipe` (with `defaultBranchId = null` initially).
  2. Creates and persists the root `Commit` (`Commit.createRoot(...)`).
  3. Creates and persists the default `Branch` (`BranchName.MAIN` pointing to `rootCommit.id`).
  4. Updates `Recipe` with `defaultBranchId = mainBranch.id`.

### 3. Cursor-Based Pagination

- List endpoints (`GET /api/v1/recipes`, `GET /api/v1/users/{handle}/recipes`, `GET /api/v1/explore/recipes`, and commit history `GET .../commits`) use opaque Base64URL cursor pagination (`?cursor=<opaque>&limit=<1..100>`, default `20`):
  - Response wrapper `WebPage<T>` contains `items` (`List<T>`), `nextCursor` (`String`, nullable), and `hasMore` (`boolean`).
  - For recipe lists and explore: cursor encodes `(createdAt, id)` ordered by `created_at DESC, id DESC`.
  - For commit history: cursor encodes the offset/commit position along the traversal from the requested branch/head commit.

### 4. RFC 9457 Problem Details Error Contract

- Every error response returns `application/problem+json` with standard RFC 9457 fields (`type`, `title`, `status`, `detail`, `instance`) plus stable extension properties consumed by the Flutter app:
  - `errorCode` (`String` enum-like constant)
  - `timestamp` (`Instant`)
  - `fieldErrors` (optional list of `{ field, message }` for `400` validation failures)

| Exception / Condition | HTTP Status | `errorCode` |
| --- | --- | --- |
| `InvalidQuantityException`, `InvalidIngredientException`, `InvalidCookingStepException`, `InvalidRecipeSnapshotException`, `InvalidRecipeException`, `InvalidCommitException`, `InvalidBranchException`, `InvalidCommitGraphException`, `InvalidUserException`, Bean Validation | `400 Bad Request` | `VALIDATION_ERROR` |
| `AuthenticationFailedException`, invalid/expired JWT or refresh token | `401 Unauthorized` | `AUTHENTICATION_FAILED` |
| `TokenCompromisedException` (refresh token reuse detected) | `401 Unauthorized` | `TOKEN_COMPROMISED` |
| Private recipe accessed by non-owner, or non-owner mutating recipe/branch/commit | `403 Forbidden` | `ACCESS_DENIED` |
| Recipe, Commit, Branch, or User not found (or private recipe hidden when configured) | `404 Not Found` | `RESOURCE_NOT_FOUND` |
| `NonFastForwardException` (CAS failure or non-FF commit parent) | `409 Conflict` | `NON_FAST_FORWARD` |
| Duplicate recipe slug for owner, duplicate branch name, or `DuplicateHandleException` | `409 Conflict` | `RESOURCE_CONFLICT` |
| Rate limit exceeded on auth/write endpoints | `429 Too Many Requests` | `RATE_LIMIT_EXCEEDED` |

## Alternatives considered

- **Two-step recipe creation (empty repository + first push):** rejected because it introduces nullable `head_commit_id` on branches and awkward "unborn branch" states in the UI.
- **Offset/page-number pagination:** rejected because cursor pagination is stable under concurrent inserts and specified in `PROJECT_PLAN.md §2.1`.

## Consequences

- Single OpenAPI 3.1 contract in `/api/openapi.yaml` drives both backend `Web*` DTO generation and Phase 3 Flutter client generation.
