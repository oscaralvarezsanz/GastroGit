# Cloudflare R2 Media (Flutter App — Subsystem 2) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the Flutter client-side photo compression/EXIF-stripping pipeline, direct-to-R2 pre-signed PUT upload service, cached media design-system components, recipe/commit/editor/profile/moderation UI integrations, iOS/Android permissions, and EN/ES localization on top of Subsystem 1's regenerated `gastrogit_api`.

**Architecture:** `app/lib/core/media/` handles platform-specific compression (mobile `flutter_image_compress` with `keepExif: false` WebP/JPEG; Web `createImageBitmap` + `HTMLCanvasElement.toBlob`), SHA-256 hashing (`package:crypto`), and direct pre-signed PUT uploads using a bare `Dio` instance (no `Authorization` header) coordinated with `MediaApi`. `app/lib/design_system/` defines pure `MediaRefView`, `GastroNetworkImage` (`CachedNetworkImage` with `cacheKey: mediaId` on mobile, `Image.network` on Web), `PhotoLightbox`, `PhotoPickerTile`, and avatar updates while obeying `import_rules_test.dart`. Feature layers wire `coverPhoto`, `step.photo`, `ownerAvatar`, `USER_PROFILE` reporting, and `mediaEnabled` gating.

**Tech Stack:** Flutter 3.x (Dart >=3.9.0), Riverpod (`riverpod_annotation`), Freezed, Dio, `gastrogit_api`, `image_picker`, `flutter_image_compress`, `cached_network_image`, `crypto`, `package:web` (`dart:js_interop`), `flutter_test`, `mocktail`, `alchemist` (goldens).

**Spec:** `docs/superpowers/specs/2026-12-22-cloudflare-r2-media-design.md` (§8–§9)

## Global Constraints

- **Architecture import rules (`app/test/architecture/import_rules_test.dart`):**
  - `lib/design_system` must NEVER import `core/network/`, `core/routing/`, `features/`, or `package:gastrogit_api`.
  - `features/<a>` must NEVER import `features/<b>/data`.
  - `package:gastrogit_api` may ONLY be imported in `lib/core/network/` and `lib/features/*/data/`.
- **Client-side compression & EXIF stripping:**
  - Recipe photos: longest edge `<= 1600 px`, WebP quality `80` (JPEG fallback quality `82`), adaptive re-encode at quality `65` if `> 2_097_152` bytes (2 MB), `keepExif: false` (all EXIF/GPS stripped).
  - Avatars: center-cropped `512x512 px`, WebP quality `80` (JPEG fallback), adaptive re-encode at quality `65` if `> 524_288` bytes (512 KB), `keepExif: false`.
  - If still over size cap after quality `65`, fail gracefully with a localized error (never attempt upload).
