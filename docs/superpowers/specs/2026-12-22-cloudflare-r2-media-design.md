# GastroGit — Cloudflare R2 Photos & Profile Pictures Design

- **Date:** 2026-12-22
- **Status:** Draft (Pending User Approval)
- **Gates Covered:** G1 (Domain Model), G2 (Behaviour), G3 (REST Contract), G4 (UX & Client Pipeline)
- **Target Topology:** Flutter (iOS / Android / GitHub Pages Web) + Spring Boot 4 (Render Free, 512 MB RAM) + PostgreSQL 17 (Aiven Free, 1 GB disk) + **Cloudflare R2 (Private Bucket, Zero Custom Domains)**

---

## 1. Intent & Why

GastroGit currently versions recipes purely as structured text (`ingredients`, `steps`, `metadata`). Adding photography makes recipes visually compelling in Explore/My Recipes, lets chefs show intermediate visual cues alongside cooking steps and final dish results across iterations, and personalises chef profiles with avatars — all while staying faithful to GastroGit's Git-inspired content-addressed model and zero-cost indie cloud stack.

A second explicit goal of this project is **hands-on learning**: the developer is a backend engineer who wants to understand and build the Cloudflare R2 setup, S3 SigV4 pre-signed URLs, hexagonal ports/repositories, reference-counted media deduplication, and deletion outbox step by step rather than treating media storage as an opaque black box.

---

## 2. Goals, Non-Goals, and Anti-Goals

### Goals
1. **Commit-Versioned Recipe Photos:** Photos belong to a `RecipeSnapshot` (1 optional dish result/cover photo + up to 1 optional photo per `CookingStep`, capped at 15 photos per commit) and are deeply integrated into recipe cards (derived from default branch head), recipe/commit detail views, step cards, and the commit composer.
2. **Zero-Duplication Referencing Across Commits, Branches, and Forks:** Unchanged photos are reused by reference (`mediaId`) across commits, branches, and forks — never re-uploaded and never duplicated as extra objects in R2.
3. **Chef Profile Pictures (PFPs):** Chefs can upload, replace, and remove their avatar. Replacing or removing an avatar immediately queues the previous R2 object for deletion.
4. **Client-Side Compression & Bandwidth Optimization:** Photos are resized, compressed (WebP with JPEG fallback), EXIF/GPS-stripped, and SHA-256 hashed on the client *before* upload. Combined with time-bucketed signed GET URLs and `mediaId`-keyed disk caching, this minimises both R2 storage (10 GB free) and R2 Class B reads (10M/mo free).
5. **Zero Custom Domains on Cloudflare R2:** Everything operates on a **private R2 bucket** using direct pre-signed PUT uploads and pre-signed GET downloads, working directly with GitHub Pages (`github.io`) and Render (`onrender.com`) with no DNS or custom domain purchase.
6. **Hard Free-Tier Guardrails & GDPR/Store Compliance:** Backend-enforced global and per-user storage quotas protect against accidental R2 charges; account deletion (`DELETE /api/v1/users/me`) hard-deletes all photos uploaded by the user without breaking surviving forks; GDPR export includes a media manifest.
7. **Vendor-Agnostic Hexagonal Architecture:** All object storage interaction lives behind a single `MediaStoragePort` + `S3CompatibleMediaStorageAdapter` (AWS SDK v2), so local dev (**RustFS** / **LocalStack**), Cloudflare R2, Backblaze B2, or AWS S3 are interchangeable via environment variables.

### Non-Goals
- Video uploads or GIF animations (static raster photos only: WebP, JPEG, PNG).
- Custom CDN domain / Cloudflare Workers image proxy in Milestone 1 (explicitly zero-domain).
- Server-side image transcoding or thumbnail generation on Render (prohibited by 512 MB RAM).
- Cook Run photos (Phase 9 will reuse the `media` module built here without changing its core storage architecture).
- Automated AI/ML NSFW scanning or a full admin web panel/role system in Milestone 1 (Apple 1.2 reporting is extended to chef profiles/avatars, and moderation takedown uses an internal lifecycle method + SQL runbook; automated scanning or an admin UI can plug in later).

### Anti-Goals
- **No image bytes through Render:** Spring Boot never receives `multipart/form-data` image payloads and never proxies image downloads.
- **No binary blobs in PostgreSQL:** Aiven Free is capped at 1 GB total disk; PostgreSQL stores only metadata, references, and outbox rows.
- **No storage URLs inside `CommitHash`:** `RecipeSnapshot` hashes provider-agnostic `MediaRef` metadata only — never signed URLs, bucket names, or domains.
- **No MinIO dependency:** Upstream open-source MinIO was archived and dropped official community Docker images; use **RustFS** / **LocalStack** locally instead.
- **No ArchUnit regressions:** Zero module dependency cycles and zero adapter-to-adapter coupling (`HexagonalArchitectureTest` must stay green).

---

## 3. Hard Constraints

