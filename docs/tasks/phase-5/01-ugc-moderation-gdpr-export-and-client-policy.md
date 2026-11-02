# Task 01 — UGC Moderation (Report Recipe & Block Chef), GDPR Data Export & Client Version Policy

- **Phase:** Phase 5 — MVP Hardening & Release
- **Module:** `api/openapi.yaml`, `com.gastrogit.identity`, `com.gastrogit.discovery`, `backend/src/main/resources/db/migration`
- **Decision Record:** [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)
- **Depends On:** Phase 4
- **Suggested Branch:** `feat/backend-ugc-export-and-policy`

---

## 1. Objective

Extend the OpenAPI 3.1 contract (`api/openapi.yaml`), database schema (`V3__phase5_moderation_and_blocks.sql`), and backend modules to support the four store- and release-mandated capabilities defined in [ADR-020 §§3–5](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md):

1. **UGC Content Reporting (`POST /api/v1/reports`):** Allows any authenticated chef to report a public recipe (`SPAM`, `INAPPROPRIATE`, `COPYRIGHT`, `OTHER`) to satisfy Apple App Store Guideline 1.2 and Google Play UGC policy.
2. **Chef Blocking (`PUT /api/v1/users/me/blocks/{handle}`, `DELETE /api/v1/users/me/blocks/{handle}`, `GET /api/v1/users/me/blocks`):** Allows an authenticated chef to block/unblock another chef and automatically filters blocked chefs' recipes out of `GET /api/v1/explore/recipes`.
3. **GDPR Personal Data Export (`GET /api/v1/users/me/export`):** Returns a complete, portable JSON archive of the authenticated user's profile, owned recipes, branches, authored commits (with full snapshots), and blocked handles (`PROJECT_PLAN.md` §8).
4. **Client Version Compatibility Policy (`GET /api/v1/meta/client-policy`):** Public endpoint returning `apiVersion`, `minSupportedAppVersion`, and `latestAppVersion` (`PROJECT_PLAN.md` §6).

---

## 2. Architectural Constraints

1. **Zero Module Cycles (`HexagonalArchitectureTest.modules_are_free_of_cycles`):**
   - Because `versioning` already depends on `identity` (`GetUserProfilePort`), `identity` **must not** import any package from `com.gastrogit.versioning..` or `com.gastrogit.discovery..`.
   - `PostgresUserDataExportRepository` in `com.gastrogit.identity.infrastructure.out.persistence` queries the `repositories`, `branches`, and `commits` tables directly via Spring's `JdbcClient` (the same pattern used by `PostgresRecipeSearchRepository` in `discovery`) to assemble the user's GDPR data export without creating a module dependency cycle.
   - Similarly, `PostgresContentReportRepository` resolves `target_repo_id` from `(ownerHandle, recipeSlug)` via a lightweight `JdbcClient` lookup on `repositories JOIN users` so `identity` never depends on `versioning`.
2. **Adapter Independence (`HexagonalArchitectureTest.module_adapters_are_independent`):**
   - `com.gastrogit.(*).infrastructure..` slices must never depend on each other.
   - `PostgresRecipeSearchRepository` in `discovery.infrastructure.out.persistence` filters out blocked users directly in SQL against the `user_blocks` table.
3. **Pure Java Domain (`HexagonalArchitectureTest.domain_is_pure_java`):**
   - `UserBlock`, `ContentReport`, `ReportReason`, `ReportStatus`, `UserDataExport`, and `ClientPolicy` in `com.gastrogit.identity.domain.model` use only `java.*` and `lombok.*` (`@Value`, `@Builder(toBuilder = true)`).

---

## 3. Package & File Structure to Create / Modify