- **Direct R2 PUT rules:** Use a plain `Dio` instance **without** GastroGit's `AuthInterceptor` (`Authorization` header breaks SigV4). Send exact `Content-Type` from `requiredHeaders`, and on Web omit setting `Content-Length` manually (browsers forbid setting it; the browser sets it automatically from the `Uint8List` body).
- **Disk caching & deleted-media resilience:** `GastroNetworkImage` uses `cacheKey: mediaRef.mediaId` on mobile (`CachedNetworkImage`) and `Image.network` on Web. When `url == null` or load fails, render a clean placeholder (on recipe cards when `coverPhoto == null`, omit the thumbnail slot completely; on avatars, fall back to `GgAvatar` initials).
- **Safe rollout gating:** When `ClientPolicyModel.mediaEnabled == false` (default when offline/unconfigured), hide photo upload/picker controls in the recipe editor and profile avatar sheet.
- **L10n & CI gates (`app/test/core/l10n/arb_parity_test.dart`):** Every new string must be added to both `app_en.arb` and `app_es.arb` with identical placeholders. `flutter gen-l10n`, `dart run build_runner build --delete-conflicting-outputs`, `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, `flutter test --exclude-tags golden`, `flutter test --tags golden`, and `flutter build web --release` must all pass.

## Review Focus

- **Browser `Content-Length` restriction on Web direct PUT:** Passing `requiredHeaders` verbatim to `Dio.put` on Flutter Web includes `Content-Length`, which browsers reject/warn on; `MediaUploadService` must filter out `content-length` (case-insensitive) from `headers` when `kIsWeb` is true.
- **Photo-only commit & caption-only edit detection:** Editing only `coverPhoto`, `step.photo`, or `altText` on an existing recipe must set `CulinarySnapshotComparator.compare(...).hasChanges == true` and enable `RecipeEditorState.canSubmit`.
- **In-flight upload guard & retry in editor:** Submitting a recipe/commit while a photo is still compressing/uploading must be blocked (`canSubmit == false`), and a failed upload must surface an inline retry action without losing the rest of the draft.
- **Unchanged inherited photo preservation:** Opening an existing recipe in the editor must preserve `coverPhoto` and `step.photo` `mediaId`s; committing without touching photos must send the existing `{mediaId, altText}` with zero re-uploads.
- **`altText` `|` & length validation:** Typing `|` or `> 200` chars in a photo caption must be caught by `RecipeEditorValidation` before hitting the backend.

---

### Task 1: Dependencies, iOS/Android Permissions, `AppFailure` Media Codes & `mediaEnabled` Policy

**Files:**
- Modify: `app/pubspec.yaml`
- Modify: `app/ios/Runner/Info.plist`
- Modify: `app/lib/core/errors/app_failure.dart`
- Modify: `app/lib/core/errors/app_failure_l10n.dart`
- Modify: `app/lib/features/moderation/domain/client_policy_model.dart`
- Modify: `app/lib/features/moderation/data/moderation_repository.dart`
- Modify: `app/lib/features/moderation/presentation/client_policy_controller.dart`
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`
- Modify: `app/test/core/errors/app_failure_test.dart`
- Modify: `app/test/features/moderation/data/moderation_repository_test.dart`
- Modify: `app/test/features/moderation/presentation/client_policy_controller_test.dart`

**Interfaces:**
- Produces:
  - `AppFailure` subclasses: `MediaQuotaExceededFailure` (`USER_MEDIA_QUOTA_EXCEEDED`, `MEDIA_STORAGE_QUOTA_EXCEEDED`), `InvalidMediaFailure` (`INVALID_MEDIA_CONTENT`), `MediaUnavailableFailure` (`MEDIA_UNAVAILABLE`), plus `MEDIA_ACCESS_DENIED` -> `ForbiddenFailure` and `MEDIA_NOT_FOUND` -> `NotFoundFailure`.
  - `ClientPolicyModel.mediaEnabled` (`@Default(false) bool mediaEnabled`).
  - `mediaEnabledProvider` (`bool`, derived from `clientPolicyControllerProvider` or a lightweight `FutureProvider` / state on `ClientPolicyController`, defaulting to `false` on loading/error).

- [ ] **Step 1: Add packages to `app/pubspec.yaml` and permissions to `app/ios/Runner/Info.plist`**

1. In `app/pubspec.yaml` under `dependencies:`: add `cached_network_image: ^3.4.1`, `crypto: ^3.0.6`, `flutter_image_compress: ^2.4.0`, `image_picker: ^1.1.2`, `web: ^1.1.0`. Run `flutter pub get` in `app/`.
2. In `app/ios/Runner/Info.plist`: add `NSPhotoLibraryUsageDescription` ("GastroGit uses your photo library so you can attach dish photos to your recipes and profile picture.") and `NSCameraUsageDescription` ("GastroGit uses your camera so you can take photos of your dishes and profile picture.").

- [ ] **Step 2: Write failing tests for `AppFailure` media codes and `ClientPolicyModel.mediaEnabled`**

In `app_failure_test.dart`: test `AppFailure.fromErrorCode` for `USER_MEDIA_QUOTA_EXCEEDED`, `MEDIA_STORAGE_QUOTA_EXCEEDED`, `INVALID_MEDIA_CONTENT`, `MEDIA_ACCESS_DENIED`, `MEDIA_NOT_FOUND`, `MEDIA_UNAVAILABLE`.
In `moderation_repository_test.dart` & `client_policy_controller_test.dart`: verify `getClientPolicy()` maps `mediaEnabled` (`true`/`false`/null->`false`) and `mediaEnabledProvider` exposes `true` when policy returns `mediaEnabled: true` and `false` on error.