| Constraint | Source | Architectural Impact |
| :--- | :--- | :--- |
| **Render Free Web Service** | `render.yaml`, `backend/Dockerfile` | 512 MB RAM (~384 MB JVM heap), ephemeral disk, 15-min idle spin-down. Uploads and downloads go **directly between Flutter and R2** via pre-signed URLs. |
| **Aiven Free PostgreSQL** | `docs/release/README.md` | 1 GB disk cap. Only small metadata tables (`media_assets`, `commit_media_refs`, `media_deletion_outbox`) live in Postgres. |
| **GitHub Pages Flutter Web** | `docs/superpowers/specs/2026-11-19-cloud-deployment-design.md` | Cross-origin (`https://oscaralvarezsanz.github.io` ↔ `*.r2.cloudflarestorage.com`). R2 bucket **must** configure CORS for `GET`, `PUT`, and `HEAD` so CanvasKit/SkWasm rendering and browser PUT uploads work. |
| **Cloudflare R2 Free Tier (No Native Hard Cap)** | Cloudflare R2 billing model | 10 GB Standard storage, 1M Class A ops, 10M Class B ops, $0 egress; no hard cap on R2. Backend enforces hard global (`8 GB`) and per-user (`50 MB`) quotas in Postgres + user configures Cloudflare Budget Alerts ($1 / $5). **Never** use Infrequent Access storage class. |
| **Existing Commit Hash Compatibility** | `ADR-009`, `ADR-011`, `RecipeSnapshot.java` | Existing seeded/stored commits have `v1` hashes with no photos. Snapshots with no photos **must** produce the exact same `v1` canonical string and SHA-256 hash. |
| **Hexagonal & Modular Monolith Rules** | `ADR-001`, `HexagonalArchitectureTest.java` | Dedicated `com.gastrogit.media` module with zero outgoing dependencies on other modules. `identity`, `versioning`, and `discovery` depend only on `media.application.port.in.*Port`. |
| **Store & GDPR Compliance** | `ADR-014`, `docs/release/store-compliance-and-privacy.md` | Apple 5.1.1(v) / Google Play account deletion must purge all user-uploaded photos; Apple 1.2 UGC reporting covers both public recipes and chef profiles/avatars; iOS `Info.plist` camera & photo library purpose strings + updated Store Privacy declarations required. |

---

## 4. Architecture Overview & Module Boundaries

### 4.1 Bounded Context Dependency Graph

```mermaid
flowchart LR
    ID["identity\n(users, avatars, GDPR delete/export)"] -->|"*Port"| MEDIA["media\n(uploads, confirm, signed GET, GC, outbox)"]
    VER["versioning\n(recipes, commits, commit_media_refs)"] -->|"*Port"| MEDIA
    VER -->|"pure domain"| KIT["kitchen\n(RecipeSnapshot, CookingStep, MediaRef)"]
    DISC["discovery\n(explore thumbnails & avatars)"] -->|"*Port"| MEDIA
    MEDIA -->|"MediaStoragePort\n(AWS SDK v2 S3)"| R2[("Cloudflare R2 (prod)\nRustFS / LocalStack (local)")]
    MEDIA --> PG[("PostgreSQL 17")]
```

- **`com.gastrogit.kitchen.domain`**: Adds pure immutable value object `MediaRef` (Java + Lombok only; zero dependency on `media`).
- **`com.gastrogit.media`** *(new bounded context)*:
  - `domain`: `MediaAsset`, `MediaPurpose`, `MediaStatus`, `UploadGrant`, `SignedMediaUrl`, `MediaDeletionOutboxEntry`, domain exceptions.
  - `application.port.in`:
    - `RequestMediaUploadPort`
    - `ConfirmMediaUploadPort`
    - `ResolveMediaUrlPort` (batch resolution `Map<UUID, SignedMediaUrl> resolveReadableUrls(Set<UUID> mediaIds)`)
    - `ManageMediaLifecyclePort` (validate ownership/readiness, attach/detach commit refs, schedule single-object deletion for replaced avatar, hard-delete all assets owned by a user, export user media manifest, sweep expired/unreferenced media).
  - `application.port.out`: `MediaAssetRepository`, `CommitMediaRefRepository`, `MediaDeletionOutboxRepository`, `MediaStoragePort`.
  - `infrastructure.in.web`: `MediaController`, `MediaWebMapper`, `MediaExceptionHandler`.
  - `infrastructure.out.storage`: `S3CompatibleMediaStorageAdapter` (`software.amazon.awssdk:s3` with `S3Client` + `S3Presigner`, endpoint override, `pathStyleAccessEnabled(true)`, and `RequestChecksumCalculation.WHEN_REQUIRED` / `ResponseChecksumValidation.WHEN_REQUIRED` for Cloudflare R2 compatibility) plus `NoOpMediaStorageAdapter` when `gastrogit.media.enabled=false`.
  - `infrastructure.out.persistence`: JPA/JdbcClient repositories for `media_assets`, `commit_media_refs`, `media_deletion_outbox`.
  - `infrastructure.out.scheduler`: `MediaCleanupScheduler` (processes `media_deletion_outbox`, sweeps expired `PENDING` uploads, and sweeps unreferenced `RECIPE_PHOTO` assets).

### 4.2 Direct Upload & Confirm Sequence

