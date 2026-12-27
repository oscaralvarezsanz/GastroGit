# Cloudflare R2 Media Storage Setup Guide

Hands-on setup guide for GastroGit's private Cloudflare R2 bucket (zero custom domains) and local RustFS development server.

> **Cost safety reminder:** Cloudflare R2 offers 10 GB Standard storage, 1M Class A ops/mo, 10M Class B ops/mo, and $0 egress — with **no native hard cap**. Always use the **Standard** storage class (never Infrequent Access), keep backend quotas enabled (`8 GB` global / `50 MB` per user), and configure Budget Alerts before enabling uploads in production.

---

## 1. Local Development with RustFS

GastroGit uses **RustFS** locally instead of archived MinIO. The S3 API and web console are configured in [`infra/docker-compose.yml`](../../infra/docker-compose.yml).

Start PostgreSQL and RustFS:

```bash
docker compose -f infra/docker-compose.yml up -d postgres rustfs
```

- **S3 API endpoint:** `http://localhost:9000`
- **Web Console:** `http://localhost:9001` (credentials: `rustfsadmin` / `rustfsadmin`)

Run the backend against local RustFS (enabling auto-creation of `gastrogit-media-local` for local dev only):

```bash
export GASTROGIT_MEDIA_ENABLED=true
export GASTROGIT_MEDIA_S3_AUTO_CREATE_BUCKET=true
```

PowerShell:

```powershell
$env:GASTROGIT_MEDIA_ENABLED = "true"
$env:GASTROGIT_MEDIA_S3_AUTO_CREATE_BUCKET = "true"
```

Verify readiness:
- `GET http://localhost:8080/api/v1/meta/client-policy` returns `"mediaEnabled": true`.
- Open `http://localhost:9001` to inspect the created `gastrogit-media-local` bucket and uploaded `recipes/...` / `avatars/...` objects.

---

## 2. Create the Production R2 Bucket (Zero Custom Domains)

1. Log in to the **Cloudflare Dashboard** and navigate to **R2 Object Storage**.
2. Click **Create bucket**.
3. Configure:
   - **Bucket name:** `gastrogit-media-prod`
   - **Location:** Automatic (or **EU** if targeting European users)
   - **Default Storage Class:** **Standard** *(never select Infrequent Access — it adds minimum duration and retrieval fees)*
4. Leave **Public access / Custom Domains / R2.dev subdomain disabled**. GastroGit serves all objects exclusively through short-lived, time-bucketed SigV4 pre-signed URLs.
5. Copy the **S3 API endpoint** shown under bucket settings: `https://<account-id>.r2.cloudflarestorage.com` (without the bucket name suffix).

---

## 3. Create a Scoped API Token (Least Privilege)

1. In **R2 Object Storage**, go to **Manage R2 API Tokens**.
2. Click **Create API token** (use **Account API Token** or **User API Token**).
3. Configure:
   - **Permissions:** **Object Read & Write**
   - **Specify bucket(s):** **Apply to specific buckets only** -> select **`gastrogit-media-prod`**
   - **TTL:** Forever (or rotate periodically and update Render)
4. Click **Create API Token** and record immediately (the secret is shown only once):
   - **Access Key ID** -> `GASTROGIT_MEDIA_S3_ACCESS_KEY`
   - **Secret Access Key** -> `GASTROGIT_MEDIA_S3_SECRET_KEY`
   - **Use jurisdiction-specific endpoint (if applicable)** -> `GASTROGIT_MEDIA_S3_ENDPOINT`

---

## 4. Configure the Bucket CORS Policy

Flutter Web (GitHub Pages) and local browser dev perform direct cross-origin `PUT`, `GET`, and `HEAD` requests to `*.r2.cloudflarestorage.com`.

1. Open `gastrogit-media-prod` -> **Settings** -> **CORS Policy**.
2. Paste this exact JSON policy and save:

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

> **Note:** Never send GastroGit's `Authorization: Bearer ...` header on the direct `PUT` to R2 — doing so breaks SigV4 authentication and triggers a CORS/403 failure.
>
> **Note:** HTTP clients that restrict `Content-Length` (browsers / `fetch` / XHR / Flutter Web, and JDK `HttpClient`) should omit setting `Content-Length` manually and send the exact-length byte payload so the HTTP stack populates it automatically.