- [ ] **Step 3: Run tests to verify they fail**

Run in `app/`: `flutter test test/core/errors/app_failure_test.dart test/features/moderation/`
Expected: FAIL.

- [ ] **Step 4: Implement `AppFailure`, `app_failure_l10n.dart`, ARB keys, `ClientPolicyModel`, `ModerationRepository`, and `ClientPolicyController`**

Add localized error messages to `app_en.arb` and `app_es.arb`, run `flutter gen-l10n` and `dart run build_runner build --delete-conflicting-outputs`, and wire `AppFailure` + `ClientPolicyController` (`mediaEnabledProvider`).

- [ ] **Step 5: Run tests + `arb_parity_test.dart` + `flutter analyze` and commit**

Run in `app/`: `flutter test test/core/errors/ test/core/l10n/arb_parity_test.dart test/features/moderation/ ; flutter analyze`
Expected: PASS, 0 issues.
```bash
git add app/pubspec.yaml app/pubspec.lock app/ios/Runner/Info.plist app/lib app/test
git commit -m "feat(app): add media dependencies, iOS permissions, failure codes, and mediaEnabled policy"
```

---

### Task 2: Client-Side Compression, EXIF Stripping, Hashing & Direct Upload Pipeline (`app/lib/core/media/`)

**Files:**
- Create: `app/lib/core/media/media_purpose_type.dart`
- Create: `app/lib/core/media/media_image_processor.dart`
- Create: `app/lib/core/media/media_image_processor_stub.dart`
- Create: `app/lib/core/media/media_image_processor_mobile.dart`
- Create: `app/lib/core/media/media_image_processor_web.dart`
- Create: `app/lib/core/media/media_upload_service.dart`
- Create: `app/test/core/media/media_image_processor_test.dart`
- Create: `app/test/core/media/media_upload_service_test.dart`

**Interfaces:**
- Produces:
  - `enum MediaPurposeType { avatar, recipePhoto }`
  - `ProcessedMediaImage(Uint8List bytes, String contentType, String sha256, int width, int height)`
  - `MediaUploadResult(String mediaId, String sha256, int? width, int? height, String? url, DateTime? expiresAt)`
  - `MediaUploadService.uploadBytes({required Uint8List sourceBytes, required MediaPurposeType purpose, void Function(double progress)? onProgress})` -> `Future<Result<MediaUploadResult, AppFailure>>`
  - `mediaUploadServiceProvider` (Riverpod).

- [ ] **Step 1: Write failing unit tests in `media_image_processor_test.dart` and `media_upload_service_test.dart`**

1. `media_image_processor_test.dart`:
   - Uses an injected compressor delegate in tests so adaptive quality fallback (`80 -> 65` when `bytes.length > maxBytes`) and size-cap rejection (`MediaCompressionException` when still over `2_097_152` / `524_288` after quality `65`) and deterministic SHA-256 hex calculation (`crypto.sha256`) are tested cleanly without native plugins.
2. `media_upload_service_test.dart`:
   - `shouldSkipPutUploadWhenRequestReturnsAlreadyExistsTrue` (verifies `MediaApi.requestMediaUpload` called, bare `Dio.put` NEVER called, `MediaApi.confirmMediaUpload` NEVER called, returns `MediaUploadResult` with signed `url`).
   - `shouldPutToPresignedUrlWithoutAuthHeaderAndConfirmWhenNewUpload` (verifies bare `Dio.put` called with `uploadUrl`, `Content-Type` header, progress callback `0.0..1.0`, NO `Authorization` header, and `Content-Length` omitted when `isWeb: true`, then `MediaApi.confirmMediaUpload` called).
   - `shouldMapQuotaExceededAndInvalidContentErrorsViaAppFailure`.

- [ ] **Step 2: Run tests to verify they fail**

Run in `app/`: `flutter test test/core/media/`
Expected: FAIL.