```mermaid
sequenceDiagram
    actor App as Flutter App (iOS / Android / Web)
    participant API as Spring Boot Backend (Render)
    participant DB as PostgreSQL (Aiven)
    participant R2 as Cloudflare R2 (Private Bucket)

    App->>App: Pick photo -> resize & WebP/JPEG compress -> strip EXIF -> SHA-256
    App->>API: POST /api/v1/media/uploads { purpose, contentType, sizeBytes, sha256, width, height }
    API->>DB: Check dedup (owner + purpose + sha256 + READY)
    alt Identical READY photo already owned by user
        API-->>App: 200 OK { mediaId, status: READY, alreadyExists: true, url, expiresAt }
    else New upload needed
        API->>DB: Verify rate limit, global quota (< 8 GB), user quota (< 50 MB)
        API->>DB: Insert media_assets (status=PENDING)
        API->>R2: Generate SigV4 Pre-Signed PUT URL (5-min TTL, exact Content-Type & Content-Length)
        API-->>App: 201 Created { mediaId, status: PENDING, alreadyExists: false, uploadUrl, requiredHeaders, expiresAt }
        App->>R2: HTTP PUT compressed bytes directly to uploadUrl
        R2-->>App: 200 OK
        App->>API: POST /api/v1/media/{mediaId}/confirm
        API->>R2: HEAD object (verify exists, sizeBytes <= limit) + GET bytes=0-11 (verify magic bytes)
        API->>DB: Update media_assets SET status = READY, confirmed_at = NOW()
        API-->>App: 200 OK { mediaId, status: READY, sha256, width, height, url, expiresAt }
    end
```

---

## 5. Domain Model & Invariants (G1 / G2)

### 5.1 `kitchen.domain`: `MediaRef`, `RecipeSnapshot`, `CookingStep`

- **`MediaRef` (`@Value @Builder(toBuilder = true)`):**
  - `UUID mediaId` (required).
  - `String sha256` (required, 64-char lowercase hex `^[0-9a-f]{64}$`).
  - `Integer width` (optional/nullable for backward safety, when present `1..4096`).
  - `Integer height` (optional/nullable, when present `1..4096`).
  - `String altText` (optional, nullable, trimmed & whitespace-collapsed, max `200` chars, must not contain `"|"`).
  - `toCanonicalString()`: `<mediaId>|<sha256>|<altText-or-empty>`. *(Dimensions are display hints and excluded from hash identity, or included — Builder Call: exclude width/height from canonical string so only content identity + alt text affect commit hashes.)*
- **`CookingStep` update:**
  - Adds nullable `MediaRef photo` (default `null`).
  - **Backward-compatible `toCanonicalString()`:**
    - When `photo == null`: produces the **exact existing `v1` string** (`<stepNumber>|<id>|<instruction>|<duration>|<temp>`).
    - When `photo != null`: appends `|PHOTO:<photo.toCanonicalString()>`.
- **`RecipeSnapshot` update:**
  - Adds nullable `MediaRef coverPhoto` (default `null`).
  - **Invariant:** Total distinct/attached photos in a snapshot (`(coverPhoto != null ? 1 : 0) + count(step.photo != null)`) must be `<= 15`.
  - **Backward-compatible `toCanonicalString()`:**
    - When `coverPhoto == null` and no step has a photo: produces the **exact existing `v1` string** — zero hash breakage for existing commits or tests.
    - When `coverPhoto != null`: appends `\nCOVER|<coverPhoto.toCanonicalString()>` after `STEP|` lines.
  - **Consequence for `Commit.createChild`:** Adding, changing, or removing the cover photo or any step photo changes `snapshot.calculateHash()`, so a photo-only update is a valid new commit (not rejected by the no-op commit guard!).

### 5.2 `media.domain`: `MediaAsset` & Rules

- **`MediaPurpose` (`enum`):** `AVATAR`, `RECIPE_PHOTO`.
- **`MediaStatus` (`enum`):** `PENDING`, `READY`, `DELETED`.
- **Allowed MIME types (strict allowlist; SVG forbidden):**
  - `image/webp` (preferred)
  - `image/jpeg`
  - `image/png`
- **Hard size & dimension caps (validated at upload request + confirm):**
  - `RECIPE_PHOTO`: `sizeBytes` in `1 .. 2_097_152` (2 MB); `width`/`height` `<= 2048` (client targets `<= 1600`).
  - `AVATAR`: `sizeBytes` in `1 .. 524_288` (512 KB); `width`/`height` `<= 1024` (client targets `512×512`).