```text
api/
└── openapi.yaml                                                      (MODIFY)

backend/src/main/resources/db/migration/
└── V3__phase5_moderation_and_blocks.sql                              (CREATE)

backend/src/main/java/com/gastrogit/
├── identity/
│   ├── domain/
│   │   └── model/
│   │       ├── ClientPolicy.java                                     (CREATE)
│   │       ├── ContentReport.java                                    (CREATE)
│   │       ├── ReportReason.java                                     (CREATE)
│   │       ├── ReportStatus.java                                     (CREATE)
│   │       ├── UserBlock.java                                        (CREATE)
│   │       └── UserDataExport.java                                   (CREATE)
│   ├── application/
│   │   ├── port/
│   │   │   ├── in/
│   │   │   │   ├── ExportUserDataPort.java                           (CREATE)
│   │   │   │   ├── GetClientPolicyPort.java                          (CREATE)
│   │   │   │   ├── ManageUserBlockPort.java                          (CREATE)
│   │   │   │   └── ReportContentPort.java                            (CREATE)
│   │   │   └── out/
│   │   │       ├── ContentReportRepository.java                      (CREATE)
│   │   │       ├── UserBlockRepository.java                          (CREATE)
│   │   │       └── UserDataExportRepository.java                     (CREATE)
│   │   └── service/
│   │       ├── ClientPolicyApplicationService.java                   (CREATE)
│   │       ├── ModerationApplicationService.java                     (CREATE)
│   │       └── UserDataExportApplicationService.java                 (CREATE)
│   └── infrastructure/
│       ├── config/
│       │   ├── ClientPolicyProperties.java                           (CREATE)
│       │   └── SecurityConfig.java                                   (MODIFY)
│       ├── in/web/
│       │   ├── IdentityController.java                               (MODIFY)
│       │   ├── IdentityWebMapper.java                                (MODIFY)
│       │   └── MetaAndModerationController.java                      (CREATE)
│       └── out/persistence/
│           ├── PostgresContentReportRepository.java                  (CREATE)
│           ├── PostgresUserBlockRepository.java                      (CREATE)
│           └── PostgresUserDataExportRepository.java                 (CREATE)
└── discovery/
    ├── application/
    │   ├── port/
    │   │   ├── in/ExploreRecipesPort.java                            (MODIFY)
    │   │   └── out/RecipeSearchRepository.java                       (MODIFY)
    │   └── service/ExploreRecipesApplicationService.java             (MODIFY)
    └── infrastructure/
        ├── in/web/ExploreController.java                             (MODIFY)
        └── out/persistence/PostgresRecipeSearchRepository.java       (MODIFY)

backend/src/test/java/com/gastrogit/
├── identity/
│   ├── domain/model/
│   │   ├── ContentReportTest.java                                    (CREATE)
│   │   └── UserBlockTest.java                                        (CREATE)
│   ├── application/service/
│   │   ├── ModerationApplicationServiceTest.java                     (CREATE)
│   │   └── UserDataExportApplicationServiceTest.java                 (CREATE)
│   └── ModerationAndExportIT.java                                    (CREATE)
└── discovery/
    └── ExploreRecipesIT.java                                         (MODIFY)
```

---

## 4. Detailed Specifications

### 4.1 Flyway Migration (`V3__phase5_moderation_and_blocks.sql`)

```sql
-- ============================================================================
-- V3: Phase 5 UGC Moderation (user_blocks, content_reports)
-- ============================================================================

CREATE TABLE user_blocks (
    blocker_user_id UUID        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    blocked_user_id UUID        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (blocker_user_id, blocked_user_id),
    CONSTRAINT chk_user_blocks_no_self_block CHECK (blocker_user_id <> blocked_user_id)
);

CREATE INDEX idx_user_blocks_blocked_user_id ON user_blocks (blocked_user_id);

CREATE TABLE content_reports (
    id                  UUID         PRIMARY KEY,
    reporter_user_id    UUID         REFERENCES users(id) ON DELETE SET NULL,
    target_repo_id      UUID         REFERENCES repositories(id) ON DELETE CASCADE,
    target_owner_handle VARCHAR(30)  NOT NULL,
    target_recipe_slug  VARCHAR(100) NOT NULL,
    reason              VARCHAR(32)  NOT NULL,
    details             VARCHAR(500),
    status              VARCHAR(16)  NOT NULL DEFAULT 'OPEN',
    created_at          TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_content_reports_reason CHECK (reason IN ('SPAM', 'INAPPROPRIATE', 'COPYRIGHT', 'OTHER')),
    CONSTRAINT chk_content_reports_status CHECK (status IN ('OPEN', 'RESOLVED', 'DISMISSED'))
);

CREATE INDEX idx_content_reports_target_repo ON content_reports (target_repo_id, created_at DESC);
CREATE INDEX idx_content_reports_reporter    ON content_reports (reporter_user_id, created_at DESC);
```