- [ ] **Step 3: Implement `MediaImageProcessor` (conditional mobile/web/stub) and `MediaUploadService`**

Key details:
- Mobile (`media_image_processor_mobile.dart`): uses `FlutterImageCompress.compressWithList` (`keepExif: false`, `autoCorrectionAngle: true`, `format: CompressFormat.webp` falling back to `CompressFormat.jpeg` on `CompressError`/empty output), `minWidth`/`minHeight` `1600` for `recipePhoto` and `512` for `avatar` (decode dimensions via `dart:ui.instantiateImageCodec` or `decodeImageFromList`).
- Web (`media_image_processor_web.dart`): uses `package:web` (`window.createImageBitmap`, `HTMLCanvasElement`, `toBlob` with `'image/webp'` and `'image/jpeg'` fallback if browser returns `'image/png'`).
- `MediaUploadService`: uses a dedicated bare `Dio()` (injected via constructor/provider for testability) with `kIsWeb` flag; strips `content-length` header key (case-insensitive) when `isWeb` is true.

- [ ] **Step 4: Run tests + `dart run build_runner build` + `flutter analyze` and commit**

Run in `app/`: `dart run build_runner build --delete-conflicting-outputs ; flutter test test/core/media/ test/architecture/import_rules_test.dart ; flutter analyze`
Expected: PASS, 0 issues.
```bash
git add app/lib/core/media app/test/core/media
git commit -m "feat(app): add client-side image compression, EXIF stripping, and direct R2 upload service"
```

---

### Task 3: Design System Media Components (`app/lib/design_system/`)