- **Storage quota caps (protecting Cloudflare R2's 10 GB free tier):**
  - Global active (`status IN ('PENDING', 'READY')`) cap: configurable via `GASTROGIT_MEDIA_MAX_TOTAL_BYTES`, default **8 GB** (`8_589_934_592` bytes). Exceeding returns `507 Insufficient Storage` (`MEDIA_STORAGE_QUOTA_EXCEEDED`).
  - Per-user active cap: configurable via `GASTROGIT_MEDIA_MAX_USER_BYTES`, default **50 MB** (`52_428_800` bytes ≈ 250 compressed recipe photos). Exceeding returns `413 Content Too Large` / `400` (`USER_MEDIA_QUOTA_EXCEEDED`).
- **Object key format (immutable, non-guessable, private bucket):**
  - `avatars/{ownerUserId}/{mediaId}.{ext}`
  - `recipes/{ownerUserId}/{mediaId}.{ext}`
  - *(Extension derived strictly from validated MIME type: `webp`, `jpg`, `png` — never from user filename.)*

### 5.3 Media Ownership & Reference Authorization (G2)

When creating a recipe (`POST /api/v1/recipes`) or creating a commit (`POST /api/v1/recipes/.../commits`):
1. Collect all `MediaRef`s referenced by `snapshot.coverPhoto` and `snapshot.steps[*].photo`.
2. For every referenced `mediaId`:
   - Must exist in `media_assets` with `status == READY` and `purpose == RECIPE_PHOTO`.
   - The `MediaRef.sha256` stored on the commit is populated from the DB row (`media_assets.sha256`) so commits always stay consistent with their `media_asset` record. *(**Builder Call on Checksums:** `media_assets.sha256` is treated as a client-computed deduplication digest rather than forcing `x-amz-checksum-sha256` on R2 pre-signed PUTs — AWS SDK v2 flexible checksums break R2 & cross-origin browser PUTs unless disabled with `RequestChecksumCalculation.WHEN_REQUIRED`. Object integrity is enforced at `/confirm` via S3 `HEAD` exact `contentLength == sizeBytes` plus `GET bytes=0-11` magic-byte verification against `contentType`.)*
   - **Authorization rule:** Either:
     - `mediaAsset.ownerUserId.equals(committingUserId)`, **OR**
     - `mediaId` is **already referenced** by the parent commit (enables continuing to reference inherited photos in a forked recipe across future edits without re-uploading!).
   - Attempting to attach an arbitrary `mediaId` belonging to another user's private recipe returns `403` / `400` (`MEDIA_ACCESS_DENIED`).
3. Inside the same transaction as inserting the `commits` row, insert `(commit_id, media_id)` rows into `commit_media_refs` (idempotent `ON CONFLICT DO NOTHING` if the same photo is used as both cover and a step photo in one commit).

### 5.4 Lifecycle, Replacement, Garbage Collection & GDPR Deletion (G2)

| Event | Synchronous DB Transaction | Asynchronous R2 Cleanup (`MediaCleanupScheduler`) |
| :--- | :--- | :--- |
| **Replace PFP** (`PUT /api/v1/users/me/avatar`) | Verify new `mediaId` is `READY`, `AVATAR`, owned by user. Update `users.avatar_media_id = newId`. If `oldId != null && !oldId.equals(newId)`, set old `media_assets.status = 'DELETED'` and insert `old.object_key` into `media_deletion_outbox`. | Worker deletes `old.object_key` from R2 and deletes outbox row on success (retries with backoff on transient error). |
| **Remove PFP** (`DELETE /api/v1/users/me/avatar`) | Set `users.avatar_media_id = NULL`, mark old `media_assets.status = 'DELETED'`, enqueue `old.object_key` in `media_deletion_outbox`. | Same outbox worker deletes object from R2. |
| **Edit recipe / delete single recipe** | Deleting a recipe cascades `commits` → `commit_media_refs`. Nothing is deleted from R2 synchronously. | Periodic GC sweep (e.g. every 6 hours) finds `RECIPE_PHOTO` assets where `status = 'READY'`, `confirmed_at < NOW() - INTERVAL '24 hours'` (grace window so drafts in progress are never collected!), and `NOT EXISTS (SELECT 1 FROM commit_media_refs WHERE media_id = m.id)`. Marks them `DELETED` and enqueues their `object_key`s in `media_deletion_outbox`. |
| **Fork a public recipe** *(Phase 6 alignment)* | Fork's new root commit copies `RecipeSnapshot` (including `MediaRef`s) and inserts `commit_media_refs` rows pointing to the **exact same `media_id`s**. Zero R2 duplication. | Original R2 objects stay alive as long as the fork references them (unless the original uploader deletes their entire account). |
| **Delete account** (`DELETE /api/v1/users/me`) | Inside the account-deletion transaction: (1) find all `media_assets` with `owner_user_id = :userId` and `status != 'DELETED'`; (2) enqueue every `object_key` into `media_deletion_outbox`; (3) delete rows in `commit_media_refs` referencing those `media_id`s; (4) mark those `media_assets.status = 'DELETED'` (or delete rows after capturing keys in outbox — **Builder Call:** delete `media_assets` rows cleanly via `ON DELETE CASCADE` after inserting `object_key`s into `media_deletion_outbox` so zero PII metadata remains!). Surviving forks keep their JSONB snapshots intact; read-time URL resolution returns `url: null` for deleted `mediaId`s, rendering the clean placeholder. | Outbox worker hard-deletes all queued R2 objects. |
| **Moderation takedown** *(Builder Call: internal service + SQL runbook, no admin API in M1)* | Internal `ManageMediaLifecyclePort.takedownMedia(mediaId, reason)` (or documented SQL runbook in `docs/release/store-compliance-and-privacy.md`) sets `media_assets.status = 'DELETED'`, clears `users.avatar_media_id` if applicable, and inserts `object_key` into `media_deletion_outbox`. | Outbox worker hard-deletes the object from R2; all future reads resolve `url: null`. |
| **Abandoned upload (`PENDING`)** | Client requested PUT URL and never called `/confirm`. | Periodic sweep (hourly) finds `status = 'PENDING'` and `created_at < NOW() - INTERVAL '1 hour'`, enqueues `object_key` in `media_deletion_outbox` (safe even if object was never uploaded — S3 `DeleteObject` is idempotent!), and deletes the `PENDING` row. |

> **Important note on Render Free spin-down & schedulers:** Render Free spins down after 15 minutes of inactivity. Running the outbox processor both via `@Scheduled(fixedDelay = ...)` **and** triggering a non-blocking async drain right after outbox writes (plus once shortly after startup) guarantees deleted PFPs and account-deletion objects are purged promptly even on an intermittently sleeping free instance.

---

## 6. Database Schema (Flyway `V4__media_assets_and_avatars.sql`)

Current migrations in `backend/src/main/resources/db/migration/` are `V1`, `V2`, and `V3`. This feature adds `V4__media_assets_and_avatars.sql`:

```sql
CREATE TABLE media_assets (
    id            UUID         PRIMARY KEY,
    owner_user_id UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    purpose       VARCHAR(24)  NOT NULL,
    status        VARCHAR(16)  NOT NULL,
    object_key    VARCHAR(255) NOT NULL,
    content_type  VARCHAR(64)  NOT NULL,
    size_bytes    BIGINT       NOT NULL,
    sha256        CHAR(64)     NOT NULL,
    width         INTEGER,
    height        INTEGER,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    confirmed_at  TIMESTAMPTZ,
    CONSTRAINT uq_media_assets_object_key UNIQUE (object_key),
    CONSTRAINT chk_media_assets_purpose CHECK (purpose IN ('AVATAR', 'RECIPE_PHOTO')),
    CONSTRAINT chk_media_assets_status  CHECK (status IN ('PENDING', 'READY', 'DELETED')),
    CONSTRAINT chk_media_assets_size    CHECK (size_bytes > 0)
);

-- Fast per-user SHA-256 deduplication lookup
CREATE INDEX idx_media_assets_owner_dedup
    ON media_assets (owner_user_id, purpose, sha256)
    WHERE status = 'READY';

-- Fast quota aggregation & cleanup sweeps
CREATE INDEX idx_media_assets_owner_status ON media_assets (owner_user_id, status);
CREATE INDEX idx_media_assets_pending_created ON media_assets (created_at) WHERE status = 'PENDING';

-- Commit <-> Media reference table (many-to-many across commits, branches, and forks)
CREATE TABLE commit_media_refs (
    commit_id UUID NOT NULL REFERENCES commits(id) ON DELETE CASCADE,
    media_id  UUID NOT NULL REFERENCES media_assets(id) ON DELETE CASCADE,
    PRIMARY KEY (commit_id, media_id)
);

CREATE INDEX idx_commit_media_refs_media_id ON commit_media_refs (media_id);

-- Transactional outbox for reliable asynchronous R2 object deletion
CREATE TABLE media_deletion_outbox (
    id              UUID         PRIMARY KEY,
    object_key      VARCHAR(255) NOT NULL,
    reason          VARCHAR(32)  NOT NULL,
    attempts        INTEGER      NOT NULL DEFAULT 0,
    next_attempt_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    last_error      VARCHAR(500),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_media_deletion_outbox_due ON media_deletion_outbox (next_attempt_at);

-- Chef profile picture pointer
ALTER TABLE users
    ADD COLUMN avatar_media_id UUID REFERENCES media_assets(id) ON DELETE SET NULL;

-- Extend content_reports (V3) to support Apple 1.2 chef profile / avatar reporting
ALTER TABLE content_reports
    ADD COLUMN target_type VARCHAR(24) NOT NULL DEFAULT 'RECIPE',
    ALTER COLUMN target_recipe_slug DROP NOT NULL,
    ADD CONSTRAINT chk_content_reports_target_type
        CHECK (target_type IN ('RECIPE', 'USER_PROFILE')),
    ADD CONSTRAINT chk_content_reports_recipe_slug_required
        CHECK (target_type <> 'RECIPE' OR target_recipe_slug IS NOT NULL);
```

**Why `commit_media_refs` + `ON DELETE CASCADE` is so clean:**
- Deleting a recipe cascades `repositories → commits → commit_media_refs`. Any `media_id` still referenced by another commit/fork retains its row in `commit_media_refs`.
- Deleting a user first copies all `object_key`s from `media_assets WHERE owner_user_id = :id` into `media_deletion_outbox`, then `DELETE FROM users` automatically cascades `media_assets` and `commit_media_refs` cleanly — zero orphaned foreign keys and zero PII left in Postgres!

---

## 7. Cloudflare R2 Zero-Domain Setup & Caching Strategy

### 7.1 Time-Bucketed Pre-Signed GET URLs (Key Cost Optimization)
A naïve pre-signed GET URL signed at `Instant.now()` changes on every HTTP request, breaking browser caching and Flutter's `cached_network_image`, multiplying R2 Class B reads.

**Solution (Builder Call):**
- Quantize the signing timestamp to the start of the current **1-hour UTC window** (`bucketStart = now.truncatedTo(ChronoUnit.HOURS)`) and sign with a **2-hour expiration** (`expiresAt = bucketStart + 2h`).
  - Example: Any request between `14:00:00Z` and `14:59:59Z` receives the **exact same signed URL**, valid until `16:00:00Z` (guaranteed minimum remaining validity: **60 minutes**).
- Set `ResponseCacheControl: private, max-age=3600` (or `public, max-age=3600` for public recipe reads) on the pre-signed GET request query parameters so browsers cache the decoded image across reloads.
- In Flutter mobile (`cached_network_image`), pass **`cacheKey: mediaId`** so even after the signed URL rotates at the next hour boundary, the device serves the already-downloaded immutable image from local disk without hitting R2 at all!
- **Privacy guarantee:** For `PRIVATE` recipes, signed URLs are only issued to the authenticated owner and naturally expire within 1–2 hours if a recipe is toggled from `PUBLIC` to `PRIVATE`.

### 7.2 R2 Configuration & Environment Variables (Zero Code Changes Across Environments)

| Environment Variable | Local (`docker-compose.yml`) | Production (Render + Cloudflare R2) |
| :--- | :--- | :--- |
| `GASTROGIT_MEDIA_ENABLED` | `true` | `true` |
| `GASTROGIT_MEDIA_S3_ENDPOINT` | `http://localhost:9000` (RustFS) | `https://<account-id>.r2.cloudflarestorage.com` |
| `GASTROGIT_MEDIA_S3_REGION` | `us-east-1` | `auto` |
| `GASTROGIT_MEDIA_S3_BUCKET` | `gastrogit-media-local` | `gastrogit-media-prod` |
| `GASTROGIT_MEDIA_S3_ACCESS_KEY` | `rustfsadmin` | `<R2 API Token Access Key ID>` |
| `GASTROGIT_MEDIA_S3_SECRET_KEY` | `rustfsadmin` | `<R2 API Token Secret Access Key>` |
| `GASTROGIT_MEDIA_S3_PATH_STYLE` | `true` | `true` *(recommended across R2, RustFS, and LocalStack with SigV4)* |
| `GASTROGIT_MEDIA_MAX_TOTAL_BYTES` | `8589934592` (8 GB) | `8589934592` (8 GB) |
| `GASTROGIT_MEDIA_MAX_USER_BYTES` | `52428800` (50 MB) | `52428800` (50 MB) |

**Safe Rollout Flag (`GASTROGIT_MEDIA_ENABLED=false`, Builder Call):**
- When `GASTROGIT_MEDIA_ENABLED=false` (e.g. deploying backend code to Render before R2 env vars are configured, or running locally without RustFS), Spring wires `NoOpMediaStorageAdapter`: upload/confirm endpoints return `503 Service Unavailable` (`MEDIA_UNAVAILABLE`), URL resolution returns empty maps, and `GET /api/v1/meta/client-policy` returns `mediaEnabled: false` so Flutter cleanly hides photo upload controls without crashing.
- **AWS SDK v2 R2 Compatibility Note (Builder Call):** Both `S3Client` and `S3Presigner` must configure `RequestChecksumCalculation.WHEN_REQUIRED` and `ResponseChecksumValidation.WHEN_REQUIRED` so AWS SDK v2 does not inject unsupported flexible checksum headers (`x-amz-checksum-crc32` / `x-amz-checksum-sha256`) into R2 pre-signed PUT URLs.

**Cloudflare R2 Bucket CORS Policy (required for Flutter Web on GitHub Pages + local dev):**
```json
[
  {
    "AllowedOrigins": [
      "https://oscaralvarezsanz.github.io",
      "http://localhost:8080",
      "http://localhost:8088",
      "http://127.0.0.1:8080",
      "http://127.0.0.1:8088"
    ],
    "AllowedMethods": ["GET", "PUT", "HEAD"],
    "AllowedHeaders": ["Content-Type", "Content-Length", "If-None-Match"],
    "ExposeHeaders": ["ETag"],
    "MaxAgeSeconds": 3600
  }
]
```

**Cloudflare R2 Hands-On Learning Checklist (to be detailed step-by-step in the implementation plan):**
1. Create a single private R2 bucket (`gastrogit-media-prod`, **Standard** storage class, EU or automatic location hint).
2. Create an **Object Read & Write** API token scoped strictly to `gastrogit-media-prod` (least privilege).
3. Apply the CORS policy above in Bucket Settings.
4. Configure Cloudflare **Budget Alerts** at `$1` and `$5` under `Manage Account → Billing → Billable Usage`.
5. Add the `GASTROGIT_MEDIA_*` secrets/vars to Render Dashboard (and placeholders to `render.yaml`).

---

## 8. REST API Contract Changes (G3 — `api/openapi.yaml`)

All changes are strictly **additive and backward-compatible** for existing clients.

### 8.1 New Endpoints (`Media` tag)

| Method & Path | Auth | Request / Response | Errors |
| :--- | :--- | :--- | :--- |
| `POST /api/v1/media/uploads` | JWT required | Request: `CreateMediaUploadRequest` (`purpose`, `contentType`, `sizeBytes`, `sha256`, `width`, `height`). Response `201` (new `PENDING` with `uploadUrl`, `requiredHeaders`, `expiresAt`) or `200` (dedup hit: `alreadyExists: true`, `status: READY`, `url`, `expiresAt`). | `400 VALIDATION_ERROR`, `413 USER_MEDIA_QUOTA_EXCEEDED`, `429 RATE_LIMITED`, `507 MEDIA_STORAGE_QUOTA_EXCEEDED` |
| `POST /api/v1/media/{mediaId}/confirm` | JWT required (owner only) | Confirms upload after `PUT` to R2 (`HEAD` + magic-byte check). Response `200` `MediaAssetResponse` (`mediaId`, `status: READY`, `sha256`, `width`, `height`, `url`, `expiresAt`). | `400 INVALID_MEDIA_CONTENT`, `403`, `404 MEDIA_NOT_FOUND` |

### 8.2 Profile Picture Endpoints (`Identity` tag)

| Method & Path | Auth | Behaviour |
| :--- | :--- | :--- |
| `PUT /api/v1/users/me/avatar` | JWT required | Body: `{ "mediaId": "<uuid>" }`. Validates `READY` + `AVATAR` + owned by caller, updates `users.avatar_media_id`, queues old avatar for R2 deletion. Returns `200 UserProfileResponse`. |
| `DELETE /api/v1/users/me/avatar` | JWT required | Clears `users.avatar_media_id`, queues old avatar for R2 deletion. Returns `204 No Content`. |

### 8.3 Additive Fields on Existing Schemas

- **`MediaRef` (OpenAPI schema):** `{ mediaId: uuid, sha256?: string, width?: int, height?: int, altText?: string, url?: uri, expiresAt?: date-time }`
  - On **write** (`CreateRecipeRequest` / `CreateCommitRequest`): client sends `{ mediaId, altText? }` (`sha256`, `width`, `height`, `url` are ignored on input and populated authoritatively by the backend!).
  - On **read** (`CommitDetailResponse`): backend populates `mediaId`, `sha256`, `width`, `height`, `altText`, and freshly signed `url` + `expiresAt` (or `url: null` if the underlying asset was deleted via account erasure).
- **`RecipeSnapshot`:** adds optional `coverPhoto: MediaRef`.
- **`CookingStep`:** adds optional `photo: MediaRef`.
- **`RecipeSummaryResponse` & `RecipeDetailResponse`:** add optional `coverPhoto: MediaRef` (resolved from the recipe's default branch head commit's `coverPhoto`) and optional `ownerAvatar: MediaRef` (resolved from `users.avatar_media_id`), both batch-signed in one `ResolveMediaUrlPort` call per page so Explore, My Recipes, and Recipe Detail render thumbnails and `ChefChip` avatars with zero N+1 queries.
- **`UserProfileResponse` & `PublicUserProfileResponse`:** add optional `avatar: MediaRef` *(Builder Call: using `MediaRef` consistently gives Flutter both `mediaId` for disk `cacheKey` and the signed `url`)*.
- **`ClientPolicyResponse`:** adds `mediaEnabled: boolean` *(Builder Call: lets Flutter hide upload/picker controls gracefully when `GASTROGIT_MEDIA_ENABLED=false`)*.
- **`CreateContentReportRequest` & `ContentReportResponse` (Apple 1.2 profile/avatar reporting):** add optional `targetType: ReportTargetType` (`RECIPE | USER_PROFILE`, defaulting to `RECIPE` for full backward compatibility) and make `recipeSlug` optional when `targetType == USER_PROFILE`.
- **`UserDataExportResponse` (GDPR):** adds `media: List<ExportedMediaAsset>` (`id`, `purpose`, `contentType`, `sizeBytes`, `sha256`, `createdAt`, `downloadUrl`, `downloadUrlExpiresAt`).

---

## 9. Frontend UX & Client-Side Compression Pipeline (G4 — Flutter)

### 9.1 Client-Side Compression & Optimization Pipeline (`app/lib/core/media/`)
Before any network request is made, `MediaCompressionService` processes every picked photo locally:
1. **Pick:** `image_picker` on mobile opens a clean 2-option source sheet — **Take photo (Camera)** (`ImageSource.camera`) or **Choose from library** (`ImageSource.gallery`, using iOS `PHPickerViewController` and Android Photo Picker with zero broad storage permissions on Android 13+); on Web it opens the native browser file picker (`<input type="file" accept="image/*">`). Handle camera permission-denied states gracefully with a localized hint.
2. **Decode, Orient, Strip EXIF & Resize:**
   - **Mobile (iOS/Android):** `flutter_image_compress` auto-rotates via EXIF orientation, strips all EXIF/GPS metadata (`keepExif: false`), resizes to `≤ 1600 px` longest edge (recipes) or center-cropped `512×512 px` (avatars), encodes to **WebP** at quality `80` (with fallback to JPEG quality `82` if platform WebP encoding fails).
   - **Web (GitHub Pages):** Native browser Canvas (`createImageBitmap` + `HTMLCanvasElement.toBlob('image/webp', 0.80)`, automatically falling back to `image/jpeg` on browsers where `toBlob('image/webp')` returns PNG). Canvas re-encoding is near-instant, adds almost zero JS bundle size, and automatically strips all EXIF/GPS metadata.
3. **Adaptive Size Guarantee:** If the compressed result still exceeds the backend cap (2 MB recipe / 512 KB avatar), automatically re-encode once at quality `65` (and if still over, fail gracefully with a localized message).
4. **SHA-256 Pre-Check & Upload:** Compute SHA-256 (`package:crypto`) of the final compressed bytes → call `POST /api/v1/media/uploads` → if `alreadyExists == false`, `Dio.put(uploadUrl, data: bytes)` with live progress bar (using a plain Dio instance **without** GastroGit's `Authorization` header so S3 SigV4 is never broken!) → call `POST /api/v1/media/{mediaId}/confirm`.

### 9.2 App Integration (Design System & Screens)
Built with GastroGit's warm editorial *"kitchen meets terminal"* design system ([ADR-017](file:///E:/dev/Projects/GastroGit/docs/decisions/017-brand-identity-and-design-system.md)):
- **New Design System Components (`app/lib/design_system/domain/`):**
  - `GastroNetworkImage`: Wraps `CachedNetworkImage` on mobile (`cacheKey: mediaRef.mediaId`) and `Image.network` on Web, with warm surface skeleton shimmer, graceful broken/deleted-image placeholder, and semantic accessibility `altText`.
  - `ChefAvatar`: Circular avatar rendered from `avatar: MediaRef?`, falling back seamlessly to the existing monogram/initials circle when `null` (replaces static initials in `ChefChip`, profile header, and settings).
  - `PhotoLightbox`: Full-screen pinch-to-zoom viewer with caption/alt text.
  - `PhotoPickerTile`: Reusable add/preview/replace/remove/upload-progress widget used in the recipe editor and profile settings. For recipe cover & step photos, includes an optional **caption / alt text** field (`<= 200` chars, `|` disallowed) bound to `MediaRef.altText` (omitted for avatars).
- **Screen-by-Screen Integration:**
  1. **Explore & My Recipes Cards:** Display a crisp 16:9 dish thumbnail at the top of recipe cards when `coverPhoto != null` and the chef's `ChefAvatar` in `ChefChip`; cards without photos preserve the existing clean editorial layout (no awkward empty grey boxes!).
  2. **Recipe Detail & Commit Detail Screens:**
     - Hero dish result image at the top of the recipe header (tappable for `PhotoLightbox`, showing caption if set) when `snapshot.coverPhoto != null`.
     - Inside `StepCard`: if `step.photo != null`, renders an inline rounded photo (with optional caption beneath) alongside/beneath the step instruction (tappable for `PhotoLightbox`).
  3. **Recipe Editor / Commit Composer:**
     - Dedicated **Dish Result Photo** picker + optional caption at the top of the composer (pre-populated with the parent commit's `coverPhoto` so unchanged photos keep their `mediaId` with zero re-upload!).
     - Optional **Attach Photo** action + optional caption on each editable step card (likewise preserving parent `step.photo.mediaId` unless replaced or removed).
     - Editing only a photo or its caption marks the snapshot dirty and enables committing.
     - Commit button waits/validates until any in-flight photo uploads finish confirming, and clearly surfaces upload errors with a one-tap retry.
     - When `ClientPolicy.mediaEnabled == false`, upload/picker controls are cleanly hidden.
  4. **Chef Profile & Settings:**
     - Own profile: tapping avatar opens a sheet (*Take photo* / *Choose from library* on mobile, *Choose photo* on Web, and *Remove photo* if set) with circular preview & immediate upload/swap.
     - Other chefs' public profiles (`PublicChefProfileScreen`): overflow menu includes **"Report chef"** (`targetType: USER_PROFILE`) alongside existing **"Block @handle"** to satisfy Apple 1.2 for avatars even when the chef has no public recipes.
- **Store Compliance Updates:**
  - Add both `NSPhotoLibraryUsageDescription` and `NSCameraUsageDescription` to `app/ios/Runner/Info.plist`, and verify Android `image_picker` FileProvider setup.
  - Update `docs/release/store-compliance-and-privacy.md` (including the SQL moderation takedown runbook) and in-app `/privacy` copy to disclose optional user-uploaded photos (encrypted in transit, deleted on account deletion).

---

## 10. Phase 6 Semantic Diff & Fork Compatibility

`ADR-021` (Semantic Diff & Forks) is already specified in `docs/decisions/021-phase-6-semantic-diff-and-forks.md` and `docs/tasks/phase-6/`. This media design stays 100% compatible with it:
- **Forks:** When Phase 6 forks a recipe from its head commit, copying `RecipeSnapshot` automatically preserves all `MediaRef`s; the fork service simply calls `ManageMediaLifecyclePort.attachCommitMediaRefs(newCommitId, snapshotMediaIds)` so the fork shares the exact same R2 objects at $0 storage cost.
- **Semantic Diff:** Adding `coverPhotoChanged` (`MediaDelta`: `ADDED` / `REMOVED` / `CHANGED`) and `StepDelta.photoChanged` to `SemanticRecipeDiffService` is a straightforward additive extension when Phase 6 is implemented.

---

## 11. What's Left to the Builder

The following implementation details are intentionally left to the implementing plan / builder:
- Exact AWS SDK v2 BOM version and Spring Boot 4 auto-configuration wiring (`@ConfigurationProperties(prefix = "gastrogit.media")`).
- Exact batch SQL query in `PostgresRecipeSearchRepository` / `RecipePersistenceAdapter` to fetch default-branch head commit `coverPhoto` metadata for `RecipeSummaryResponse` without N+1 queries.
- Exact RustFS Docker image tag in `infra/docker-compose.yml` and LocalStack/RustFS setup in `TestcontainersConfiguration.java`.
- Exact error code enum names beyond the key ones noted above (`USER_MEDIA_QUOTA_EXCEEDED`, `MEDIA_STORAGE_QUOTA_EXCEEDED`, `INVALID_MEDIA_CONTENT`, `MEDIA_ACCESS_DENIED`, `MEDIA_NOT_FOUND`).
- Exact retry backoff schedule and max-attempt dead-letter logging in `MediaCleanupScheduler`.
- Exact Spanish/English ARB strings and golden test cases for the new Flutter components.
