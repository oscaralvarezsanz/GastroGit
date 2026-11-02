# Task 04 — App UGC Moderation (Report Recipe & Block Chef), GDPR Data Export & Minimum-Version Gate

- **Phase:** Phase 5 — MVP Hardening & Release
- **Area:** `app/packages/gastrogit_api`, `app/lib/features/{moderation,settings,recipes,profile}`, `app/lib/core/version`
- **Decision Record:** [ADR-017](../../decisions/017-brand-identity-and-design-system.md)–[ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)
- **Depends On:** [Task 01](01-ugc-moderation-gdpr-export-and-client-policy.md)
- **Suggested Branch:** `feat/app-ugc-export-and-version-gate`

---

## 1. Objective

Implement the Flutter frontend counterparts of the Phase 5 API additions ([ADR-020 §§3–5](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)):

1. **Regenerate `gastrogit_api` client:** Sync the Dart Dio OpenAPI client with the new `api/openapi.yaml` endpoints (`getClientPolicy`, `createContentReport`, `listBlockedUsers`, `blockUser`, `unblockUser`, `exportMyData`).
2. **Minimum-Supported App Version Gate (`ClientPolicyController` & `ForceUpdateScreen`):**
   - Compare the running app version (`AppEnvironment.appVersion`, default `"1.0.0"`, configurable via `--dart-define=APP_VERSION=...`) against `minSupportedAppVersion` from `GET /api/v1/meta/client-policy`.
   - When `currentVersion < minSupportedAppVersion`, display a non-dismissible, accessible `ForceUpdateScreen`. Fail open on network/offline errors so offline browsing is never blocked.
3. **UGC Moderation Flows (Apple 1.2 & Play UGC):**
   - **Report Recipe (`ReportRecipeSheet`):** Accessible from the `RecipeDetailScreen` actions menu for non-owned public recipes; lets an authenticated chef (or prompts a guest via `showRequireAuthSheet`) select a `ReportReasonView` (`spam`, `inappropriate`, `copyright`, `other`) with optional/required details and submit to `POST /api/v1/reports`.
   - **Block / Unblock Chef:** Accessible from `PublicChefProfileScreen` (`Block @handle` confirmation dialog → calls `PUT /api/v1/users/me/blocks/{handle}`, invalidates `ExploreController`, and shows blocked state) and manageable in `BlockedChefsScreen` (`/settings/blocked-users`, reachable from `SettingsScreen`).
4. **GDPR Personal Data Export (`DataExportSheet` / `SettingsScreen`):**
   - Add **Export my data (JSON)** in `SettingsScreen` (under the Account section when authenticated), fetching `GET /api/v1/users/me/export` and presenting a formatted preview sheet/dialog with one-tap **Copy JSON to clipboard**.

---

## 2. Constraints

1. **Strict Import Hygiene (`test/architecture/import_rules_test.dart`):**
   - Only `lib/core/network/` and `lib/features/*/data/` may import `package:gastrogit_api`.
   - `features/<a>` must never import `features/<b>/data`. Shared moderation repositories live in `lib/features/moderation/data/moderation_repository.dart` and are accessed by other features only through Riverpod domain/presentation providers (`lib/features/moderation/domain/` or `presentation/`).
2. **Bilingual Localisation (`en` & `es`) & Parity:**
   - Every new string must be added to both `app_en.arb` and `app_es.arb` (`test/core/l10n/arb_parity_test.dart`).
3. **Visual & Accessibility Standards ([ADR-017](../../decisions/017-brand-identity-and-design-system.md)):**
   - All new screens and sheets must survive `200 %` text scaling, pass WCAG AA contrast in light and dark modes, and have Widgetbook use cases and golden tests.

---

## 3. Files to Create / Modify

```text
app/
├── packages/gastrogit_api/                                           (REGENERATE)
├── lib/
│   ├── core/
│   │   ├── config/app_environment.dart                               (MODIFY - add appVersion)
│   │   ├── l10n/arb/app_{en,es}.arb                                  (MODIFY)
│   │   └── routing/
│   │       ├── app_router.dart                                       (MODIFY)
│   │       └── app_routes.dart                                       (MODIFY - add blockedUsers, forceUpdate)
│   └── features/
│       ├── moderation/
│       │   ├── domain/
│       │   │   ├── client_policy_model.dart                          (CREATE)
│       │   │   ├── report_reason_view.dart                           (CREATE)
│       │   │   └── semver_comparator.dart                            (CREATE)
│       │   ├── data/
│       │   │   └── moderation_repository.dart                        (CREATE)
│       │   └── presentation/
│       │       ├── blocked_chefs_controller.dart                     (CREATE)
│       │       ├── blocked_chefs_screen.dart                         (CREATE)
│       │       ├── client_policy_controller.dart                     (CREATE)
│       │       ├── force_update_screen.dart                          (CREATE)
│       │       └── report_recipe_sheet.dart                          (CREATE)
│       ├── recipes/presentation/
│       │   └── recipe_detail_screen.dart                             (MODIFY - add Report recipe action)
│       ├── profile/presentation/
│       │   └── public_chef_profile_screen.dart                       (MODIFY - add Block/Unblock action)
│       └── settings/presentation/
│           ├── data_export_sheet.dart                                (CREATE)
│           └── settings_screen.dart                                  (MODIFY - add Blocked chefs & Export data)
├── widgetbook/lib/features/moderation/
│   └── moderation_use_cases.dart                                     (CREATE)
└── test/
    ├── features/moderation/
    │   ├── domain/semver_comparator_test.dart                        (CREATE)
    │   ├── data/moderation_repository_test.dart                      (CREATE)
    │   └── presentation/
    │       ├── blocked_chefs_screen_test.dart                        (CREATE)
    │       ├── force_update_screen_test.dart                         (CREATE)
    │       └── report_recipe_sheet_test.dart                         (CREATE)
    └── goldens/features/moderation/
        └── moderation_screens_golden_test.dart                       (CREATE)
```