**Files:**
- Create: `app/lib/design_system/domain/models/media_ref_view.dart`
- Create: `app/lib/design_system/domain/gastro_network_image.dart`
- Create: `app/lib/design_system/domain/photo_lightbox.dart`
- Create: `app/lib/design_system/domain/photo_picker_tile.dart`
- Modify: `app/lib/design_system/components/containers/gg_avatar.dart`
- Modify: `app/lib/design_system/domain/chef_chip.dart`
- Modify: `app/lib/design_system/domain/models/step_view.dart`
- Modify: `app/lib/design_system/domain/step_card.dart`
- Modify: `app/lib/design_system/design_system.dart`
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`
- Create: `app/test/design_system/domain/gastro_network_image_test.dart`
- Create: `app/test/design_system/domain/photo_picker_tile_test.dart`
- Modify: `app/test/design_system/components/containers/gg_avatar_test.dart`

**Interfaces:**
- Produces (exported from `design_system.dart`):
  - `MediaRefView` (`@freezed`: `required String mediaId`, `String? sha256`, `int? width`, `int? height`, `String? altText`, `String? url`, `DateTime? expiresAt`).
  - `GastroNetworkImage({required MediaRefView media, double? width, double? height, BoxFit fit, BorderRadius? borderRadius, VoidCallback? onTap})`: uses `CachedNetworkImage(imageUrl: url, cacheKey: media.mediaId)` on mobile (`!kIsWeb`), `Image.network` on Web, `GgSkeleton` placeholder, broken/deleted placeholder when `url == null` or error, `Semantics(label: media.altText)`.
  - `PhotoLightbox.show(BuildContext context, {required MediaRefView media})`: full-screen `InteractiveViewer` + caption bar + close button.
  - `PhotoPickerTile({MediaRefView? media, bool isUploading, double? uploadProgress, String? errorMessage, bool showAltTextField = true, required VoidCallback onPickTap, VoidCallback? onRemoveTap, VoidCallback? onRetryTap, ValueChanged<String>? onAltTextChanged, String? emptyLabel})`.
  - `GgAvatar`: adds optional `String? cacheKey` (`CachedNetworkImage` on mobile when `cacheKey != null`, falling back to initials on error).
  - `ChefChip`: adds optional `MediaRefView? avatar`.
  - `StepView`: adds optional `MediaRefView? photo`.

- [ ] **Step 1: Add ARB strings (`app_en.arb`, `app_es.arb`) and create `MediaRefView` + `StepView.photo`**

Run `flutter gen-l10n ; dart run build_runner build --delete-conflicting-outputs` in `app/`.

- [ ] **Step 2: Write failing widget tests in `gastro_network_image_test.dart`, `photo_picker_tile_test.dart`, and `gg_avatar_test.dart`**

Test:
- `GastroNetworkImage` renders placeholder when `media.url == null` (deleted/unavailable photo) without throwing, and applies `Semantics` label from `altText`.
- `PhotoPickerTile` renders empty state -> upload progress bar -> preview + caption field (`maxLength: 200`, `|` validation feedback) -> error + retry button -> remove button; omits caption field when `showAltTextField == false`.
- `GgAvatar` renders initials when `imageUrl == null` and accepts `cacheKey`.

- [ ] **Step 3: Run tests to verify they fail**

Run in `app/`: `flutter test test/design_system/`
Expected: FAIL.

- [ ] **Step 4: Implement `GastroNetworkImage`, `PhotoLightbox`, `PhotoPickerTile`, `GgAvatar`, `ChefChip`, `StepCard`, and export in `design_system.dart`**

Ensure zero imports from `core/network/`, `core/routing/`, `features/`, or `gastrogit_api`.

- [ ] **Step 5: Run tests + `import_rules_test.dart` + `arb_parity_test.dart` + `flutter analyze` and commit**

Run in `app/`: `flutter test test/design_system/ test/architecture/import_rules_test.dart test/core/l10n/arb_parity_test.dart ; flutter analyze`
Expected: PASS, 0 issues.
```bash
git add app/lib/design_system app/lib/core/l10n app/test
git commit -m "feat(app): add GastroNetworkImage, PhotoLightbox, PhotoPickerTile, and avatar design system support"
```

---

### Task 4: Domain Models, DTO Mappers & Semantic Diff / Validation Updates

**Files:**
- Modify: `app/lib/features/recipes/domain/models/recipe_summary.dart`
- Modify: `app/lib/features/recipes/domain/models/recipe_snapshot_view.dart`
- Modify: `app/lib/features/recipes/data/mappers/recipe_dto_mapper.dart`
- Modify: `app/lib/features/recipes/domain/services/culinary_snapshot_comparator.dart`
- Modify: `app/lib/features/recipes/presentation/editor/models/recipe_editor_validation.dart`
- Modify: `app/lib/features/profile/domain/chef_profile.dart`
- Modify: `app/lib/features/profile/data/profile_repository.dart`
- Modify: `app/lib/features/auth/domain/authenticated_user.dart`
- Modify: `app/lib/features/auth/data/auth_repository.dart`
- Modify: `app/lib/features/moderation/data/moderation_repository.dart`
- Modify: `app/test/features/recipes/data/mappers/recipe_dto_mapper_test.dart`
- Modify: `app/test/features/recipes/domain/services/culinary_snapshot_comparator_test.dart`
- Modify: `app/test/features/recipes/presentation/editor/recipe_editor_validation_test.dart`

**Interfaces:**
- Produces:
  - `RecipeSummary.coverPhoto` (`MediaRefView?`) & `RecipeSummary.ownerAvatar` (`MediaRefView?`)
  - `RecipeSnapshotView.coverPhoto` (`MediaRefView?`)
  - `ChefProfile.avatar` (`MediaRefView?`), `AuthenticatedUser.avatar` (`MediaRefView?`)
  - `CulinaryVisualDiff.coverPhotoChanged` (`bool`) & `PhotoDelta` (`TechniqueBadge` when `baseStep.photo != step.photo`)
  - `RecipeEditorValidation`: enforces `<= 15` total photos (`coverPhoto` + `steps[*].photo`), `altText.length <= 200`, and `!altText.contains('|')`.

- [ ] **Step 1: Write failing unit tests for mapper round-trip, photo-only diff, and `15`-photo / `|` validation**

- [ ] **Step 2: Run tests to verify they fail**

Run in `app/`: `flutter test test/features/recipes/data/ test/features/recipes/domain/ test/features/recipes/presentation/editor/`
Expected: FAIL.

- [ ] **Step 3: Implement model fields, DTO mappers (`MediaRef <-> MediaRefView`), `CulinarySnapshotComparator`, and `RecipeEditorValidation`**

Note: In `profile_repository.dart`, reuse `recipe_dto_mapper.dart` (`toDomain()`) instead of duplicating `RecipeSummary` mapping, and map `avatar: data.avatar?.toDomain()` in `ProfileRepository`, `AuthRepository`, and `ModerationRepository.listBlockedUsers()`.

- [ ] **Step 4: Run `build_runner`, tests, `import_rules_test.dart`, `flutter analyze`, and commit**

Run in `app/`: `dart run build_runner build --delete-conflicting-outputs ; flutter test test/features/recipes/ test/features/profile/ test/features/auth/ test/features/moderation/ test/architecture/import_rules_test.dart ; flutter analyze`
Expected: PASS, 0 issues.
```bash
git add app/lib app/test
git commit -m "feat(app): map MediaRef across recipe/profile/auth models and support photo diffs/validation"
```

---

### Task 5: Recipe Cards, Detail Views & Commit Composer Photo Integration

**Files:**
- Modify: `app/lib/features/recipes/presentation/widgets/recipe_card.dart`
- Modify: `app/lib/features/recipes/presentation/widgets/connected_step_card.dart`
- Modify: `app/lib/features/recipes/presentation/recipe_detail_screen.dart`
- Modify: `app/lib/features/recipes/presentation/commit_detail_screen.dart`
- Modify: `app/lib/features/recipes/presentation/editor/models/recipe_editor_state.dart`
- Modify: `app/lib/features/recipes/presentation/editor/recipe_editor_controller.dart`
- Modify: `app/lib/features/recipes/presentation/editor/recipe_editor_screen.dart`
- Modify: `app/lib/features/recipes/presentation/editor/widgets/connected_step_editor_card.dart`
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`
- Modify: `app/test/features/recipes/presentation/widgets/recipe_card_test.dart`
- Modify: `app/test/features/recipes/presentation/recipe_detail_screen_test.dart`
- Modify: `app/test/features/recipes/presentation/editor/recipe_editor_controller_test.dart`
- Modify: `app/test/features/recipes/presentation/editor/recipe_editor_screen_test.dart`

