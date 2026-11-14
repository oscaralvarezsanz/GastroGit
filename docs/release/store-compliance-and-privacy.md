# GastroGit — Store Compliance & Privacy Packet

This document maps every Apple App Store and Google Play compliance requirement (`PROJECT_PLAN.md` §8, ADR-020) to its concrete implementation in the repository.

## 1. Compliance Checklist

| Requirement | Implementation |
| --- | --- |
| **Apple 5.1.1(v) In-App Account Deletion** | `SettingsScreen` -> `/settings/delete-account` (`DeleteAccountScreen`) -> `DELETE /api/v1/users/me` |
| **Google Play External Web Account-Deletion URL** | Public route `/account-deletion` (`PublicAccountDeletionInfoScreen`) |
| **Apple 1.2 / Play UGC Reporting** | `RecipeDetailScreen` overflow menu -> `ReportRecipeSheet` -> `POST /api/v1/reports` |
| **Apple 1.2 / Play User Blocking** | `PublicChefProfileScreen` (`Block @handle`) + `SettingsScreen` -> `/settings/blocked-users` (`BlockedChefsScreen`) -> `PUT/DELETE/GET /api/v1/users/me/blocks` + SQL filtering in `PostgresRecipeSearchRepository` |
| **GDPR Personal Data Export** | `SettingsScreen` -> `DataExportSheet` -> `GET /api/v1/users/me/export` |
| **Public Privacy Policy & Terms** | `/privacy` (`PrivacyPolicyScreen`) and `/terms` (`TermsOfServiceScreen`) |
| **No Third-Party Tracking / Zero ATT Prompt** | Self-contained `LoggingCrashReporter` with JWT/cookie redaction; zero ad/analytics SDKs |

## 2. Apple App Privacy Nutritional Label Matrix

- **Data Linked to You:**
  - **Contact Info:** Email Address (Optional, used solely for account management; never used for tracking or marketing).
  - **Identifiers:** User ID (UUID), Handle.
  - **User Content:** Recipes, branches, commit messages, and content reports authored by the user.
- **Data Not Collected:** Location, Financial Info, Health & Fitness, Browsing History, Search History, Usage Data for Advertising, Diagnostics sent to third parties.
- **Tracking:** **No** (no third-party advertising or cross-app tracking SDKs).

## 3. Google Play Data Safety Form Answers

- **Does your app collect or share any of the required user data types?** Yes (Account info & User-generated recipes).
- **Is all of the user data collected by your app encrypted in transit?** Yes (HTTPS/TLS in production).
- **Do you provide a way for users to request that their data is deleted?** Yes (in-app at `/settings/delete-account` and on the web at `/account-deletion`).
- **Data shared with third parties:** None.

## 4. App Review Notes & Demo Account

When submitting to App Review / Play Review, provide the seeded demo credentials:
- **Handle:** `oscar`
- **Password:** `CarbonaraSecret123!`
- **Pre-seeded content:** `oscar/carbonara-clasica` (with `main` branch and multiple commits) and `oscar/cacio-e-pepe`.
- **Notes for reviewers:** Users can browse public recipes without signing in, or sign in with the demo account to create recipes, commit changes, create branches, report public recipes, block chefs, export their GDPR JSON archive, or test account deletion (please register a fresh account if testing permanent deletion).
