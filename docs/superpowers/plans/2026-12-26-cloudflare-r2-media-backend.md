# Cloudflare R2 Media (Backend, OpenAPI & Infrastructure) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the complete backend, OpenAPI contract, PostgreSQL schema, S3/R2 storage adapter, cleanup scheduler, and local RustFS / Render infrastructure for commit-versioned recipe photos and chef avatars. *(Subsystem 1 of 2; Subsystem 2 is the Flutter app plan, which builds on the regenerated `gastrogit_api` client produced here.)*

**Architecture:** Adds a pure-Java `MediaRef` value object to `kitchen.domain` and a new `com.gastrogit.media` hexagonal bounded context with zero outgoing dependencies on other modules. `identity`, `versioning`, and `discovery` interact with `media` strictly through incoming ports (`ResolveMediaUrlPort`, `ManageMediaLifecyclePort`), while `S3CompatibleMediaStorageAdapter` (AWS SDK v2 + lightweight `url-connection-client`) issues direct SigV4 pre-signed PUTs and time-bucketed pre-signed GETs against Cloudflare R2 or local RustFS, backed by a transactional `media_deletion_outbox` and a safe `GASTROGIT_MEDIA_ENABLED=false` fallback (`NoOpMediaStorageAdapter`).

**Tech Stack:** Spring Boot 4.1.1 (Java 21), Flyway, PostgreSQL 17 (`JdbcClient` + JPA), AWS SDK for Java v2 (`2.61.7`, `s3` + `url-connection-client`), OpenAPI Generator (Spring + Dart), MapStruct, Lombok, JUnit 5 / AssertJ / Mockito, ArchUnit, Testcontainers (PostgreSQL + RustFS), Spotless (Palantir Java Format), Error Prone.

**Spec:** `docs/superpowers/specs/2026-12-22-cloudflare-r2-media-design.md`

## Global Constraints