---

### 4.2 OpenAPI 3.1 Additions (`api/openapi.yaml`)

Add the following paths and schemas:

1. **`GET /api/v1/meta/client-policy`** (tag: `Identity`, `operationId: getClientPolicy`, public):
   - Response `200 OK` → `ClientPolicyResponse`:
     - `apiVersion` (`string`, example `"1.0.0"`)
     - `minSupportedAppVersion` (`string`, example `"0.0.1"`)
     - `latestAppVersion` (`string`, example `"1.0.0"`)
2. **`POST /api/v1/reports`** (tag: `Identity`, `operationId: createContentReport`, authenticated):
   - Request `CreateContentReportRequest`:
     - `ownerHandle` (`string`, required, `minLength: 3`, `maxLength: 30`)
     - `recipeSlug` (`string`, required, `minLength: 1`, `maxLength: 100`)
     - `reason` (`ReportReason`: `SPAM | INAPPROPRIATE | COPYRIGHT | OTHER`, required)
     - `details` (`string`, optional/nullable, `maxLength: 500`)
   - Response `201 Created` → `ContentReportResponse` (`id`, `ownerHandle`, `recipeSlug`, `reason`, `details`, `status`, `createdAt`).
   - Error responses: `400` (`VALIDATION_ERROR`), `401` (`AUTHENTICATION_FAILED`), `404` (`RESOURCE_NOT_FOUND`).
3. **`GET /api/v1/users/me/blocks`** (tag: `Identity`, `operationId: listBlockedUsers`, authenticated):
   - Response `200 OK` → `array` of `PublicUserProfileResponse`.
4. **`PUT /api/v1/users/me/blocks/{handle}`** (tag: `Identity`, `operationId: blockUser`, authenticated):
   - Response `204 No Content`.
   - Error responses: `400` (`VALIDATION_ERROR` when attempting to block oneself), `401` (`AUTHENTICATION_FAILED`), `404` (`RESOURCE_NOT_FOUND` when target handle does not exist).
5. **`DELETE /api/v1/users/me/blocks/{handle}`** (tag: `Identity`, `operationId: unblockUser`, authenticated):
   - Response `204 No Content`.
6. **`GET /api/v1/users/me/export`** (tag: `Identity`, `operationId: exportMyData`, authenticated):
   - Response `200 OK` → `UserDataExportResponse`:
     - `exportedAt` (`date-time`, required)
     - `user` (`UserProfileResponse`, required)
     - `blockedHandles` (`array` of `string`, required)
     - `recipes` (`array` of `ExportedRecipe`, required; each item has `id`, `name`, `slug`, `description`, `visibility`, `createdAt`, `branches` [`array` of `{name, headCommitId, createdAt}`], and `commits` [`array` of `{id, commitHash, parentId, mergeParentId, message, snapshotJson, createdAt}`]).

---

### 4.3 Domain Models (`com.gastrogit.identity.domain.model`)

