# GastroGit — Store Compliance & Privacy Packet

This document maps every Apple App Store and Google Play compliance requirement (`PROJECT_PLAN.md` §8, ADR-020) to its concrete implementation in the repository.

## 1. Compliance Checklist

| Requirement | Implementation |
| --- | --- |
| **Apple 5.1.1(v) In-App Account Deletion** | `SettingsScreen` -> `/settings/delete-account` (`DeleteAccountScreen`) -> `DELETE /api/v1/users/me` |
| **Google Play External Web Account-Deletion URL** | Public route `/account-deletion` (`PublicAccountDeletionInfoScreen`) |
| **Apple 1.2 / Play UGC Reporting** | Recipes: `RecipeDetailScreen` overflow menu -> `ReportRecipeSheet` -> `POST /api/v1/reports` (`targetType: RECIPE`). Profiles/avatars: backend `POST /api/v1/reports` supports `targetType: USER_PROFILE` (without `recipeSlug`); the Flutter `PublicChefProfileScreen` "Report chef" action is scheduled for the Flutter media rollout prior to store submission |
| **Apple 1.2 / Play User Blocking** | `PublicChefProfileScreen` (`Block @handle`) + `SettingsScreen` -> `/settings/blocked-users` (`BlockedChefsScreen`) -> `PUT/DELETE/GET /api/v1/users/me/blocks` + SQL filtering in `PostgresRecipeSearchRepository` |
| **Optional User-Uploaded Photos & Avatars** | Backend live (gated behind `GASTROGIT_MEDIA_ENABLED`): direct pre-signed uploads to private Cloudflare R2 (`POST /api/v1/media/uploads`, `POST /api/v1/media/{mediaId}/confirm`, `PUT/DELETE /api/v1/users/me/avatar`), encrypted in transit, purged via `media_deletion_outbox` on replacement, removal, moderation takedown, or account deletion. Flutter photo pickers and client-side EXIF/GPS-stripping upload pipeline are scheduled for the Flutter media rollout prior to store submission |
| **GDPR Personal Data Export** | `SettingsScreen` -> `DataExportSheet` -> `GET /api/v1/users/me/export` (includes `media` manifest with signed download URLs) |
| **Public Privacy Policy & Terms** | `/privacy` (`PrivacyPolicyScreen`) and `/terms` (`TermsOfServiceScreen`) |
| **No Third-Party Tracking / Zero ATT Prompt** | Self-contained `LoggingCrashReporter` with JWT/cookie redaction; zero ad/analytics SDKs |

## 2. Apple App Privacy Nutritional Label Matrix

- **Data Linked to You:**
  - **Contact Info:** Email Address (Optional, used solely for account management; never used for tracking or marketing).
  - **Identifiers:** User ID (UUID), Handle.
  - **User Content:** Recipes, branches, commit messages, content reports, and (once the Flutter media rollout is enabled) optional user-uploaded photos — recipe cover/step photos and chef profile avatars. Backend storage uses a private object bucket encrypted in transit with deletion on account deletion; client-side EXIF/GPS stripping is part of the scheduled Flutter media rollout prior to store submission.
- **Data Not Collected:** Location, Financial Info, Health & Fitness, Browsing History, Search History, Usage Data for Advertising, Diagnostics sent to third parties.
- **Tracking:** **No** (no third-party advertising or cross-app tracking SDKs).

## 3. Google Play Data Safety Form Answers

- **Does your app collect or share any of the required user data types?** Yes (Account info, user-generated recipes, and optional user-uploaded photos — recipe photos & profile pictures).
- **Are user-uploaded photos optional and stripped of EXIF/GPS metadata?** Yes (intended store declaration once the Flutter media rollout ships; users can use the app without uploading photos, and the planned client-side upload pipeline will resize, re-encode, and strip EXIF/GPS metadata before upload — backend R2 infrastructure is implemented on this branch, while the Flutter pickers and compression/EXIF-stripping pipeline land in the Flutter media rollout prior to store submission).
- **Is all of the user data collected by your app encrypted in transit?** Yes (HTTPS/TLS in production for both API traffic and direct Cloudflare R2 pre-signed transfers).
- **Do you provide a way for users to request that their data is deleted?** Yes (in-app at `/settings/delete-account` and on the web at `/account-deletion`). Account deletion immediately deletes user metadata and queues all user-uploaded photos in `media_deletion_outbox` for hard deletion from object storage.
- **Data shared with third parties:** None.

## 4. App Review Notes & Demo Account

When submitting to App Review / Play Review, provide the seeded demo credentials:
- **Handle:** `oscar`
- **Password:** `CarbonaraSecret123!`
- **Pre-seeded content:** `oscar/carbonara-clasica` (with `main` branch and multiple commits) and `oscar/cacio-e-pepe`.
- **Notes for reviewers:** Users can browse public recipes without signing in, or sign in with the demo account to create recipes, commit changes, create branches, report public recipes (and chef profiles/avatars once the Flutter media rollout ships), block chefs, export their GDPR JSON archive, or test account deletion (please register a fresh account if testing permanent deletion).

## 5. SQL Moderation Takedown Runbook

In Milestone 1, moderation reports (`target_type IN ('RECIPE', 'USER_PROFILE')`) are reviewed directly in PostgreSQL. To inspect open reports:

```sql
SELECT id, target_type, target_owner_handle, target_recipe_slug, reason, details, created_at
FROM content_reports
WHERE status = 'OPEN'
ORDER BY created_at ASC;
```

To take down an abusive recipe photo or chef avatar atomically (replace `<media-uuid>` and optionally `<report-uuid>`):

```sql
BEGIN;

-- 1. Mark the media asset DELETED and capture its object_key
WITH target AS (
    UPDATE media_assets
    SET status = 'DELETED'
    WHERE id = '<media-uuid>'::uuid
      AND status <> 'DELETED'
    RETURNING id, object_key
),
-- 2. Clear any chef profile avatar pointer referencing this asset
cleared_avatar AS (
    UPDATE users
    SET avatar_media_id = NULL
    WHERE avatar_media_id IN (SELECT id FROM target)
)
-- 3. Enqueue the object for hard deletion from Cloudflare R2
INSERT INTO media_deletion_outbox (id, object_key, reason, attempts, next_attempt_at, created_at)
SELECT gen_random_uuid(), object_key, 'MODERATION_TAKEDOWN', 0, NOW(), NOW()
FROM target;

-- 4. Optional: mark the triggering content report resolved
UPDATE content_reports
SET status = 'RESOLVED'
WHERE id = '<report-uuid>'::uuid;

COMMIT;
```

**What happens next:**
- Immediately after `COMMIT`, API reads resolve the deleted `mediaId` to `url: null` and `expiresAt: null` (clean placeholder rendering; surviving commits/forks keep valid snapshots without HTTP errors).
- `MediaCleanupScheduler` drains `media_deletion_outbox` automatically on its 30-second schedule (and on startup) and permanently deletes the object from Cloudflare R2. Verify completion with:

```sql
SELECT id, object_key, reason, attempts, next_attempt_at, last_error
FROM media_deletion_outbox
WHERE reason = 'MODERATION_TAKEDOWN';
```