**Interfaces:**
- Consumes: `MediaUploadService`, `mediaEnabledProvider`, `GastroNetworkImage`, `PhotoLightbox`, `PhotoPickerTile`.
- Produces:
  - `RecipeEditorState` tracks `coverUploadStatus` (`idle`/`uploading`/`error`, progress, errorMessage) & `Map<String, PhotoUploadSlotState> stepUploadStatuses` so `hasActiveUploads` blocks `canSubmit`.
  - `RecipeEditorController` methods: `attachCoverPhoto(Uint8List bytes)`, `retryCoverPhoto()`, `removeCoverPhoto()`, `updateCoverAltText(String)`, `attachStepPhoto(String stepId, Uint8List bytes)`, `retryStepPhoto(String stepId)`, `removeStepPhoto(String stepId)`, `updateStepAltText(String stepId, String)`.

- [ ] **Step 1: Add ARB strings (`app_en.arb`, `app_es.arb`) and write failing widget/controller tests**

Test:
- `RecipeCard` renders 16:9 `GastroNetworkImage` when `coverPhoto != null` and omits thumbnail when `coverPhoto == null`; passes `ownerAvatar` to `ChefChip`.
- `RecipeDetailScreen` & `ConnectedStepCard` render tappable hero/step photos when present.
- `RecipeEditorController` blocks `canSubmit` while upload is in-flight, preserves inherited `coverPhoto`/`step.photo` `mediaId` without re-uploading, allows photo-only/caption-only commits, and supports retry on failure.
- `RecipeEditorScreen` hides `PhotoPickerTile` controls when `mediaEnabledProvider` is `false`.

- [ ] **Step 2: Run tests to verify they fail**

Run in `app/`: `flutter test test/features/recipes/presentation/`
Expected: FAIL.

- [ ] **Step 3: Implement UI & controller updates across cards, detail screens, and editor**

Also create a clean shared source-picker bottom sheet helper (`showPhotoSourceSheet(BuildContext, {bool showRemove = false})` -> camera / gallery on mobile, direct file picker on Web, optional remove) so both the recipe editor and profile avatar flow reuse it with zero duplication!

