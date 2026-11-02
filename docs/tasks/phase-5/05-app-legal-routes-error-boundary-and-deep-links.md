# Task 05 — App Public Legal & Web Account-Deletion Routes (`/privacy`, `/terms`, `/account-deletion`), Crash Boundary & Deep Links

- **Phase:** Phase 5 — MVP Hardening & Release
- **Area:** `app/lib/features/legal`, `app/lib/core/{errors,logging,routing}`, `app/web/.well-known`, `app/android`, `app/ios`
- **Decision Record:** [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)
- **Depends On:** [Task 04](04-app-ugc-moderation-gdpr-export-and-version-gate.md)
- **Suggested Branch:** `feat/app-legal-crash-and-deeplinks`

---

## 1. Objective

Fulfil the App Store, Google Play Store, and production resilience requirements from `PROJECT_PLAN.md` §5 & §8 and [ADR-018 §6](../../decisions/018-flutter-app-shell-architecture.md) / [ADR-020 §§2, 4](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md):

1. **Standalone Public Legal & Account-Deletion Routes (`/privacy`, `/terms`, `/account-deletion`):**
   - Replace the minimal placeholder policy dialogs in `SettingsScreen` and `WelcomeScreen` with dedicated, deep-linkable, bilingual (`en`/`es`) screens reachable by anyone without signing in:
     - `/privacy` (`PrivacyPolicyScreen`): details data collected (handle, display name, recipes/commits, session cookies/tokens), zero third-party ad/tracking SDKs, GDPR rights (export & deletion), and contact info.
     - `/terms` (`TermsOfServiceScreen`): details acceptable kitchen conduct, UGC moderation & reporting policy (24-hour review commitment per Apple 1.2), and recipe provenance/fork attribution rules.
     - `/account-deletion` (`PublicAccountDeletionInfoScreen`): satisfies **Google Play's external web account-deletion link requirement** (`PROJECT_PLAN.md` §8). Explains step-by-step how to delete an account, what data is permanently erased vs. anonymised in surviving forks ([ADR-014 §2.5](../../decisions/014-identity-auth-and-account-deletion.md)), and provides a one-tap CTA that goes directly to `/settings/delete-account` (if signed in) or `/sign-in?from=%2Fsettings%2Fdelete-account` (if guest).
2. **Privacy-Safe Global Error & Crash Boundary (`CrashReporter` & `AppErrorBoundary`):**
   - Wire `FlutterError.onError`, `PlatformDispatcher.instance.onError`, and `ErrorWidget.builder` in `main.dart` / `app.dart` into a pluggable, zero-PII `CrashReporter` interface (`InMemoryCrashReporter` + structured logger with token redaction) and an editorial fallback widget (`GgFatalErrorFallback`) so uncaught widget build errors never show a raw red/grey Flutter crash screen in production.
3. **Platform Deep Links (`assetlinks.json`, `apple-app-site-association`, Android & iOS Manifests):**
   - Provide the `.well-known` association files under `app/web/.well-known/` and platform intent-filter / associated-domains configuration on Android and iOS ([ADR-018 §6](../../decisions/018-flutter-app-shell-architecture.md)).

---

## 2. Constraints

1. **Reserved Handle Alignment ([ADR-014](../../decisions/014-identity-auth-and-account-deletion.md)):**
   - In `GoRouter`, `/privacy`, `/terms`, and `/account-deletion` must be registered as top-level static routes before `/:owner/:slug` so they never collide with chef handles. Also add `"privacy"`, `"terms"`, `"account-deletion"` to `UserHandle` reserved handles in backend/frontend if not already guarded, or ensure static routes take precedence in `GoRouter`.
2. **Zero Third-Party Tracking SDKs (`PROJECT_PLAN.md` §8):**
   - `CrashReporter` uses only Dart/Flutter standard libraries and `logging` (`RedactingLogHandler`), redacting any JWTs or tokens before recording an error report.

---

## 3. Files to Create / Modify

```text
app/
├── lib/
│   ├── main.dart                                                     (MODIFY - wire AppErrorBoundary & CrashReporter)
│   ├── core/
│   │   ├── errors/
│   │   │   ├── app_error_boundary.dart                               (CREATE)
│   │   │   └── crash_reporter.dart                                   (CREATE)
│   │   ├── l10n/arb/app_{en,es}.arb                                  (MODIFY)
│   │   └── routing/
│   │       ├── app_router.dart                                       (MODIFY - add /privacy, /terms, /account-deletion)
│   │       └── app_routes.dart                                       (MODIFY)
│   └── features/
│       ├── auth/presentation/welcome_screen.dart                     (MODIFY - link to /privacy & /terms)
│       ├── settings/presentation/settings_screen.dart                (MODIFY - navigate to /privacy, /terms, /account-deletion)
│       └── legal/presentation/
│           ├── privacy_policy_screen.dart                            (CREATE)
│           ├── public_account_deletion_info_screen.dart              (CREATE)
│           └── terms_of_service_screen.dart                          (CREATE)
├── web/
│   └── .well-known/
│       ├── apple-app-site-association                                (CREATE)
│       └── assetlinks.json                                           (CREATE)
├── android/app/src/main/AndroidManifest.xml                          (MODIFY - add App Links intent-filter)
├── ios/Runner/Runner.entitlements                                    (CREATE - Associated Domains)
├── widgetbook/lib/features/legal/
│   └── legal_use_cases.dart                                          (CREATE)
└── test/
    ├── core/errors/
    │   └── crash_reporter_test.dart                                  (CREATE)
    ├── features/legal/
    │   └── legal_screens_test.dart                                   (CREATE)
    └── goldens/features/legal/
        └── legal_screens_golden_test.dart                            (CREATE)
```