- **No image bytes through Render & no blobs in PostgreSQL:** Spring Boot never receives `multipart/form-data` images and never proxies downloads; PostgreSQL stores only metadata, `commit_media_refs`, and `media_deletion_outbox`.
- **Zero custom domains / private R2 bucket:** All uploads use SigV4 pre-signed PUTs (5-min TTL, exact `Content-Type` and `Content-Length`); all reads use 1-hour time-bucketed SigV4 pre-signed GETs (2-hour expiration, `ResponseCacheControl`).
- **AWS SDK v2 R2 compatibility:** `S3Client` must set `RequestChecksumCalculation.WHEN_REQUIRED`, `ResponseChecksumValidation.WHEN_REQUIRED`, `pathStyleAccessEnabled`, and `chunkedEncodingEnabled(false)`; `S3Presigner` must set `pathStyleAccessEnabled`, `checksumValidationEnabled(false)`, and `chunkedEncodingEnabled(false)`.
- **Strict Hexagonal & ArchUnit compliance (`HexagonalArchitectureTest`):** `media` must have zero outgoing dependencies on `identity`, `versioning`, `discovery`, or `kitchen` (do not import `identity`'s `AuthenticationFailedException` inside `media`). Domain is pure Java + Lombok; application never imports JPA, Jackson, Spring Web, or AWS SDK; incoming ports end with `Port`; outgoing ports end with `Repository` or `Port`; adapters never depend on each other.
- **Backward-compatible `v1` commit hashing & API:** Snapshots without photos must produce the exact existing `v1` canonical string and SHA-256 hash; all OpenAPI additions are backward-compatible.
- **Safe rollout default:** `gastrogit.media.enabled` defaults to `false` (`GASTROGIT_MEDIA_ENABLED:false`), wiring `NoOpMediaStorageAdapter` (`503 MEDIA_UNAVAILABLE` on upload/confirm, empty URL maps on reads, `client-policy.mediaEnabled = false`).
- **Free-tier guardrails & allowlist:** Only `image/webp`, `image/jpeg`, `image/png` (SVG forbidden). Caps: `RECIPE_PHOTO` `<= 2_097_152` bytes & `<= 2048` px, `AVATAR` `<= 524_288` bytes & `<= 1024` px, global active quota `8_589_934_592` bytes (8 GB -> `507 MEDIA_STORAGE_QUOTA_EXCEEDED`), per-user active quota `52_428_800` bytes (50 MB -> `413 USER_MEDIA_QUOTA_EXCEEDED`), max `15` photos per snapshot.
- **CI gates:** `mvn -f backend/pom.xml verify` (Error Prone, unit + ArchUnit tests, `*IT` Testcontainers, `spotless:check`) and `app/packages/gastrogit_api` sync must stay green. Follow `Unit Testing Style Guide` (`should<Behaviour>[When<Condition>]`, hand-wired constructor SUT, AssertJ, Mockito `verify(..., never())` on failure paths).

## Review Focus

- **Forged content-type / polyglot upload:** Client requests `image/webp`, PUTs `<svg>` or text bytes of matching length to object storage, then calls `/confirm` -> backend must reject with `400 INVALID_MEDIA_CONTENT`, leave asset unconfirmed/deleted, and enqueue its `object_key` for deletion (pinned in Task 3 & Task 8).
- **Untrusted client metadata on recipe/commit write:** Client sends a valid `mediaId` with forged `sha256`, `width`, `height`, or `url` on `POST /api/v1/recipes` or `POST /api/v1/recipes/.../commits` -> backend ignores untrusted fields, hydrates authoritative metadata from `media_assets`, and computes `CommitHash` from authoritative values (pinned in Task 6).
- **Cross-user media theft vs. inherited parent-commit reuse:** User B attaching User A's `READY` `mediaId` to a new recipe must fail with `403 MEDIA_ACCESS_DENIED`; editing a recipe whose parent commit already references that `mediaId` must succeed without re-upload (pinned in Task 3 & Task 6).
- **Deleted-media resilience on surviving commits/recipes:** After an uploader deletes their account (or moderation takedown marks media `DELETED`), reading a surviving commit/recipe whose JSONB snapshot references that `mediaId` must return `200 OK` with `url: null` and `expiresAt: null` (pinned in Task 6 & Task 8).
- **Backward-compatible `v1` commit hashing & photo-only commits:** Snapshots without photos must match the exact existing `v1` hash; changing only `coverPhoto`, `step.photo`, or `altText` must change `CommitHash` and pass `Commit.createChild`'s no-op guard (pinned in Task 2 & Task 6).

---

### Task 1: OpenAPI Contract & Generated API Clients

**Files:**
- Modify: `api/openapi.yaml`
- Regenerate: `app/packages/gastrogit_api/**` (via `app/tool/openapi/generate_api.sh` or equivalent Windows commands)

**Interfaces:**
- Produces OpenAPI operations and `Web*` Spring / Dart models:
  - `MediaApi`: `POST /api/v1/media/uploads` (`requestMediaUpload`, returns `201` or `200` `MediaUploadGrantResponse`), `POST /api/v1/media/{mediaId}/confirm` (`confirmMediaUpload`, returns `200` `MediaAssetResponse`).
  - `IdentityApi` additions: `PUT /api/v1/users/me/avatar` (`updateCurrentUserAvatar`, body `UpdateAvatarRequest`, returns `200` `UserProfileResponse`), `DELETE /api/v1/users/me/avatar` (`deleteCurrentUserAvatar`, returns `204`).
  - New schemas: `MediaPurpose` (`AVATAR`, `RECIPE_PHOTO`), `MediaStatus` (`PENDING`, `READY`, `DELETED`), `MediaRef` (`mediaId` required; optional `sha256`, `width`, `height`, `altText`, `url`, `expiresAt`), `CreateMediaUploadRequest` (`purpose`, `contentType`, `sizeBytes`, `sha256` required; optional `width`, `height`), `MediaUploadGrantResponse` (`mediaId`, `status`, `alreadyExists` required; optional `uploadUrl`, `requiredHeaders`, `url`, `expiresAt`), `MediaAssetResponse` (`mediaId`, `purpose`, `status`, `contentType`, `sizeBytes`, `sha256` required; optional `width`, `height`, `url`, `expiresAt`), `UpdateAvatarRequest` (`mediaId` required), `ExportedMediaAsset` (`id`, `purpose`, `contentType`, `sizeBytes`, `sha256`, `createdAt` required; optional `downloadUrl`, `downloadUrlExpiresAt`), `ReportTargetType` (`RECIPE`, `USER_PROFILE`).
  - Additive fields on existing schemas: `RecipeSnapshot.coverPhoto: MediaRef`, `CookingStep.photo: MediaRef`, `RecipeSummaryResponse.coverPhoto: MediaRef` & `ownerAvatar: MediaRef`, `RecipeDetailResponse.coverPhoto: MediaRef` & `ownerAvatar: MediaRef`, `UserProfileResponse.avatar: MediaRef`, `PublicUserProfileResponse.avatar: MediaRef`, `ClientPolicyResponse.mediaEnabled: boolean` (optional, default `false`), `UserDataExportResponse.media: List<ExportedMediaAsset>`, `CreateContentReportRequest.targetType: ReportTargetType` (default `RECIPE`, `recipeSlug` removed from `required`), `ContentReportResponse.targetType: ReportTargetType` (`recipeSlug` removed from `required` and `nullable: true`).

- [ ] **Step 1: Update `api/openapi.yaml` with Media endpoints, Identity avatar endpoints, and additive schemas**

Edit `api/openapi.yaml`:
1. Add `Media` tag alongside existing tags.
2. Add `/api/v1/media/uploads` (`POST`, `requestMediaUpload`, responses `200`/`201` `MediaUploadGrantResponse`, `400`/`401`/`413`/`429`/`503`/`507` `ProblemDetails`) and `/api/v1/media/{mediaId}/confirm` (`POST`, `confirmMediaUpload`, responses `200` `MediaAssetResponse`, `400`/`401`/`403`/`404`/`503` `ProblemDetails`).
3. Add `/api/v1/users/me/avatar` (`PUT` `updateCurrentUserAvatar`, `DELETE` `deleteCurrentUserAvatar`).
4. Add the new schemas and additive properties listed in `Interfaces` above. Keep every new field on existing response/request schemas optional (not added to `required`) so existing Dart/Java callers stay 100% compatible.

- [ ] **Step 2: Generate Spring sources and verify backend compiles cleanly**

Run: `mvn -f backend/pom.xml test-compile`
Expected: BUILD SUCCESS; `backend/target/generated-sources/openapi/src/main/java/com/gastrogit/api/generated/MediaApi.java` and `WebMediaRef.java` exist.

- [ ] **Step 3: Regenerate `app/packages/gastrogit_api` and verify Flutter compiles**

Run in `app/tool/openapi`:
`npx --yes @openapitools/openapi-generator-cli generate -c config.yaml`
Then in `app/packages/gastrogit_api`:
`dart pub get; dart run build_runner build --delete-conflicting-outputs; dart fix --apply; dart format .`
Then in `app`:
`flutter analyze`
Expected: 0 analyzer errors.

- [ ] **Step 4: Commit**

```bash
git add api/openapi.yaml app/packages/gastrogit_api
git commit -m "feat(api): add Cloudflare R2 media, avatar, and profile report OpenAPI contract"
```

---

### Task 2: Kitchen Domain — `MediaRef`, `CookingStep.photo` & `RecipeSnapshot.coverPhoto`

**Files:**
- Create: `backend/src/main/java/com/gastrogit/kitchen/domain/exception/InvalidMediaRefException.java`
- Create: `backend/src/main/java/com/gastrogit/kitchen/domain/model/MediaRef.java`
- Modify: `backend/src/main/java/com/gastrogit/kitchen/domain/model/CookingStep.java`
- Modify: `backend/src/main/java/com/gastrogit/kitchen/domain/model/RecipeSnapshot.java`
- Create: `backend/src/test/java/com/gastrogit/kitchen/domain/model/MediaRefTest.java`
- Modify: `backend/src/test/java/com/gastrogit/kitchen/domain/model/CookingStepTest.java`
- Modify: `backend/src/test/java/com/gastrogit/kitchen/domain/model/RecipeSnapshotTest.java`

**Interfaces:**
- Produces:
  - `InvalidMediaRefException extends RuntimeException`
  - `MediaRef` (`@Value @Builder(toBuilder = true)`): `UUID mediaId`, `String sha256` (nullable on unhydrated write input; when non-null must match `^[0-9a-f]{64}$`), `Integer width` (nullable, `1..4096`), `Integer height` (nullable, `1..4096`), `String altText` (nullable, trimmed + collapsed whitespace, `<= 200` chars, no `|`, blank -> `null`).
  - `MediaRef.forReference(UUID mediaId, String altText)` -> unhydrated `MediaRef` (`sha256 = null`).
  - `MediaRef.withAuthoritativeMetadata(String sha256, Integer width, Integer height)` -> hydrated copy preserving `mediaId` & `altText`.
  - `MediaRef.toCanonicalString()` -> throws `InvalidMediaRefException` if `sha256 == null`; otherwise returns `<mediaId>|<sha256>|<altText-or-empty>`.
  - `CookingStep`: adds nullable `MediaRef photo` (keep 5-arg constructor delegating to 6-arg constructor with `photo = null` so existing call sites/tests compile unchanged!). `toCanonicalString()` unchanged when `photo == null`, else appends `"|PHOTO:" + photo.toCanonicalString()`.
  - `RecipeSnapshot`: adds nullable `MediaRef coverPhoto` (keep 3-arg constructor delegating to 4-arg constructor with `coverPhoto = null`!). Constant `MAX_PHOTOS_PER_SNAPSHOT = 15`. Helper `Set<UUID> referencedMediaIds()`. `toCanonicalString()` unchanged when `coverPhoto == null` and no step has a photo; appends `"\nCOVER|" + coverPhoto.toCanonicalString()` after `STEP|` lines when `coverPhoto != null`.

- [ ] **Step 1: Write failing unit tests in `MediaRefTest.java`, `CookingStepTest.java`, and `RecipeSnapshotTest.java`**

1. In `MediaRefTest.java`:
   - `shouldCreateValidHydratedMediaRefAndNormalizeAltText` (collapses whitespace, produces `<id>|<sha256>|<altText>`, excludes `width`/`height` from canonical string).
   - `shouldCreateUnhydratedReferenceAndRejectCanonicalStringUntilHydrated` (`MediaRef.forReference(id, "Crust")` succeeds, `toCanonicalString()` throws `InvalidMediaRefException`, `withAuthoritativeMetadata(...)` succeeds and produces canonical string).
   - `shouldRejectNullMediaId`, `shouldRejectInvalidSha256`, `shouldRejectOutOfRangeDimensions` (`0` and `4097`), `shouldRejectAltTextContainingPipe`, `shouldRejectAltTextOver200Chars`.
2. In `CookingStepTest.java`:
   - `shouldProduceIdenticalV1CanonicalStringWhenPhotoIsNull`.
   - `shouldAppendPhotoToCanonicalStringWhenPhotoIsPresent`.
3. In `RecipeSnapshotTest.java`:
   - `shouldProduceIdenticalV1HashWhenNoPhotosAttached` (compare 3-arg snapshot hash against 4-arg with `coverPhoto = null` and `step.photo = null`, and assert exact `v1\nMETA|...` string has no `COVER|` or `|PHOTO:`).
   - `shouldChangeCommitHashWhenOnlyCoverPhotoOrAltTextChanges` (Review Focus #5).
   - `shouldRejectSnapshotWithMoreThan15Photos` (1 cover + 15 step photos = 16 -> throws `InvalidRecipeSnapshotException` containing `"15"`).
   - `shouldReturnDistinctReferencedMediaIds` (same `mediaId` used on cover and step returns set of size 1).

- [ ] **Step 2: Run tests to verify they fail**

Run: `mvn -f backend/pom.xml -Dtest=MediaRefTest,CookingStepTest,RecipeSnapshotTest test`
Expected: FAIL (compilation failure: `MediaRef` not found).

- [ ] **Step 3: Implement `InvalidMediaRefException`, `MediaRef`, `CookingStep`, and `RecipeSnapshot`**

Implement in pure Java + Lombok (`@Value @Builder(toBuilder = true)`), keeping backward-compatible constructors on `CookingStep` and `RecipeSnapshot`, and enforcing `MAX_PHOTOS_PER_SNAPSHOT = 15` (`(coverPhoto != null ? 1 : 0) + stepsWithPhotoCount <= 15`).

- [ ] **Step 4: Run tests and ArchUnit to verify they pass**

Run: `mvn -f backend/pom.xml -Dtest=MediaRefTest,CookingStepTest,RecipeSnapshotTest,HexagonalArchitectureTest test`
Expected: PASS.

- [ ] **Step 5: Format check and commit**

Run: `mvn -f backend/pom.xml spotless:apply spotless:check`
```bash
git add backend/src/main/java/com/gastrogit/kitchen backend/src/test/java/com/gastrogit/kitchen
git commit -m "feat(kitchen): add MediaRef value object and backward-compatible snapshot photo hashing"
```

---

### Task 3: Flyway `V4` Migration & `media` Module Domain + Application Core

**Files:**
- Create: `backend/src/main/resources/db/migration/V4__media_assets_and_avatars.sql`
- Create: `backend/src/main/java/com/gastrogit/media/domain/package-info.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/model/MediaPurpose.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/model/MediaStatus.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/model/CacheVisibility.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/model/MediaAsset.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/model/UploadGrant.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/model/SignedMediaUrl.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/model/MediaDeletionOutboxEntry.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/model/ExportedMediaAsset.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/model/ValidatedMediaMetadata.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/model/ImageMagicBytesValidator.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/exception/InvalidMediaException.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/exception/MediaNotFoundException.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/exception/MediaAccessDeniedException.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/exception/MediaQuotaExceededException.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/exception/MediaUnavailableException.java`
- Create: `backend/src/main/java/com/gastrogit/media/domain/exception/MediaAuthenticationException.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/package-info.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/port/in/RequestMediaUploadPort.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/port/in/ConfirmMediaUploadPort.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/port/in/ResolveMediaUrlPort.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/port/in/ManageMediaLifecyclePort.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/port/out/MediaAssetRepository.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/port/out/CommitMediaRefRepository.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/port/out/MediaDeletionOutboxRepository.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/port/out/MediaStoragePort.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/port/out/MediaOutboxTriggerPort.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/service/MediaUploadApplicationService.java`
- Create: `backend/src/main/java/com/gastrogit/media/application/service/MediaLifecycleApplicationService.java`
- Create: `backend/src/test/java/com/gastrogit/media/domain/model/MediaAssetTest.java`
- Create: `backend/src/test/java/com/gastrogit/media/domain/model/ImageMagicBytesValidatorTest.java`
- Create: `backend/src/test/java/com/gastrogit/media/application/service/MediaUploadApplicationServiceTest.java`
- Create: `backend/src/test/java/com/gastrogit/media/application/service/MediaLifecycleApplicationServiceTest.java`

**Interfaces:**
- Produces incoming ports (consumed by `identity`, `versioning`, `discovery`, and `media.infrastructure`):
  - `RequestMediaUploadPort`: `UploadGrant requestUpload(RequestUploadCommand command)` where `RequestUploadCommand(UUID ownerUserId, MediaPurpose purpose, String contentType, long sizeBytes, String sha256, Integer width, Integer height)`.
  - `ConfirmMediaUploadPort`: `ConfirmedMedia confirmUpload(UUID ownerUserId, UUID mediaId)` where `ConfirmedMedia(MediaAsset asset, SignedMediaUrl signedUrl)`.
  - `ResolveMediaUrlPort`: `Map<UUID, SignedMediaUrl> resolveReadableUrls(Set<UUID> mediaIds, CacheVisibility visibility)`.
  - `ManageMediaLifecyclePort`:
    - `Map<UUID, ValidatedMediaMetadata> validateRecipeMediaRefs(UUID committingUserId, Set<UUID> requestedMediaIds, Set<UUID> inheritedParentMediaIds)`
    - `void attachCommitMediaRefs(UUID commitId, Set<UUID> mediaIds)`
    - `MediaAsset validateOwnedReadyAvatar(UUID ownerUserId, UUID mediaId)`
    - `void markDeletedAndEnqueue(UUID mediaId, String reason)`
    - `void enqueueAllUserMediaForDeletion(UUID ownerUserId)`
    - `List<ExportedMediaAsset> exportUserMedia(UUID ownerUserId)`
    - `void takedownMedia(UUID mediaId, String reason)`
    - `int sweepExpiredPendingUploads(Instant cutoff)`
    - `int sweepUnreferencedRecipePhotos(Instant confirmedBefore)`
    - `int drainDeletionOutbox(int batchSize)`
- Produces outgoing ports (implemented in Task 4):
  - `MediaStoragePort`: `boolean isEnabled()`, `PresignedPut presignPut(String objectKey, String contentType, long sizeBytes, Duration ttl)`, `SignedMediaUrl presignGet(String objectKey, CacheVisibility visibility)`, `Optional<StoredObjectHead> headObject(String objectKey)`, `Optional<byte[]> readHeaderBytes(String objectKey, int maxBytes)`, `void deleteObject(String objectKey)`.
  - `MediaAssetRepository`: `save`, `findById`, `findAllByIds`, `findReadyByOwnerPurposeAndSha256`, `findAllActiveByOwnerUserId`, `sumActiveBytesTotal`, `sumActiveBytesByOwnerUserId`, `updateStatusToReady`, `updateStatusToDeleted`, `findExpiredPending`, `deleteById`, `findUnreferencedReadyRecipePhotos`.
  - `CommitMediaRefRepository`: `attachAll(UUID commitId, Set<UUID> mediaIds)`, `deleteAllByOwnerMedia(UUID ownerUserId)`.
  - `MediaDeletionOutboxRepository`: `enqueue(MediaDeletionOutboxEntry entry)`, `enqueueAll(List<MediaDeletionOutboxEntry> entries)`, `findDue(Instant now, int limit)`, `deleteById(UUID id)`, `recordFailure(UUID id, int attempts, Instant nextAttemptAt, String lastError)`.
  - `MediaOutboxTriggerPort`: `void triggerDrainAfterCommit()` (non-blocking post-commit drain trigger for Render Free idle spin-down resilience).

- [ ] **Step 1: Write `V4__media_assets_and_avatars.sql`**

Create `backend/src/main/resources/db/migration/V4__media_assets_and_avatars.sql` with the exact DDL from Spec §6 (`media_assets`, `commit_media_refs`, `media_deletion_outbox`, `users.avatar_media_id`, and `content_reports.target_type` + nullable `target_recipe_slug` + check constraints).

- [ ] **Step 2: Write failing unit tests for domain models, magic-byte validation, upload service, and lifecycle service**

1. `ImageMagicBytesValidatorTest`:
   - `shouldAcceptValidWebpHeader` (`RIFF....WEBP` 12 bytes)
   - `shouldAcceptValidJpegHeader` (`FF D8 FF`)
   - `shouldAcceptValidPngHeader` (`89 50 4E 47 0D 0A 1A 0A`)
   - `shouldRejectSvgDisguisedAsWebp` (`"<svg xmlns=...>"` with `image/webp` -> `false`, Review Focus #1)
   - `shouldRejectMismatchedHeader` (PNG bytes declared as `image/jpeg` -> `false`, truncated bytes -> `false`).
2. `MediaAssetTest`:
   - `shouldBuildImmutableObjectKeyFromValidatedMimeType` (`avatars/{owner}/{id}.webp`, `recipes/{owner}/{id}.jpg`, `recipes/{owner}/{id}.png`)
   - `shouldRejectSvgAndUnknownMimeTypes`
   - `shouldRejectOversizedRecipePhotoAndAvatar` (`2_097_153` for `RECIPE_PHOTO`, `524_289` for `AVATAR`)
   - `shouldRejectOversizedDimensions` (`2049` for `RECIPE_PHOTO`, `1025` for `AVATAR`).
3. `MediaUploadApplicationServiceTest`:
   - `shouldReturnExistingReadyAssetWithoutCreatingUploadWhenSha256Matches` (`alreadyExists == true`, `verify(mediaAssetRepository, never()).save(any())`)
   - `shouldCreatePendingAssetAndReturnPresignedPutWhenNew`
   - `shouldThrowMediaUnavailableWhenStorageDisabled` (`MediaUnavailableException`, `never().save`)
   - `shouldThrowGlobalQuotaExceededWhenTotalActiveBytesExceedsCap` (`MediaQuotaExceededException.Scope.GLOBAL`, `never().save`)
   - `shouldThrowUserQuotaExceededWhenUserActiveBytesExceedsCap` (`MediaQuotaExceededException.Scope.USER`, `never().save`)
   - `shouldConfirmValidPendingUploadAndReturnSignedUrl` (verifies `HEAD` exact `sizeBytes`, magic bytes, status transition to `READY`)
   - `shouldBeIdempotentWhenConfirmingAlreadyReadyAsset`
   - `shouldRejectConfirmWhenCallerIsNotOwner` (`MediaAccessDeniedException`)
   - `shouldRejectForgedContentTypeOnConfirmAndEnqueueObjectForDeletion` (Review Focus #1: `HEAD` size matches, `readHeaderBytes` returns `<svg`, throws `InvalidMediaException`, marks deleted, enqueues `object_key` in `mediaDeletionOutboxRepository`, never transitions to `READY`)
   - `shouldRejectConfirmWhenStoredObjectSizeDiffersFromDeclaredSize`.
4. `MediaLifecycleApplicationServiceTest`:
   - `shouldValidateOwnedRecipePhotosAndReturnAuthoritativeMetadata`
   - `shouldAllowInheritedParentCommitMediaOwnedByAnotherUser` (Review Focus #3)
   - `shouldRejectUnownedMediaNotInParentCommit` (`MediaAccessDeniedException`, Review Focus #3)
   - `shouldRejectAvatarPurposeUsedAsRecipePhoto` (`InvalidMediaException`)
   - `shouldOmitDeletedAndMissingMediaFromResolvedUrls` (Review Focus #4)
   - `shouldEnqueueAllUserActiveMediaKeysForDeletion`
   - `shouldSweepExpiredPendingUploadsAndEnqueueObjectKeys`
   - `shouldSweepUnreferencedRecipePhotosOlderThanGraceWindow`
   - `shouldDrainDeletionOutboxAndRecordBackoffOnTransientStorageError` (verifies `deleteById` on success, `recordFailure` with exponential backoff `1m, 5m, 15m, 1h, 6h` on failure).

- [ ] **Step 3: Run tests to verify they fail**

Run: `mvn -f backend/pom.xml -Dtest=MediaAssetTest,ImageMagicBytesValidatorTest,MediaUploadApplicationServiceTest,MediaLifecycleApplicationServiceTest test`
Expected: FAIL (classes not found).

- [ ] **Step 4: Implement `media.domain` and `media.application` classes**

Key rules:
- `MediaQuotaExceededException` carries `enum Scope { GLOBAL, USER }` and `errorCode()` (`MEDIA_STORAGE_QUOTA_EXCEEDED` vs `USER_MEDIA_QUOTA_EXCEEDED`).
- `MediaUploadApplicationService` accepts quota limits (`long maxTotalBytes`, `long maxUserBytes`) via constructor parameters (wired in Task 4 config or `@Value` with defaults `8589934592` / `52428800`) and a `Clock` (default `Clock.systemUTC()`).
- `MediaUploadApplicationService.confirmUpload`: when `HEAD` finds missing object -> throw `InvalidMediaException("Uploaded object not found in storage")`; when `HEAD` size != declared `sizeBytes` OR `ImageMagicBytesValidator.matches(...)` is `false` -> mark asset `DELETED`, enqueue `objectKey` in `mediaDeletionOutboxRepository` with reason `"INVALID_CONTENT"`, and throw `InvalidMediaException`.
- `MediaLifecycleApplicationService.resolveReadableUrls`: when `!mediaStoragePort.isEnabled()` or `mediaIds` empty -> return `Map.of()`. Otherwise batch-fetch `mediaAssetRepository.findAllByIds(mediaIds)`, filter `status == READY`, and sign each via `mediaStoragePort.presignGet(asset.getObjectKey(), visibility)`.
- `MediaLifecycleApplicationService.drainDeletionOutbox`: when `!mediaStoragePort.isEnabled()` -> return `0`. Otherwise process due entries; on `deleteObject` success -> `deleteById`; on exception -> increment `attempts`, compute exponential backoff (`min(6h, 60s * 2^(attempts-1))`), call `recordFailure`, and log warning once `attempts >= 10`.
- Call `mediaOutboxTriggerPort.triggerDrainAfterCommit()` at the end of `markDeletedAndEnqueue`, `enqueueAllUserMediaForDeletion`, `takedownMedia`, and invalid-content confirmation deletion so deleted R2 objects are purged promptly even on Render Free.
- Remember: ZERO imports from `com.gastrogit.identity`, `versioning`, `discovery`, or `kitchen` anywhere in `com.gastrogit.media`!

- [ ] **Step 5: Run tests + ArchUnit to verify they pass**

Run: `mvn -f backend/pom.xml -Dtest=MediaAssetTest,ImageMagicBytesValidatorTest,MediaUploadApplicationServiceTest,MediaLifecycleApplicationServiceTest,HexagonalArchitectureTest test`
Expected: PASS.

- [ ] **Step 6: Format check and commit**

Run: `mvn -f backend/pom.xml spotless:apply spotless:check`
```bash
git add backend/src/main/resources/db/migration/V4__media_assets_and_avatars.sql backend/src/main/java/com/gastrogit/media backend/src/test/java/com/gastrogit/media
git commit -m "feat(media): add V4 schema, media domain, ports, and upload/lifecycle services"
```

---

### Task 4: Media Infrastructure — AWS SDK v2 R2/S3 Adapter, Persistence, Scheduler & REST Controller

**Files:**
- Modify: `backend/pom.xml`
- Modify: `backend/src/main/resources/application.yml`
- Modify: `backend/src/main/resources/application-prod.yml`
- Modify: `backend/src/main/java/com/gastrogit/identity/infrastructure/config/SecurityConfig.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/package-info.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/config/MediaProperties.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/config/MediaConfig.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/out/storage/S3CompatibleMediaStorageAdapter.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/out/storage/NoOpMediaStorageAdapter.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/out/persistence/PostgresMediaAssetRepository.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/out/persistence/PostgresCommitMediaRefRepository.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/out/persistence/PostgresMediaDeletionOutboxRepository.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/out/scheduler/MediaCleanupScheduler.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/in/web/MediaWebMapper.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/in/web/MediaController.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/in/error/MediaExceptionHandler.java`
- Create: `backend/src/main/java/com/gastrogit/media/infrastructure/in/error/MediaValidationExceptionHandler.java`
- Create: `backend/src/test/java/com/gastrogit/media/infrastructure/out/storage/S3CompatibleMediaStorageAdapterTest.java`
- Create: `backend/src/test/java/com/gastrogit/media/infrastructure/in/web/MediaControllerTest.java`
- Create: `backend/src/test/java/com/gastrogit/media/infrastructure/in/error/MediaExceptionHandlerTest.java`
- Create: `backend/src/test/java/com/gastrogit/media/infrastructure/out/scheduler/MediaCleanupSchedulerTest.java`

**Interfaces:**
- Consumes: `RequestMediaUploadPort`, `ConfirmMediaUploadPort`, `ManageMediaLifecyclePort`, `MediaStoragePort`, `MediaAssetRepository`, `CommitMediaRefRepository`, `MediaDeletionOutboxRepository`.
- Produces:
  - Spring beans implementing all 4 `media.application.port.out.*` interfaces.
  - `MediaController implements MediaApi` serving `POST /api/v1/media/uploads` (`201` when `!alreadyExists`, `200` when `alreadyExists`) and `POST /api/v1/media/{mediaId}/confirm` (`200`).
  - Global `@RestControllerAdvice` (`@Order(Ordered.HIGHEST_PRECEDENCE)`) `MediaExceptionHandler` translating `Media*Exception` across ALL controllers (so `IdentityController` and `RecipeController`/`CommitController` get exact RFC 9457 status codes + `errorCode`s without duplicating handlers!):
    - `InvalidMediaException` -> `400 INVALID_MEDIA_CONTENT`
    - `MediaAuthenticationException` -> `401 AUTHENTICATION_FAILED`
    - `MediaAccessDeniedException` -> `403 MEDIA_ACCESS_DENIED`
    - `MediaNotFoundException` -> `404 MEDIA_NOT_FOUND`
    - `MediaQuotaExceededException` (`USER`) -> `413 USER_MEDIA_QUOTA_EXCEEDED`
    - `MediaQuotaExceededException` (`GLOBAL`) -> `507 MEDIA_STORAGE_QUOTA_EXCEEDED`
    - `MediaUnavailableException` -> `503 MEDIA_UNAVAILABLE`
  - `MediaValidationExceptionHandler` (`@RestControllerAdvice(basePackages = "com.gastrogit.media")`) handling `MethodArgumentNotValidException` -> `400 VALIDATION_ERROR`.

- [ ] **Step 1: Add AWS SDK v2 BOM + `s3` + `url-connection-client` to `backend/pom.xml` and config properties to `application.yml` / `application-prod.yml`**

1. In `backend/pom.xml`: add `<aws.sdk.version>2.61.7</aws.sdk.version>`, import `software.amazon.awssdk:bom` in `<dependencyManagement>`, add `software.amazon.awssdk:s3` (excluding `apache-client` and `netty-nio-client`) and `software.amazon.awssdk:url-connection-client`.
2. In `backend/src/main/resources/application.yml` under `gastrogit:`:
   ```yaml
   media:
     enabled: ${GASTROGIT_MEDIA_ENABLED:false}
     max-total-bytes: ${GASTROGIT_MEDIA_MAX_TOTAL_BYTES:8589934592}
     max-user-bytes: ${GASTROGIT_MEDIA_MAX_USER_BYTES:52428800}
     s3:
       endpoint: ${GASTROGIT_MEDIA_S3_ENDPOINT:http://localhost:9000}
       region: ${GASTROGIT_MEDIA_S3_REGION:us-east-1}
       bucket: ${GASTROGIT_MEDIA_S3_BUCKET:gastrogit-media-local}
       access-key: ${GASTROGIT_MEDIA_S3_ACCESS_KEY:rustfsadmin}
       secret-key: ${GASTROGIT_MEDIA_S3_SECRET_KEY:rustfsadmin}
       path-style: ${GASTROGIT_MEDIA_S3_PATH_STYLE:true}
       auto-create-bucket: ${GASTROGIT_MEDIA_S3_AUTO_CREATE_BUCKET:false}
     cleanup:
       enabled: ${GASTROGIT_MEDIA_CLEANUP_ENABLED:true}
   ```
3. In `backend/src/main/resources/application-prod.yml`: set `gastrogit.media.s3.region: ${GASTROGIT_MEDIA_S3_REGION:auto}` and `gastrogit.media.s3.auto-create-bucket: false`.
4. In `SecurityConfig.java`: add `.requestMatchers("/api/v1/media/**").authenticated()` explicitly before `.anyRequest().authenticated()`.

- [ ] **Step 2: Write failing unit tests for `S3CompatibleMediaStorageAdapter`, `MediaController`, `MediaExceptionHandler`, and `MediaCleanupScheduler`**

1. `S3CompatibleMediaStorageAdapterTest`:
   - `shouldReturnIdenticalCachedSignedGetUrlWithinSameUtcHourWindow` (use fixed/mutable `Clock` at `14:05Z` and `14:55Z` -> `S3Presigner.presignGetObject` invoked ONCE, `expiresAt == 16:00Z`, `responseCacheControl == "public, max-age=3600"` for `PUBLIC` and `"private, max-age=3600"` for `PRIVATE`)
   - `shouldRotateSignedGetUrlAtNextUtcHourBoundary` (advance clock to `15:01Z` -> presigner invoked second time, `expiresAt == 17:00Z`)
   - `shouldPresignPutWithExactContentTypeAndContentLength`
   - `shouldTreatMissingObjectOnDeleteAsIdempotentSuccess` (`NoSuchKeyException` swallowed cleanly)
   - `shouldReturnEmptyOptionalWhenHeadObjectThrowsNoSuchKey`.
2. `MediaControllerTest` (plain unit test + MockMvc or hand-wired controller test matching `RecipeControllerTest` style):
   - `shouldReturn201CreatedWhenNewUploadGrantIssued`
   - `shouldReturn200OkWhenDeduplicatedReadyAssetReturned`
   - `shouldReturn200OkOnConfirmMediaUpload`
   - `shouldThrowMediaAuthenticationExceptionWhenUnauthenticated`.
3. `MediaExceptionHandlerTest`:
   - Assert exact HTTP status, `application/problem+json` content type, and `errorCode` for all 7 exception mappings (`400`, `401`, `403`, `404`, `413`, `503`, `507`).
4. `MediaCleanupSchedulerTest`:
   - `shouldDelegateOutboxDrainAndPendingAndUnreferencedSweepsToLifecyclePort`.

- [ ] **Step 3: Run tests to verify they fail**

Run: `mvn -f backend/pom.xml -Dtest=S3CompatibleMediaStorageAdapterTest,MediaControllerTest,MediaExceptionHandlerTest,MediaCleanupSchedulerTest test`
Expected: FAIL (classes not found).

- [ ] **Step 4: Implement `MediaConfig`, storage adapters, JDBC repositories, scheduler, controller, mapper, and exception handlers**

Key details:
- `MediaConfig`: `@Configuration`, `@EnableScheduling` (or separate conditional config when `gastrogit.media.cleanup.enabled=true`), `@EnableConfigurationProperties(MediaProperties.class)`. Wires `S3Client` (`UrlConnectionHttpClient.create()`, `RequestChecksumCalculation.WHEN_REQUIRED`, `ResponseChecksumValidation.WHEN_REQUIRED`, `pathStyleAccessEnabled`, `chunkedEncodingEnabled(false)`) and `S3Presigner` (`pathStyleAccessEnabled`, `checksumValidationEnabled(false)`, `chunkedEncodingEnabled(false)`) ONLY when `gastrogit.media.enabled=true` (`@ConditionalOnProperty(name = "gastrogit.media.enabled", havingValue = "true")`), plus `NoOpMediaStorageAdapter` when `matchIfMissing = true` / `havingValue = "false"`. If `autoCreateBucket` is `true`, ensure bucket exists on startup.
- `S3CompatibleMediaStorageAdapter`: bounded LRU/synchronized cache (`maxEntries = 1000`) keyed by `(objectKey, bucketHourEpochSecond, cacheVisibility)` for `presignGet`. `readHeaderBytes(objectKey, maxBytes)` issues `GetObjectRequest` with `.range("bytes=0-" + (maxBytes - 1))`.
- `PostgresMediaAssetRepository`, `PostgresCommitMediaRefRepository`, `PostgresMediaDeletionOutboxRepository`: implemented with `JdbcClient` using parameterized SQL matching `V4__media_assets_and_avatars.sql`. `attachAll` uses `INSERT INTO commit_media_refs (commit_id, media_id) VALUES (:commitId, :mediaId) ON CONFLICT DO NOTHING`.
- `MediaCleanupScheduler` (implements `MediaOutboxTriggerPort`):
  - `triggerDrainAfterCommit()`: if `TransactionSynchronizationManager.isSynchronizationActive()`, registers a `TransactionSynchronization.afterCommit()` callback that schedules async `drainDeletionOutbox(50)` on a virtual thread; otherwise dispatches async immediately (always catching & logging exceptions).
  - `@EventListener(ApplicationReadyEvent.class)` -> triggers non-blocking initial `drainDeletionOutbox(50)` via virtual thread / `CompletableFuture.runAsync` (catches & logs any error so boot never fails).
  - `@Scheduled(fixedDelayString = "${gastrogit.media.cleanup.outbox-delay-ms:30000}")` -> `drainDeletionOutbox(50)`.
  - `@Scheduled(fixedDelayString = "${gastrogit.media.cleanup.pending-delay-ms:3600000}")` -> `sweepExpiredPendingUploads(now - 1h)`.
  - `@Scheduled(fixedDelayString = "${gastrogit.media.cleanup.gc-delay-ms:21600000}")` -> `sweepUnreferencedRecipePhotos(now - 24h)`.

- [ ] **Step 5: Run tests + ArchUnit to verify they pass**

Run: `mvn -f backend/pom.xml -Dtest=S3CompatibleMediaStorageAdapterTest,MediaControllerTest,MediaExceptionHandlerTest,MediaCleanupSchedulerTest,HexagonalArchitectureTest test`
Expected: PASS.

- [ ] **Step 6: Format check and commit**

Run: `mvn -f backend/pom.xml spotless:apply spotless:check`
```bash
git add backend/pom.xml backend/src/main/resources/application.yml backend/src/main/resources/application-prod.yml backend/src/main/java/com/gastrogit/identity/infrastructure/config/SecurityConfig.java backend/src/main/java/com/gastrogit/media backend/src/test/java/com/gastrogit/media
git commit -m "feat(media): add R2/S3 storage adapter, JDBC persistence, cleanup scheduler, and REST API"
```

---

### Task 5: Identity Integration — Avatars, GDPR Media Export/Erasure, Profile Reporting & `mediaEnabled` Policy

**Files:**
- Modify: `backend/src/main/java/com/gastrogit/identity/domain/model/User.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/domain/model/ClientPolicy.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/domain/model/UserDataExport.java`
- Create: `backend/src/main/java/com/gastrogit/identity/domain/model/ReportTargetType.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/domain/model/ContentReport.java`
- Create: `backend/src/main/java/com/gastrogit/identity/application/port/in/UpdateAvatarPort.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/application/port/in/ReportContentPort.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/application/service/UserAccountApplicationService.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/application/service/UserDataExportApplicationService.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/application/service/ClientPolicyApplicationService.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/application/service/ModerationApplicationService.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/infrastructure/out/persistence/UserJpaEntity.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/infrastructure/out/persistence/UserPersistenceMapper.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/infrastructure/out/persistence/PostgresContentReportRepository.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/infrastructure/in/web/IdentityWebMapper.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/infrastructure/in/web/IdentityController.java`
- Modify: `backend/src/test/java/com/gastrogit/identity/application/service/UserAccountApplicationServiceTest.java`
- Modify: `backend/src/test/java/com/gastrogit/identity/application/service/UserDataExportApplicationServiceTest.java`
- Modify: `backend/src/test/java/com/gastrogit/identity/application/service/ClientPolicyApplicationServiceTest.java`
- Modify: `backend/src/test/java/com/gastrogit/identity/application/service/ModerationApplicationServiceTest.java`
- Modify: `backend/src/test/java/com/gastrogit/identity/infrastructure/in/web/IdentityControllerTest.java`

**Interfaces:**
- Consumes: `ManageMediaLifecyclePort`, `ResolveMediaUrlPort` (from `com.gastrogit.media.application.port.in`).
- Produces:
  - `User.getAvatarMediaId()` (nullable `UUID`; keep backward-compatible 6-arg constructor delegating to 7-arg constructor with `avatarMediaId = null`).
  - `UpdateAvatarPort`: `User updateAvatar(UUID userId, UUID mediaId)`, `void removeAvatar(UUID userId)`.
  - `ClientPolicy.isMediaEnabled()` (keep 3-arg constructor delegating with `mediaEnabled = false`).
  - `ReportContentPort.ReportContentCommand` (or extended `ReportRecipeCommand` with `ReportTargetType targetType`, defaulting to `RECIPE` when `null`, allowing `recipeSlug == null` when `targetType == USER_PROFILE`).
  - `IdentityController`: implements `updateCurrentUserAvatar`, `deleteCurrentUserAvatar`, resolves `avatar` `WebMediaRef` on `getCurrentUser`, `getUserByHandle`, `listBlockedUsers`, `register`/`login`/`refresh`, and `exportMyData`.

- [ ] **Step 1: Write failing unit tests across `identity` service & controller test classes**

1. `UserAccountApplicationServiceTest`:
   - `shouldUpdateAvatarAndEnqueueOldAvatarForDeletion` (validates new `AVATAR` via `ManageMediaLifecyclePort.validateOwnedReadyAvatar`, saves `user.toBuilder().avatarMediaId(newId).build()`, calls `markDeletedAndEnqueue(oldId, "AVATAR_REPLACED")` when `oldId != null && !oldId.equals(newId)`).
   - `shouldNotEnqueueDeletionWhenUpdatingToSameAvatarId` (idempotent).
   - `shouldRemoveAvatarAndEnqueueOldAvatarForDeletion`.
   - `shouldEnqueueAllUserMediaBeforeDeletingUserAccount` (verifies `InOrder`: `enqueueAllUserMediaForDeletion(userId)` -> `refreshTokenRepository.deleteAllByUserId(userId)` -> `userRepository.deleteById(userId)`).
2. `UserDataExportApplicationServiceTest`:
   - `shouldIncludeExportedMediaAssetsInUserDataExport`.
3. `ClientPolicyApplicationServiceTest`:
   - `shouldExposeMediaEnabledFlagFromConfiguration`.
4. `ModerationApplicationServiceTest`:
   - `shouldCreateUserProfileReportWithoutRecipeSlug` (`targetType == USER_PROFILE`, `recipeSlug == null`, `targetRecipeId == null`, rejects self-reporting).
   - `shouldDefaultNullTargetTypeToRecipeAndRequireRecipeSlug`.
5. `IdentityControllerTest`:
   - `shouldUpdateAndDeleteCurrentUserAvatar` (`200` with signed `avatar` URL, `204` on delete).
   - `shouldAttachSignedAvatarToPublicAndPrivateProfiles`.

- [ ] **Step 2: Run tests to verify they fail**

Run: `mvn -f backend/pom.xml -Dtest=UserAccountApplicationServiceTest,UserDataExportApplicationServiceTest,ClientPolicyApplicationServiceTest,ModerationApplicationServiceTest,IdentityControllerTest test`
Expected: FAIL (missing methods/types).

- [ ] **Step 3: Implement `identity` domain, service, persistence, and web updates**

Key details:
- Annotate `UserAccountApplicationService.deleteAccount`, `updateAvatar`, and `removeAvatar` with `@Transactional`.
- In `UserDataExport`: add `List<ExportedMediaData> media` (or reuse `com.gastrogit.media.domain.model.ExportedMediaAsset` — allowed since `identity.domain` may depend on `media.domain`, or mirror as a pure record in `UserDataExport` to keep `identity.domain` 100% standalone; prefer a standalone `ExportedMediaData` record in `UserDataExport` mapped in `UserDataExportApplicationService`!).
- In `ClientPolicyApplicationService`: inject `@Value("${gastrogit.media.enabled:false}") boolean mediaEnabled`.
- In `ContentReport`: add `ReportTargetType targetType` (default `RECIPE`); require `targetRecipeId` & `targetRecipeSlug` ONLY when `targetType == RECIPE`. Update `PostgresContentReportRepository.save` to persist `target_type`.
- In `IdentityController`: resolve `avatarMediaId`s in batch via `ResolveMediaUrlPort` (`CacheVisibility.PUBLIC` for profiles/blocks, `CacheVisibility.PRIVATE` for `getCurrentUser`/`updateCurrentUserAvatar`) and map `WebMediaRef` in `IdentityWebMapper` (annotate `@Mapping(target = "avatar", ignore = true)` on the existing 1-arg MapStruct methods to avoid unmapped-property warnings under `-Xlint:all`, and provide a `default WebMediaRef toAvatarMediaRef(UUID avatarMediaId, SignedMediaUrl signedUrl)` helper).

- [ ] **Step 4: Run all `identity` unit tests + ArchUnit**

Run: `mvn -f backend/pom.xml -Dtest="com.gastrogit.identity.**.*Test,HexagonalArchitectureTest" test`
Expected: PASS.

- [ ] **Step 5: Format check and commit**

Run: `mvn -f backend/pom.xml spotless:apply spotless:check`
```bash
git add backend/src/main/java/com/gastrogit/identity backend/src/test/java/com/gastrogit/identity
git commit -m "feat(identity): add chef avatars, GDPR media export/erasure, profile reports, and mediaEnabled policy"
```

---

### Task 6: Versioning Integration — Commit Media Persistence, Authorization & Signed URL Resolution

**Files:**
- Modify: `backend/src/main/java/com/gastrogit/versioning/infrastructure/out/persistence/json/RecipeSnapshotJsonCodec.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/application/port/out/CommitRepository.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/infrastructure/out/persistence/CommitPersistenceAdapter.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/application/port/in/CreateRecipePort.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/application/port/in/ListRecipesPort.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/application/port/in/GetCommitPort.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/application/port/in/CreateCommitPort.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/application/service/RecipeApplicationService.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/application/service/CommitApplicationService.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/RecipeWebMapper.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/RecipeController.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/CommitController.java`
- Modify: `backend/src/test/java/com/gastrogit/versioning/infrastructure/out/persistence/RecipeSnapshotJsonCodecTest.java`
- Modify: `backend/src/test/java/com/gastrogit/versioning/application/service/RecipeApplicationServiceTest.java`
- Modify: `backend/src/test/java/com/gastrogit/versioning/application/service/CommitApplicationServiceTest.java`
- Modify: `backend/src/test/java/com/gastrogit/versioning/infrastructure/in/web/RecipeWebMapperTest.java`
- Modify: `backend/src/test/java/com/gastrogit/versioning/infrastructure/in/web/RecipeControllerTest.java`
- Modify: `backend/src/test/java/com/gastrogit/versioning/infrastructure/in/web/CommitControllerTest.java`

**Interfaces:**
- Consumes: `ManageMediaLifecyclePort`, `ResolveMediaUrlPort`, `MediaRef`, `User.getAvatarMediaId()`.
- Produces:
  - `CommitRepository.findDefaultBranchHeadCoverPhotos(Collection<UUID> recipeIds)` -> `Map<UUID, MediaRef>` (single batch SQL query joining `repositories -> branches -> commits`).
  - `RecipeDetailView` carries `MediaRef coverPhoto`, `UUID ownerAvatarMediaId`, `Map<UUID, SignedMediaUrl> signedMediaUrls` (keep backward-compatible 4-arg constructor delegating to full constructor!).
  - `RecipeSummaryView` carries `MediaRef coverPhoto`, `UUID ownerAvatarMediaId`, `Map<UUID, SignedMediaUrl> signedMediaUrls` (keep 2-arg constructor!).
  - `CommitView` and `CommitResult` carry `Map<UUID, SignedMediaUrl> signedMediaUrls` (keep backward-compatible constructors!).

- [ ] **Step 1: Write failing unit tests for JSON codec, recipe/commit media validation & resolution, and web mapping**

1. `RecipeSnapshotJsonCodecTest`:
   - `shouldRoundTripSnapshotWithCoverPhotoAndStepPhoto`
   - `shouldDeserializeLegacyJsonWithoutCoverPhotoOrStepPhotoAsNull` (Review Focus #5).
2. `RecipeApplicationServiceTest`:
   - `shouldHydrateAuthoritativeMediaMetadataAndAttachCommitMediaRefsOnCreateRecipe` (Review Focus #2: input `MediaRef` has forged `sha256` & `width`; saved root commit snapshot has authoritative `sha256`/`width`/`height` from `ManageMediaLifecyclePort`, and `attachCommitMediaRefs(rootCommitId, mediaIds)` is called)
   - `shouldRejectCreateRecipeWhenMediaAccessDenied` (verifies `never().save` on recipe/commit, Review Focus #3)
   - `shouldBatchResolveCoverPhotosAndOwnerAvatarOnListRecipes` (single `resolveReadableUrls` call per page).
3. `CommitApplicationServiceTest`:
   - `shouldPassParentCommitMediaIdsAsInheritedWhenValidatingChildCommit` (Review Focus #3: inherited photo kept in child commit succeeds)
   - `shouldAllowPhotoOnlyChangeAsValidNewCommit` (Review Focus #5: identical text/ingredients/steps with new `coverPhoto` produces distinct `CommitHash` and saves child commit)
   - `shouldAttachCommitMediaRefsOnNewChildCommit`
   - `shouldReturnCommitWithNullUrlWhenMediaAssetWasDeleted` (Review Focus #4: `resolveReadableUrls` omits deleted `mediaId`, `CommitView` succeeds cleanly).
4. `RecipeWebMapperTest`:
   - `shouldIgnoreUntrustedSha256WidthHeightUrlOnInputMediaRef` (Review Focus #2: `toDomain(WebRecipeSnapshot)` calls `MediaRef.forReference(mediaId, altText)` only)
   - `shouldPopulateSignedUrlAndExpiresAtWhenPresentAndNullWhenMissing` (Review Focus #4).

- [ ] **Step 2: Run tests to verify they fail**

Run: `mvn -f backend/pom.xml -Dtest=RecipeSnapshotJsonCodecTest,RecipeApplicationServiceTest,CommitApplicationServiceTest,RecipeWebMapperTest test`
Expected: FAIL.

- [ ] **Step 3: Implement codec, repository batch query, service hydration/attachment/resolution, and mapper updates**

Key details:
- In `RecipeSnapshotJsonCodec`: add optional `MediaRefDocument coverPhoto` to `SnapshotDocument` and `MediaRefDocument photo` to `StepDocument` (`record MediaRefDocument(String mediaId, String sha256, Integer width, Integer height, String altText)`). Keep `@JsonInclude(Include.NON_NULL)` or accept missing fields on deserialize (Jackson ignores missing fields -> `null`).
- In `CommitPersistenceAdapter.findDefaultBranchHeadCoverPhotos(Collection<UUID> recipeIds)`: if `recipeIds == null || recipeIds.isEmpty()` return `Map.of()`; otherwise execute single SQL query:
  `SELECT r.id AS recipe_id, c.snapshot -> 'coverPhoto' AS cover_photo_json FROM repositories r JOIN branches b ON b.id = r.default_branch_id JOIN commits c ON c.id = b.head_commit_id WHERE r.id IN (:recipeIds) AND c.snapshot ? 'coverPhoto' AND c.snapshot -> 'coverPhoto' IS NOT NULL AND jsonb_typeof(c.snapshot -> 'coverPhoto') = 'object'`
  and parse `MediaRefDocument` -> `MediaRef`.
- In `RecipeApplicationService` & `CommitApplicationService`: write a small package-private helper `hydrateSnapshot(RecipeSnapshot snapshot, Map<UUID, ValidatedMediaMetadata> metadata)` that rebuilds `coverPhoto` and each step's `photo` using `ref.withAuthoritativeMetadata(...)` BEFORE `Commit.createRoot` / `Commit.createChild` computes the commit hash!
- In `RecipeWebMapper`: map `WebMediaRef` on input strictly via `MediaRef.forReference(web.getMediaId(), web.getAltText())`, and on output populate `mediaId`, `sha256`, `width`, `height`, `altText`, plus `url` and `expiresAt` from `signedMediaUrls.get(mediaId)` (leaving `url = null, expiresAt = null` if absent). For `ownerAvatar`, build `WebMediaRef` from `ownerAvatarMediaId` + `signedMediaUrls.get(ownerAvatarMediaId)` (only when `ownerAvatarMediaId != null` and signed URL is present, or with `mediaId` + `url: null` — prefer emitting `ownerAvatar: null` if `ownerAvatarMediaId == null` or signed URL missing so Flutter falls back cleanly to initials!).

- [ ] **Step 4: Run all `versioning` unit tests + ArchUnit**

Run: `mvn -f backend/pom.xml -Dtest="com.gastrogit.versioning.**.*Test,HexagonalArchitectureTest" test`
Expected: PASS.

- [ ] **Step 5: Format check and commit**

Run: `mvn -f backend/pom.xml spotless:apply spotless:check`
```bash
git add backend/src/main/java/com/gastrogit/versioning backend/src/test/java/com/gastrogit/versioning
git commit -m "feat(versioning): hydrate, authorize, reference-count, and sign commit/recipe media"
```

---

### Task 7: Discovery Integration — Batch `coverPhoto` & `ownerAvatar` on Explore

**Files:**
- Modify: `backend/src/main/java/com/gastrogit/discovery/domain/model/DiscoveredRecipe.java`
- Modify: `backend/src/main/java/com/gastrogit/discovery/application/port/in/ExploreRecipesPort.java`
- Modify: `backend/src/main/java/com/gastrogit/discovery/application/service/ExploreRecipesApplicationService.java`
- Modify: `backend/src/main/java/com/gastrogit/discovery/infrastructure/out/persistence/PostgresRecipeSearchRepository.java`
- Modify: `backend/src/main/java/com/gastrogit/discovery/infrastructure/in/web/ExploreWebMapper.java`
- Modify: `backend/src/test/java/com/gastrogit/discovery/application/service/ExploreRecipesApplicationServiceTest.java`
- Modify: `backend/src/test/java/com/gastrogit/discovery/infrastructure/in/web/ExploreWebMapperTest.java`

**Interfaces:**
- Consumes: `ResolveMediaUrlPort` (`CacheVisibility.PUBLIC`), `MediaRef`.
- Produces:
  - `DiscoveredRecipe` gains nullable `MediaRef coverPhoto` and nullable `UUID ownerAvatarMediaId`.
  - `ExplorePage` gains `Map<UUID, SignedMediaUrl> signedMediaUrls` (keep 3-arg constructor delegating with `Map.of()`!).
  - `WebRecipeSummaryResponse` on `GET /api/v1/explore/recipes` includes signed `coverPhoto` and `ownerAvatar` with zero N+1 SQL or S3 queries.

- [ ] **Step 1: Write failing unit tests in `ExploreRecipesApplicationServiceTest.java` and `ExploreWebMapperTest.java`**

1. `ExploreRecipesApplicationServiceTest`:
   - `shouldBatchResolveCoverPhotosAndOwnerAvatarsInSingleCall` (2 recipes with cover photos & avatars -> `resolveMediaUrlPort.resolveReadableUrls(expectedSet, CacheVisibility.PUBLIC)` called exactly once).
   - `shouldSkipMediaResolutionWhenNoRecipesHavePhotosOrAvatars` (or returns empty map).
2. `ExploreWebMapperTest`:
   - `shouldMapCoverPhotoAndOwnerAvatarWithSignedUrls`
   - `shouldOmitSignedUrlGracefullyWhenMediaDeleted`.

- [ ] **Step 2: Run tests to verify they fail**

Run: `mvn -f backend/pom.xml -Dtest=ExploreRecipesApplicationServiceTest,ExploreWebMapperTest test`
Expected: FAIL.

- [ ] **Step 3: Implement SQL projection, batch signing, and web mapping**

In `PostgresRecipeSearchRepository.searchPublicRecipes`:
Add `LEFT JOIN branches b ON b.id = r.default_branch_id LEFT JOIN commits c ON c.id = b.head_commit_id` and project:
- `u.avatar_media_id AS owner_avatar_media_id`
- `(c.snapshot -> 'coverPhoto' ->> 'mediaId')::uuid AS cover_photo_media_id`
- `c.snapshot -> 'coverPhoto' ->> 'sha256' AS cover_photo_sha256`
- `(c.snapshot -> 'coverPhoto' ->> 'width')::integer AS cover_photo_width`
- `(c.snapshot -> 'coverPhoto' ->> 'height')::integer AS cover_photo_height`
- `c.snapshot -> 'coverPhoto' ->> 'altText' AS cover_photo_alt_text`
Map into `DiscoveredRecipe.coverPhoto` (when `cover_photo_media_id != null`) and `DiscoveredRecipe.ownerAvatarMediaId`.

- [ ] **Step 4: Run all `discovery` unit tests + ArchUnit**

Run: `mvn -f backend/pom.xml -Dtest="com.gastrogit.discovery.**.*Test,HexagonalArchitectureTest" test`
Expected: PASS.

- [ ] **Step 5: Format check and commit**

Run: `mvn -f backend/pom.xml spotless:apply spotless:check`
```bash
git add backend/src/main/java/com/gastrogit/discovery backend/src/test/java/com/gastrogit/discovery
git commit -m "feat(discovery): batch-resolve cover photos and chef avatars on Explore"
```

---

### Task 8: Local RustFS Compose, Render Blueprint, End-to-End Integration Tests (`*IT`) & Hands-On Cloudflare R2 Guide

**Files:**
- Modify: `infra/docker-compose.yml`
- Modify: `render.yaml`
- Create: `backend/src/test/java/com/gastrogit/media/MediaApiIT.java`
- Create: `backend/src/test/java/com/gastrogit/media/MediaDisabledIT.java`
- Create: `docs/release/cloudflare-r2-setup.md`
- Modify: `docs/release/store-compliance-and-privacy.md`

**Interfaces:**
- Produces:
  - Local RustFS S3 server on `localhost:9000` (API) & `localhost:9001` (console) in `infra/docker-compose.yml`.
  - Render Blueprint env var wiring in `render.yaml` (`GASTROGIT_MEDIA_ENABLED: "false"` safe default + `sync: false` secrets for R2).
  - Real PostgreSQL + RustFS end-to-end `*IT` test proving the full upload -> PUT -> confirm -> recipe/commit -> explore -> avatar swap -> account deletion -> outbox R2 purge lifecycle.
  - Hands-on step-by-step Cloudflare R2 setup guide + SQL moderation takedown runbook.

- [ ] **Step 1: Add `rustfs` service to `infra/docker-compose.yml` and `GASTROGIT_MEDIA_*` vars to `render.yaml`**

1. In `infra/docker-compose.yml`, add `rustfs` (`image: rustfs/rustfs:latest`, `container_name: gastrogit-rustfs`, ports `9000:9000` & `9001:9001`, env `RUSTFS_ACCESS_KEY=rustfsadmin`, `RUSTFS_SECRET_KEY=rustfsadmin`, `RUSTFS_ADDRESS=:9000`, `RUSTFS_CONSOLE_ADDRESS=:9001`, `RUSTFS_CONSOLE_ENABLE=true`, volume `rustfs-data:/data`) and declare `rustfs-data:` under `volumes:`.
2. In `render.yaml`, add:
   - `GASTROGIT_MEDIA_ENABLED: "false"` (safe until R2 secrets are configured, then flip to `"true"`)
   - `GASTROGIT_MEDIA_S3_REGION: auto`
   - `GASTROGIT_MEDIA_S3_PATH_STYLE: "true"`
   - `GASTROGIT_MEDIA_MAX_TOTAL_BYTES: "8589934592"`
   - `GASTROGIT_MEDIA_MAX_USER_BYTES: "52428800"`
   - `sync: false` entries: `GASTROGIT_MEDIA_S3_ENDPOINT`, `GASTROGIT_MEDIA_S3_BUCKET`, `GASTROGIT_MEDIA_S3_ACCESS_KEY`, `GASTROGIT_MEDIA_S3_SECRET_KEY`.

- [ ] **Step 2: Write end-to-end Testcontainers integration tests `MediaApiIT.java` and `MediaDisabledIT.java`**

1. `MediaApiIT.java`: use `@SpringBootTest(webEnvironment = RANDOM_PORT)` + `@Import(TestcontainersConfiguration.class)` + a static `GenericContainer("rustfs/rustfs:latest")` with `@DynamicPropertySource` enabling `gastrogit.media.enabled=true`, `gastrogit.media.s3.auto-create-bucket=true`, pointing at the RustFS container's mapped `9000` port.
2. `MediaDisabledIT.java`: use `@SpringBootTest(webEnvironment = RANDOM_PORT)` + `@Import(TestcontainersConfiguration.class)` with `gastrogit.media.enabled=false` (default) verifying `GET /api/v1/meta/client-policy` returns `mediaEnabled: false` and `POST /api/v1/media/uploads` returns `503` with `errorCode: MEDIA_UNAVAILABLE`.
Test scenarios (all using real HTTP PUT/GET against RustFS via `java.net.http.HttpClient`):
1. `shouldUploadConfirmAttachToRecipeAndDownloadViaSignedUrls`: upload valid WebP bytes (`RIFF....WEBP`) -> PUT directly to `uploadUrl` -> confirm -> deduplicated second upload request returns `200` with `alreadyExists: true` -> create recipe with cover + step photo -> GET recipe & GET explore return signed `url`s -> HTTP GET to signed URL returns exact uploaded bytes -> photo-only commit succeeds with new hash.
2. `shouldRejectForgedSvgUploadOnConfirmAndPurgeFromRustFs` (Review Focus #1): request `image/webp`, PUT `<svg/>` bytes, call `/confirm` -> `400 INVALID_MEDIA_CONTENT`; trigger outbox drain -> verify object deleted from RustFS.
3. `shouldSwapAndDeleteAvatarAndPurgeOldObjectFromRustFs`: upload 2 avatars -> `PUT /api/v1/users/me/avatar` twice -> verify `GET /api/v1/users/{handle}` returns second avatar -> drain outbox -> verify first avatar object is gone from RustFS -> `DELETE /api/v1/users/me/avatar` -> verify `avatar == null`.
4. `shouldPurgeAllUserObjectsOnAccountDeletionAndServeNullUrlOnSurvivingReferences` (Review Focus #4): upload recipe photo, inspect GDPR export `media` list, delete account (`DELETE /api/v1/users/me`), drain outbox -> verify R2 object is deleted and `media_assets` rows are gone.
5. `shouldReportChefProfileWithoutRecipeSlug`: `POST /api/v1/reports` with `targetType: USER_PROFILE` and no `recipeSlug` -> `201 Created`.

- [ ] **Step 3: Write `docs/release/cloudflare-r2-setup.md` and update `docs/release/store-compliance-and-privacy.md`**

1. `docs/release/cloudflare-r2-setup.md`: step-by-step hands-on guide covering:
   - Creating the private `gastrogit-media-prod` bucket (Standard storage class, never Infrequent Access).
   - Creating an Object Read & Write API token scoped to `gastrogit-media-prod`.
   - Applying the exact CORS JSON policy from Spec §7.2.
   - Setting Cloudflare Budget Alerts ($1 / $5).
   - Setting `GASTROGIT_MEDIA_*` env vars in Render and flipping `GASTROGIT_MEDIA_ENABLED=true`.
   - Smoke-testing locally with `docker compose -f infra/docker-compose.yml up -d rustfs`.
2. `docs/release/store-compliance-and-privacy.md`:
   - Add optional user-uploaded photos (recipe photos & avatars, EXIF-stripped on client, encrypted in transit, deleted on account deletion) to Apple Privacy & Google Play Data Safety sections.
   - Document `USER_PROFILE` reporting for Apple 1.2 avatars.
   - Add the **SQL Moderation Takedown Runbook** (exact SQL transaction setting `media_assets.status = 'DELETED'`, clearing `users.avatar_media_id`, and inserting into `media_deletion_outbox`).

- [ ] **Step 4: Run full backend verification suite (`mvn verify`)**

Run: `mvn -f backend/pom.xml -B -ntp verify`
Expected: BUILD SUCCESS — Error Prone, all unit tests, `HexagonalArchitectureTest`, all `*IT` tests (including `MediaApiIT` with real PostgreSQL + RustFS), `spotless:check`, and JaCoCo report all green!

- [ ] **Step 5: Commit**

```bash
git add infra/docker-compose.yml render.yaml backend/src/test/java/com/gastrogit/media/MediaApiIT.java backend/src/test/java/com/gastrogit/media/MediaDisabledIT.java docs/release/cloudflare-r2-setup.md docs/release/store-compliance-and-privacy.md
git commit -m "feat(media): add RustFS compose, Render config, MediaApiIT, and Cloudflare R2 setup guide"
```