1. **`ReportReason` (enum):** `SPAM`, `INAPPROPRIATE`, `COPYRIGHT`, `OTHER`.
2. **`ReportStatus` (enum):** `OPEN`, `RESOLVED`, `DISMISSED`.
3. **`ContentReport` (`@Value @Builder(toBuilder = true)`):**
   - Fields: `UUID id`, `UUID reporterUserId`, `UUID targetRecipeId`, `String targetOwnerHandle`, `String targetRecipeSlug`, `ReportReason reason`, `String details`, `ReportStatus status`, `Instant createdAt`.
   - Invariants:
     - `id`, `reporterUserId`, `targetRecipeId`, `targetOwnerHandle`, `targetRecipeSlug`, `reason`, `status`, `createdAt` must be non-null; otherwise throw `InvalidUserException`.
     - `details`: trimmed if non-null; if blank, normalised to `null`. If `details != null && details.length() > 500`, throw `InvalidUserException("Report details must not exceed 500 characters")`.
     - If `reason == ReportReason.OTHER && details == null`, throw `InvalidUserException("Details are required when report reason is OTHER")`.
4. **`UserBlock` (`@Value @Builder(toBuilder = true)`):**
   - Fields: `UUID blockerUserId`, `UUID blockedUserId`, `Instant createdAt`.
   - Invariants: non-null fields; if `blockerUserId.equals(blockedUserId)`, throw `InvalidUserException("User cannot block themselves")`.
5. **`UserDataExport` (`@Value @Builder(toBuilder = true)`):**
   - Fields: `Instant exportedAt`, `User user`, `List<String> blockedHandles`, `List<ExportedRecipeData> recipes`.
   - Nested records/value objects:
     - `ExportedRecipeData(UUID id, String name, String slug, String description, String visibility, Instant createdAt, List<ExportedBranchData> branches, List<ExportedCommitData> commits)`
     - `ExportedBranchData(String name, UUID headCommitId, Instant createdAt)`
     - `ExportedCommitData(UUID id, String commitHash, UUID parentId, UUID mergeParentId, String message, String snapshotJson, Instant createdAt)`
6. **`ClientPolicy` (`@Value @Builder(toBuilder = true)`):**
   - Fields: `String apiVersion`, `String minSupportedAppVersion`, `String latestAppVersion`.
   - Validates semantic version format `^\d+\.\d+\.\d+$` on all three fields (`InvalidUserException` otherwise).

---

### 4.4 Application Ports, Services & Persistence Adapters

1. **`ManageUserBlockPort` & `ReportContentPort` (`ModerationApplicationService`):**
   - `blockUser(UUID blockerUserId, String targetHandle)`:
     - Resolves target `User` via `userRepository.findByHandle(UserHandle.of(targetHandle))` (throws `UserNotFoundException` if invalid or not found).
     - Creates `UserBlock(blockerUserId, target.getId(), Instant.now())` (throws `InvalidUserException` on self-block) and saves idempotently via `userBlockRepository.save(block)`.
   - `unblockUser(UUID blockerUserId, String targetHandle)`:
     - If target user exists, calls `userBlockRepository.delete(blockerUserId, target.getId())` idempotently.
   - `listBlockedUsers(UUID blockerUserId)`:
     - Returns `List<User>` ordered by block creation time descending.
   - `reportRecipe(ReportRecipeCommand command)`:
     - Resolves public recipe `(targetRecipeId, ownerId)` via `contentReportRepository.findPublicRecipeTarget(ownerHandle, recipeSlug)` (throws `UserNotFoundException` mapped to `404 RESOURCE_NOT_FOUND` if the recipe does not exist or is `PRIVATE`).
     - Rejects self-reporting (`reporterUserId.equals(ownerId)`) with `InvalidUserException("Cannot report your own recipe")`.
     - Persists and returns `ContentReport`.