---

## 4. Detailed Specifications

### 4.1 Semantic Version Comparator & `ClientPolicyController`

1. **`SemverComparator.isLowerThan(String current, String minimum)`:**
   - Strips optional leading `v` and build metadata `+...` (e.g. `"0.0.1+1"` → `"0.0.1"`).
   - Compares `(major, minor, patch)` integers lexicographically. Returns `false` if either string is malformed (fail-safe).
2. **`ClientPolicyController` (`@Riverpod(keepAlive: true)`):**
   - Calls `ModerationRepository.getClientPolicy()` on startup.
   - Exposes `ClientCompatibilityState` (`compatible`, `updateRequired(minVersion, latestVersion)`).
   - If the network call fails (offline/timeout), resolves to `compatible` so cached offline recipes remain accessible.
3. **`ForceUpdateScreen`:**
   - Displays Fork Graph symbol, `GgIllustration` (`error` or `welcome`), headline (*"Time to upgrade your kitchen tools"* / *"Es hora de actualizar tus utensilios"*), body explaining that `v<current>` is older than minimum required `v<minVersion>`, and a primary `GgButton` (*"Retry check"*).

---

### 4.2 `ReportRecipeSheet` & `BlockedChefsScreen`

1. **`ReportRecipeSheet` (`showReportRecipeSheet`):**
   - Header showing target `RecipeAddress(owner: ownerHandle, slug: recipeSlug)`.
   - Radio list of `ReportReasonView`:
     - `spam` (*"Spam or misleading"*)
     - `inappropriate` (*"Inappropriate or offensive content"*)
     - `copyright` (*"Copyright or uncredited copy"*)
     - `other` (*"Other reason"*)
   - `GgTextField` (`maxLines: 3`, `maxLength: 500`) for details (required when `other` is selected).
   - Submit button calls `ModerationRepository.reportRecipe(...)`, closes the sheet on `201`, and shows a confirmation `GgSnackbar`.
2. **`BlockedChefsScreen` (`/settings/blocked-users`):**
   - Lists blocked chefs (`ChefChip` + *Unblock* `GgButton(variant: secondary)`).
   - Empty state (`GgEmptyState`) when no chefs are blocked (*"You haven't blocked any chefs."*).
   - Tapping *Unblock* calls `DELETE /api/v1/users/me/blocks/{handle}`, removes the user from the list, and invalidates `exploreControllerProvider`.

---

### 4.3 GDPR Data Export (`DataExportSheet` in `SettingsScreen`)

- In `SettingsScreen`, inside the authenticated Account card (above *Delete account*), add a row **Export my data (JSON)** (`Icons.download_outlined`).
- Tapping it opens `DataExportSheet`, which fetches `ModerationRepository.exportMyData()`, displays a summary (export timestamp, recipe count, commit count) plus a monospace scrollable JSON preview and a primary **Copy JSON** button (`Clipboard.setData`) with a confirmation snackbar.

---

## 5. Required Test Scenarios

1. **`semver_comparator_test.dart`:**
   - `"0.0.1+1"` vs `"0.0.1"` → `isLowerThan == false`.
   - `"0.9.9"` vs `"1.0.0"` → `isLowerThan == true`.
   - `"1.2.0"` vs `"1.1.9"` → `isLowerThan == false`.
2. **`report_recipe_sheet_test.dart`:**
   - Selecting `other` disables submit until non-blank details are typed.
   - Submitting calls `reportRecipe` and shows confirmation snackbar.
3. **`blocked_chefs_screen_test.dart`:**
   - Renders blocked handles and unblocks on tap; renders empty state when list is empty.
4. **`force_update_screen_test.dart`:**
   - Displays current and required version numbers and triggers re-check on button tap.
5. **`moderation_screens_golden_test.dart`:**
   - Golden snapshots for `ForceUpdateScreen`, `ReportRecipeSheet`, `BlockedChefsScreen` (populated + empty), and `DataExportSheet` in light and dark themes.

---

## 6. Verification Checklist

```powershell
cd app
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
```

- [ ] Generated `packages/gastrogit_api` is committed and up to date.
- [ ] `import_rules_test.dart` and `arb_parity_test.dart` pass.
- [ ] All unit, widget, and golden tests pass with zero warnings.