---

## 4. Detailed Specifications

### 4.1 `CrashReporter` & `AppErrorBoundary` (`lib/core/errors/`)

1. **`CrashReporter` (abstract interface):**
   - `Future<void> recordError(Object error, StackTrace stackTrace, {String? context, bool fatal = false});`
   - **`LoggingCrashReporter`** (default implementation):
     - Redacts sensitive tokens (`Bearer ...`, `rtk_...`, `gastrogit_refresh_token=...`) from `error.toString()` and `stackTrace.toString()`.
     - Logs via `Logger('GastroGit.CrashReporter')` at `Level.SEVERE` and stores the last `50` sanitised `CrashReportEntry` items in a bounded ring buffer (`recentReports`) for diagnostics/testing.
2. **`AppErrorBoundary`:**
   - Configures `FlutterError.onError`, `PlatformDispatcher.instance.onError`, and `ErrorWidget.builder` (rendering a themed `GgCard` with `GgIllustration(type: error)` and `context.l10n.errorGeneric` instead of Flutter's red debug screen).

---

### 4.2 Public Legal & Account Deletion Screens (`lib/features/legal/presentation/`)

1. **`PrivacyPolicyScreen` (`/privacy`):**
   - Editorial layout (`MaxWidthBox(maxWidth: 720)`) with structured sections in `en` and `es`:
     - *1. Data We Collect* (Account handle, optional display name, recipes, commits, branches).
     - *2. Authentication & Cookies* (Short-lived access token in memory; rotating refresh token in Keychain/Keystore on mobile or `HttpOnly; SameSite=Strict` cookie on web).
     - *3. Zero Tracking or Ad Networks* (No third-party analytics, ad SDKs, or cross-app tracking).
     - *4. Your Rights: Export & Deletion* (Direct links to `/settings` data export and `/account-deletion`).
2. **`TermsOfServiceScreen` (`/terms`):**
   - Structured sections in `en` and `es`:
     - *1. Kitchen Community Guidelines & Zero Tolerance for Abuse* (No spam, harassment, unlawful or infringing content).
     - *2. Content Reporting & Blocking (UGC Policy)* (How to report recipes or block chefs; reports reviewed within 24 hours).
     - *3. Recipe Versioning & Attribution* (Public recipes may be inspected and adapted with attribution preserved).
3. **`PublicAccountDeletionInfoScreen` (`/account-deletion`):**
   - Accessible to both anonymous visitors (e.g. from Google Play Store's Data Safety *Delete account URL*) and signed-in chefs:
     - Explains the two ways to delete your account (in-app via `Profile → Settings → Delete account`, or directly on the web via the button below).
     - Lists **What is permanently deleted immediately**: user profile (`@handle`, display name), all refresh tokens & active sessions, all owned recipes (public and private), their branches, and commits belonging exclusively to those recipes.
     - Lists **What is anonymised for lineage integrity**: if another chef forked your public recipe (Phase 6+), commits already part of their fork's Merkle DAG remain intact with `author` set to `null` (*"deleted-chef"*) so their recipe history is not corrupted ([ADR-014 §2.5](../../decisions/014-identity-auth-and-account-deletion.md)).
     - Primary CTA button:
       - When `AuthAuthenticated`: **Proceed to Delete Account** → navigates to `/settings/delete-account`.
       - When `AuthGuest`: **Sign in to Delete Your Account** → navigates to `/sign-in?from=%2Fsettings%2Fdelete-account`.

---

### 4.3 Deep Link Manifests (`web/.well-known/`, `AndroidManifest.xml`, `Runner.entitlements`)

- `app/web/.well-known/assetlinks.json`: template Android Digital Asset Links manifest for `com.gastrogit.app`.
- `app/web/.well-known/apple-app-site-association`: template iOS Universal Links manifest matching paths `["/explore", "/*/*", "/*/*/tree/*", "/*/*/commits/*", "/*/*/history", "/privacy", "/terms", "/account-deletion"]`.
- `app/android/app/src/main/AndroidManifest.xml`: add `android:autoVerify="true"` `<intent-filter>` for `https` deep links (`${GASTROGIT_DEEPLINK_HOST}` / `gastrogit.app`).

---

## 5. Required Test Scenarios

1. **`crash_reporter_test.dart`:**
   - Recording an exception containing `"Bearer eyJhbGciOi..."` redacts the JWT in the stored `CrashReportEntry` and log output.
   - `AppErrorBoundary` renders the themed fallback card when a child widget throws during `build`.
2. **`legal_screens_test.dart`:**
   - Navigating to `/privacy`, `/terms`, and `/account-deletion` as an unauthenticated guest renders each screen without redirecting to `/welcome` or `/sign-in`.
   - On `/account-deletion`:
     - Guest tapping primary CTA navigates to `/sign-in?from=%2Fsettings%2Fdelete-account`.
     - Authenticated user tapping primary CTA navigates to `/settings/delete-account`.
3. **`legal_screens_golden_test.dart`:**
   - Golden tests for `PrivacyPolicyScreen`, `TermsOfServiceScreen`, and `PublicAccountDeletionInfoScreen` (guest + authenticated) in light and dark modes.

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

- [ ] `/privacy`, `/terms`, and `/account-deletion` work as public deep links in both `en` and `es`.
- [ ] All unit, widget, architecture, and golden tests pass.
