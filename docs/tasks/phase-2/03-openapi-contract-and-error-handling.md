# Task 03 — OpenAPI Contract, Codegen (`Web*`), Pagination & Problem Details

- **Phase:** Phase 2 — Persistence, REST API & Security
- **Module:** `api/openapi.yaml`, `backend/pom.xml`, `com.gastrogit.*.infrastructure.in`
- **Decision Record:** [ADR-001](../../decisions/001-hexagonal-modular-monolith.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md)
- **Depends On:** [Task 01 — Identity Domain & Application Core](01-identity-domain-and-application.md), [Task 02 — Database Schema & Flyway Migrations](02-database-schema-and-migrations.md)
- **Suggested Branch:** `feat/openapi-contract-and-errors`

---

## 1. Objective

Define the complete MVP OpenAPI 3.1 contract in `api/openapi.yaml`, configure `openapi-generator-maven-plugin` and `MapStruct` in `backend/pom.xml` to generate `Web*` DTOs and Spring MVC API interfaces, implement the cursor pagination helper, and implement the global RFC 9457 Problem Details exception handler (`GlobalExceptionHandler`) mapping all domain and security exceptions to stable `errorCode`s.

---

## 2. Architectural Constraints

1. **Single Source of Truth (`/api/openapi.yaml`):** All REST paths, request/response schemas, and error payloads live in `/api/openapi.yaml`. Generated model classes are prefixed with `Web` (e.g. `WebRecipeResponse`, `WebCommitResponse`, `WebRecipeSnapshot`).
2. **Compiler & Spotless Exclusions:** Generated sources under `target/generated-sources/openapi` must be excluded from Spotless and Error Prone warnings (`-XepExcludedPaths:.*/target/generated-sources/.*` is already configured in `backend/pom.xml`).
3. **Hexagonal Layering (`HexagonalArchitectureTest`):**
   - Generated API interfaces and `Web*` DTOs must be placed in `com.gastrogit.<module>.infrastructure.in.web.spec` (or shared `com.gastrogit.shared.infrastructure.in.web` if adjusted, **note:** `HexagonalArchitectureTest.module_adapters_are_independent` forbids `com.gastrogit.(*).infrastructure..` slices from depending on another module's `infrastructure` slice!).
   - **Important ArchUnit detail:** Because `module_adapters_are_independent` checks `slices().matching("com.gastrogit.(*).infrastructure..").should().notDependOnEachOther()`, each module's controller in `com.gastrogit.<module>.infrastructure.in` must only depend on generated classes in its own module (`com.gastrogit.<module>.infrastructure.in.generated..`) **or** in a top-level non-slice package outside `infrastructure` if needed. Generating per-tag/module or configuring OpenAPI generator package per module (or placing generated DTOs in `com.gastrogit.openapi.model` outside `..infrastructure..`) ensures zero ArchUnit slice violations.
   - Specifically: `HexagonalArchitectureTest` defines `INFRASTRUCTURE = "com.gastrogit.(*).infrastructure.."` and `layers_are_respected` only considers dependencies in `..domain..`, `..application..`, and `..infrastructure..`. If generated OpenAPI models/interfaces are placed in `com.gastrogit.api.generated.model` and `com.gastrogit.api.generated.api` (or per-module), verify `HexagonalArchitectureTest` passes!

---

## 3. Package & File Structure to Create / Modify

```text
api/
└── openapi.yaml

backend/
├── pom.xml
└── src/main/java/com/gastrogit/
    ├── identity/infrastructure/in/error/
    │   └── IdentityExceptionHandler.java
    └── versioning/infrastructure/in/error/
        └── VersioningExceptionHandler.java

backend/src/test/java/com/gastrogit/
└── ErrorHandlingContractTest.java
```

*(Note: Keep exception handlers per module or in a shared non-cross-adapter structure so `module_adapters_are_independent` passes 100 %.)*

---

## 4. Detailed Specifications

### 4.1 Maven Plugins & Dependencies (`backend/pom.xml`)

1. Add **MapStruct** (`org.mapstruct:mapstruct` + `mapstruct-processor` + `lombok-mapstruct-binding` in `maven-compiler-plugin` `annotationProcessorPaths`).
2. Add **`openapi-generator-maven-plugin`** (`org.openapitools:openapi-generator-maven-plugin`) bound to `generate-sources`:
   - `inputSpec`: `${project.basedir}/../api/openapi.yaml`
   - `generatorName`: `spring`
   - `modelNamePrefix`: `Web`
   - `apiPackage`: `com.gastrogit.api.generated`
   - `modelPackage`: `com.gastrogit.api.generated.model`
   - `configOptions`:
     - `interfaceOnly`: `true`
     - `useSpringBoot3`: `true`
     - `useTags`: `true`
     - `openApiNullable`: `false`
     - `documentationProvider`: `none`

---

### 4.2 OpenAPI 3.1 Endpoints & Schemas (`api/openapi.yaml`)

Define the full MVP specification under `/api/v1`:

#### Auth & Users (`IdentityApi`)
- `POST /api/v1/auth/register` → `201 Created` (`WebAuthResponse`: `user`, `accessToken`, `expiresIn`, `refreshToken`)
- `POST /api/v1/auth/login` → `200 OK` (`WebAuthResponse`)
- `POST /api/v1/auth/refresh` → `200 OK` (`WebAuthResponse`; accepts optional `WebRefreshRequest` body or `gastrogit_refresh_token` cookie)
- `POST /api/v1/auth/logout` → `204 No Content`
- `GET /api/v1/users/me` → `200 OK` (`WebUserProfileResponse`)
- `DELETE /api/v1/users/me` → `204 No Content`
- `GET /api/v1/users/{handle}` → `200 OK` (`WebPublicUserProfileResponse`)

#### Recipes (`RecipesApi`)
- `POST /api/v1/recipes` → `201 Created` (`WebRecipeDetailResponse`)
  - Request `WebCreateRecipeRequest`: `name`, `description` (optional), `visibility` (`PUBLIC` | `PRIVATE`), `initialCommitMessage` (optional, default `"Initial recipe"`), `initialSnapshot` (`WebRecipeSnapshot`).
- `GET /api/v1/recipes` → `200 OK` (`WebRecipePageResponse` — lists authenticated user's own recipes, public + private, cursor-paginated).
- `GET /api/v1/users/{ownerHandle}/recipes` → `200 OK` (`WebRecipePageResponse` — lists public recipes of `{ownerHandle}`, or all if requester is `{ownerHandle}`).
- `GET /api/v1/recipes/{ownerHandle}/{recipeSlug}` → `200 OK` (`WebRecipeDetailResponse`, including default branch head commit summary).
- `PATCH /api/v1/recipes/{ownerHandle}/{recipeSlug}/visibility` → `200 OK` (`WebRecipeDetailResponse`).
- `DELETE /api/v1/recipes/{ownerHandle}/{recipeSlug}` → `204 No Content`.

#### Commits & History (`CommitsApi`)
- `POST /api/v1/recipes/{ownerHandle}/{recipeSlug}/branches/{branchName}/commits` → `201 Created` (`WebCommitDetailResponse`)
  - Note:since `branchName` can contain `/` (e.g. `exp/more-pepper`), also support passing `branchName` in the request body on `POST /api/v1/recipes/{ownerHandle}/{recipeSlug}/commits` (`WebCreateCommitRequest`: `branchName`, `expectedHeadCommitId`, `message`, `snapshot`) so hierarchical branch names with slashes never hit URL path-matching ambiguity!
- `GET /api/v1/recipes/{ownerHandle}/{recipeSlug}/commits/{commitRef}` → `200 OK` (`WebCommitDetailResponse` by 64-char `commitHash` or `UUID`).
- `GET /api/v1/recipes/{ownerHandle}/{recipeSlug}/history` → `200 OK` (`WebCommitHistoryResponse`: `commits` list with parent IDs, `branches` list with head commit IDs, `firstParentOnly` boolean query param, `branch` query param defaulting to default branch, `cursor`, `limit`).

#### Branches (`BranchesApi`)
- `POST /api/v1/recipes/{ownerHandle}/{recipeSlug}/branches` → `201 Created` (`WebBranchResponse`)
  - Request `WebCreateBranchRequest`: `name` (e.g. `"exp/more-pepper"`), `sourceCommitId` (`UUID`).
- `GET /api/v1/recipes/{ownerHandle}/{recipeSlug}/branches` → `200 OK` (`List<WebBranchResponse>`).
- `DELETE /api/v1/recipes/{ownerHandle}/{recipeSlug}/branches` (with `?name=exp/more-pepper` query parameter to safely support `/` in branch names) → `204 No Content`.

#### Discovery / Explore (`ExploreApi`)
- `GET /api/v1/explore/recipes` → `200 OK` (`WebRecipePageResponse`, query params: `q` optional search string matching recipe name/slug or owner handle, `cursor`, `limit`).

---

### 4.3 RFC 9457 Problem Details Mapping ([ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md))

Create `@RestControllerAdvice` handling:
- Domain validation exceptions (`InvalidQuantityException`, `InvalidIngredientException`, `InvalidCookingStepException`, `InvalidRecipeSnapshotException`, `InvalidRecipeException`, `InvalidCommitException`, `InvalidBranchException`, `InvalidCommitGraphException`, `InvalidUserException`) and Spring `MethodArgumentNotValidException` → `HTTP 400` with `property("errorCode", "VALIDATION_ERROR")`.
- `AuthenticationFailedException` → `HTTP 401` with `property("errorCode", "AUTHENTICATION_FAILED")`.
- `TokenCompromisedException` → `HTTP 401` with `property("errorCode", "TOKEN_COMPROMISED")`.
- `NonFastForwardException` → `HTTP 409` with `property("errorCode", "NON_FAST_FORWARD")`.
- `DuplicateHandleException` / duplicate slug or branch → `HTTP 409` with `property("errorCode", "RESOURCE_CONFLICT")`.
- Not found exceptions → `HTTP 404` with `property("errorCode", "RESOURCE_NOT_FOUND")`.
- Access denied exceptions → `HTTP 403` with `property("errorCode", "ACCESS_DENIED")`.

---

## 5. Required Test Scenarios (`ErrorHandlingContractTest`)

1. OpenAPI code generation produces `Web*` classes during `mvn test-compile` without warnings.
2. Each mapped domain exception returns `application/problem+json` with the exact HTTP status and `$.errorCode` defined in ADR-016.
3. `HexagonalArchitectureTest` passes with generated classes present on the classpath.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply test
```

- [ ] `openapi-generator-maven-plugin` generates all `Web*` DTOs and API interfaces cleanly.
- [ ] `ErrorHandlingContractTest` and `HexagonalArchitectureTest` pass.
- [ ] Zero Error Prone warnings and Spotless check is clean.