2. **`ExploreRecipesPort` & `PostgresRecipeSearchRepository` (`discovery`):**
   - Add overloaded method `ExplorePage explore(String query, UUID requesterId, String cursor, int limit)` (keeping `explore(query, cursor, limit)` delegating with `requesterId = null` for backward compatibility).
   - In `PostgresRecipeSearchRepository.searchPublicRecipes(query, requesterId, cursorCreatedAt, cursorId, limit)`:
     - Append SQL predicate when `requesterId != null`:
       ```sql
       AND NOT EXISTS (
           SELECT 1 FROM user_blocks ub
           WHERE (ub.blocker_user_id = :requesterId AND ub.blocked_user_id = r.owner_id)
              OR (ub.blocker_user_id = r.owner_id AND ub.blocked_user_id = :requesterId)
       )
       ```
   - Update `ExploreController` to extract the optional `requesterId` from `SecurityContextHolder` (`JwtAuthenticationToken`, when present) and pass it to `exploreRecipesPort.explore(q, requesterId, cursor, limit)`.
3. **`SecurityConfig` (`identity.infrastructure.config`):**
   - Permit `GET /api/v1/meta/client-policy` (`permitAll()`).
   - Require authentication on `/api/v1/users/me/**` and `POST /api/v1/reports`.

---

## 5. Required Test Scenarios

### Unit Tests
1. **`ContentReportTest` & `UserBlockTest`:**
   - `ContentReport` requires non-blank `details` when `reason == OTHER`, trims `details`, rejects `details > 500` chars.
   - `UserBlock` rejects `blockerUserId.equals(blockedUserId)` with `InvalidUserException`.
2. **`ModerationApplicationServiceTest`:**
   - Blocking an existing user saves `UserBlock`; blocking oneself throws `InvalidUserException`; blocking unknown handle throws `UserNotFoundException`.
   - Reporting a public recipe saves `ContentReport` with `ReportStatus.OPEN`; reporting own recipe throws `InvalidUserException`.
3. **`UserDataExportApplicationServiceTest`:**
   - Assembles `UserDataExport` with profile, blocked handles, and owned recipes/branches/commits.

### Integration Tests (`ModerationAndExportIT` & `ExploreRecipesIT`)
1. **Client Policy (`GET /api/v1/meta/client-policy`):**
   - Anonymous call returns `200 OK` with `apiVersion = "1.0.0"`, `minSupportedAppVersion`, `latestAppVersion`.
2. **Report Recipe (`POST /api/v1/reports`):**
   - Chef `mario` reports `oscar/carbonara-clasica` with `reason = "INAPPROPRIATE"` → `201 Created`.
   - Reporting with `reason = "OTHER"` and blank `details` → `400 Bad Request` (`VALIDATION_ERROR`).
   - Reporting a private or non-existent recipe → `404 Not Found` (`RESOURCE_NOT_FOUND`).
3. **Block Chef & Explore Filtering (`PUT/GET/DELETE /api/v1/users/me/blocks` + `GET /api/v1/explore/recipes`):**
   - Chef `mario` blocks `oscar` (`PUT /api/v1/users/me/blocks/oscar` → `204`).
   - `GET /api/v1/users/me/blocks` for `mario` lists `oscar`.
   - `GET /api/v1/explore/recipes` authenticated as `mario` excludes all of `oscar`'s recipes, while anonymous `GET /api/v1/explore/recipes` still includes `oscar/carbonara-clasica`.
   - `DELETE /api/v1/users/me/blocks/oscar` → `204`, and `oscar`'s recipes reappear in `mario`'s explore feed.
4. **GDPR Export (`GET /api/v1/users/me/export`):**
   - Authenticated as `oscar`, returns `200 OK` containing `oscar`'s profile, owned recipes, branches, and commits.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] `V3__phase5_moderation_and_blocks.sql` applies cleanly on PostgreSQL 17.
- [ ] `ModerationAndExportIT`, `ExploreRecipesIT`, and `HexagonalArchitectureTest` pass (`modules_are_free_of_cycles` and `module_adapters_are_independent` verified).
- [ ] Zero Error Prone warnings and Spotless check is clean.