---

## 5. Set Cloudflare Budget Alerts ($1 / $5)

Because Cloudflare R2 has no native hard storage cap:

1. Navigate to **Manage Account -> Billing -> Billable Usage** (or **Notifications -> Billing**).
2. Add usage-based budget alerts for **R2**:
   - **Alert 1:** `$1` monthly estimate (early warning that free-tier limits are approaching).
   - **Alert 2:** `$5` monthly estimate (action threshold — disable uploads immediately by setting `GASTROGIT_MEDIA_ENABLED=false` in Render if unexpected traffic occurs).

---

## 6. Configure Render Environment Variables & Roll Out

[`render.yaml`](../../render.yaml) ships with `GASTROGIT_MEDIA_ENABLED: "false"` as a safe default so the backend deploys cleanly before secrets are populated.

In **Render Dashboard -> `gastrogit-backend` -> Environment**, configure:

| Environment Variable | Value |
| --- | --- |
| `GASTROGIT_MEDIA_S3_ENDPOINT` | `https://<account-id>.r2.cloudflarestorage.com` |
| `GASTROGIT_MEDIA_S3_REGION` | `auto` |
| `GASTROGIT_MEDIA_S3_BUCKET` | `gastrogit-media-prod` |
| `GASTROGIT_MEDIA_S3_ACCESS_KEY` | `<R2 API Token Access Key ID>` |
| `GASTROGIT_MEDIA_S3_SECRET_KEY` | `<R2 API Token Secret Access Key>` |
| `GASTROGIT_MEDIA_S3_PATH_STYLE` | `true` |
| `GASTROGIT_MEDIA_MAX_TOTAL_BYTES` | `8589934592` *(8 GB safety cap)* |
| `GASTROGIT_MEDIA_MAX_USER_BYTES` | `52428800` *(50 MB per user)* |
| `GASTROGIT_MEDIA_ENABLED` | Flip `"false"` -> **`"true"`** after all secrets above are saved |

Trigger a manual deploy in Render (since `autoDeploy: false`) and verify:

1. `GET https://<your-render-service>.onrender.com/actuator/health/readiness` returns `200 UP`.
2. `GET https://<your-render-service>.onrender.com/api/v1/meta/client-policy` returns `"mediaEnabled": true`.
3. Upload a small WebP via `POST /api/v1/media/uploads`, `PUT` the exact bytes directly to `uploadUrl` with `Content-Type` and `Content-Length`, and call `POST /api/v1/media/{mediaId}/confirm`.
4. Confirm the object appears in Cloudflare R2 under `recipes/<userId>/<mediaId>.webp` or `avatars/<userId>/<mediaId>.webp`, and that `GET` on the returned signed `url` downloads the exact bytes.

---

## 7. How the Architecture Works Under the Hood

- **Direct-to-R2 transfers:** Image bytes never pass through Render (512 MB RAM). Spring Boot only mints 5-minute SigV4 pre-signed `PUT` URLs and verifies `HEAD` + first 12 magic bytes on `/confirm`.
- **AWS SDK v2 R2 compatibility:** `S3Client` sets `RequestChecksumCalculation.WHEN_REQUIRED` and `ResponseChecksumValidation.WHEN_REQUIRED`, while `S3Presigner` sets `checksumValidationEnabled(false)` and `chunkedEncodingEnabled(false)` (both with path-style access enabled) so pre-signed browser `PUT`s work cleanly with R2, RustFS, and LocalStack.
- **Time-bucketed signed GET caching:** Download URLs are quantized to the start of the current UTC hour with a 2-hour expiration (`ResponseCacheControl: public, max-age=3600` or `private, max-age=3600`), giving every request within the same hour the exact same URL (minimum 60-minute validity) to maximize browser caching and minimize Class B reads.
- **Transactional deletion outbox:** Avatar replacements, invalid uploads, abandoned `PENDING` uploads, unreferenced recipe photos (after a 24-hour grace period), moderation takedowns, and account deletions write object keys into `media_deletion_outbox`, drained asynchronously after commit and on a periodic schedule (plus startup after Render spin-down).