- [ ] **Step 4: Run `gen-l10n`, `build_runner`, tests, `flutter analyze`, and commit**

Run in `app/`: `flutter gen-l10n ; dart run build_runner build --delete-conflicting-outputs ; flutter test test/features/recipes/ test/core/l10n/arb_parity_test.dart ; flutter analyze`
Expected: PASS, 0 issues.
```bash
git add app/lib app/test
git commit -m "feat(app): integrate recipe cover and step photos across cards, detail views, and editor"
```

---

### Task 6: Chef Profile Avatar Upload/Removal, Public Chef Reporting (Apple 1.2), Legal Copy & Golden/CI Gate

**Files:**
- Modify: `app/lib/features/profile/data/profile_repository.dart`
- Modify: `app/lib/features/profile/presentation/chef_profile_controller.dart`
- Modify: `app/lib/features/profile/presentation/widgets/chef_profile_header.dart`
- Modify: `app/lib/features/profile/presentation/profile_screen.dart`
- Modify: `app/lib/features/profile/presentation/public_chef_profile_screen.dart`
- Modify: `app/lib/features/moderation/data/moderation_repository.dart`
- Modify: `app/lib/features/moderation/presentation/report_recipe_sheet.dart`
- Modify: `app/lib/features/legal/presentation/privacy_policy_screen.dart`
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`
- Modify: `app/test/features/profile/presentation/profile_screen_test.dart`
- Modify: `app/test/features/profile/presentation/public_chef_profile_screen_test.dart`
- Modify: `app/test/features/moderation/presentation/report_recipe_sheet_test.dart`
- Update (if golden snapshots shifted due to avatar/card additions): `app/test/goldens/**`

**Interfaces:**
- Consumes: `MediaUploadService`, `mediaEnabledProvider`, `showPhotoSourceSheet`.
- Produces:
  - `ProfileRepository.updateAvatar(String mediaId)` (`PUT /api/v1/users/me/avatar`) & `removeAvatar()` (`DELETE /api/v1/users/me/avatar`).
  - `ModerationRepository.reportUserProfile({required String ownerHandle, required ReportReasonView reason, String? details})`.
  - `showReportChefSheet(BuildContext, {required String ownerHandle})`.

- [ ] **Step 1: Add ARB strings (`app_en.arb`, `app_es.arb`, including `/privacy` photo disclosure) and write failing tests**

Test:
- `ProfileRepository.updateAvatar` & `removeAvatar` call `IdentityApi`.
- `ProfileScreen` / `ChefProfileHeader` allows tapping own avatar to upload/replace/remove when `mediaEnabled == true`, and hides edit affordance when `mediaEnabled == false`.
- `PublicChefProfileScreen` overflow menu shows **"Report chef"** (invoking `showReportChefSheet` -> `reportUserProfile` with `ReportTargetType.USER_PROFILE` and `recipeSlug: null`, or `showRequireAuthSheet` when guest).

- [ ] **Step 2: Run tests to verify they fail**

Run in `app/`: `flutter test test/features/profile/ test/features/moderation/`
Expected: FAIL.

- [ ] **Step 3: Implement avatar upload/remove flow, chef reporting, and privacy policy copy**

- [ ] **Step 4: Run full Flutter CI verification suite & update goldens if needed**

Run in `app/`:
1. `flutter gen-l10n`
2. `dart run build_runner build --delete-conflicting-outputs`
3. `dart format lib test`
4. `dart format --output=none --set-exit-if-changed lib test`
5. `flutter analyze`
6. `flutter test --exclude-tags golden`
7. `flutter test --tags golden` (if any goldens fail solely from new avatar/photo UI, inspect and run `flutter test --tags golden --update-goldens`, then re-run `flutter test --tags golden`!)
8. `flutter build web --release --dart-define-from-file=env/prod.json`

- [ ] **Step 5: Commit**

```bash
git add app/lib app/test
git commit -m "feat(app): add chef avatar picker, public chef reporting, privacy disclosure, and golden updates"
```
