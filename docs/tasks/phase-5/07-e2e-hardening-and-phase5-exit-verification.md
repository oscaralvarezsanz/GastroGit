# Task 07 — End-to-End Hardening Journeys, A11y/Performance Verification & Phase 5 Exit Gate

- **Phase:** Phase 5 — MVP Hardening & Release
- **Area:** Cross-cutting quality (`backend/src/test`, `app/test/accessibility`, `app/test/integration_smoke`, `PROJECT_PLAN.md`)
- **Decision Record:** [ADR-017](../../decisions/017-brand-identity-and-design-system.md)–[ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)
- **Depends On:** [Task 01](01-ugc-moderation-gdpr-export-and-client-policy.md)–[Task 06](06-containers-ci-release-workflows-and-store-docs.md)
- **Suggested Branch:** `feat/phase5-exit-verification`

---

## 1. Objective

Complete Phase 5 and close the GastroGit MVP (`PROJECT_PLAN.md` §5, §6, §8, §9) by:

1. Extending the Flutter **accessibility (`a11y_guidelines_suite_test.dart`), `200 %` dynamic text scaling (`text_scaling_200_test.dart`), keyboard navigation, and reduce-motion test suites** to cover every new Phase 5 screen and sheet (`ForceUpdateScreen`, `ReportRecipeSheet`, `BlockedChefsScreen`, `DataExportSheet`, `PrivacyPolicyScreen`, `TermsOfServiceScreen`, `PublicAccountDeletionInfoScreen`).
2. Writing the comprehensive **Phase 5 End-to-End Hardening Journey Test** (`app/test/integration_smoke/phase5_hardening_journey_test.dart`) exercising version compatibility gating, UGC recipe reporting, chef blocking & feed filtering, GDPR personal data export, rate-limit `429` countdown recovery, and public legal / web account-deletion flows.
3. Updating `PROJECT_PLAN.md` Phase 0–5 checkboxes and `README.md` to reflect the completed MVP and self-contained production commands.

---

## 2. Constraints

1. **Zero Regressions Across Phases 1–5:**
   - Every backend unit, ArchUnit, integration, security audit, OpenTelemetry metric, and 1,000-commit performance benchmark test must pass (`mvn -f backend/pom.xml spotless:check verify`).
   - Every Flutter unit, widget, architecture import rule, ARB parity, accessibility, 200 % text scale, 1,000-commit scroll performance, integration journey, golden, and Widgetbook test must pass (`flutter analyze`, `flutter test`).
2. **200 % Text Scaling & WCAG AA Guidelines Mandatory on All Phase 5 UI:**
   - Every new Phase 5 screen/sheet must pump at `TextScaler.linear(2.0)` on a `375×667` viewport in both `en` and `es` with zero `RenderFlex` overflow errors, and pass tap-target and contrast guidelines in light and dark modes.

---

## 3. Files to Create / Modify

```text
app/test/
├── accessibility/
│   ├── a11y_guidelines_suite_test.dart                               (MODIFY - add all Phase 5 screens/sheets)
│   ├── keyboard_navigation_test.dart                                 (MODIFY - add ReportRecipeSheet & Legal screens)
│   ├── reduce_motion_suite_test.dart                                 (MODIFY - add Phase 5 screens)
│   └── text_scaling_200_test.dart                                    (MODIFY - add all Phase 5 screens/sheets at 2.0x)
└── integration_smoke/
    └── phase5_hardening_journey_test.dart                            (CREATE)

README.md                                                             (MODIFY - add production compose & release docs links)
PROJECT_PLAN.md                                                       (MODIFY - mark Phase 0–5 & §8 checklists complete)
```

---

## 4. Detailed Specifications

### 4.1 End-to-End Hardening Journey (`phase5_hardening_journey_test.dart`)

Exercises the full Phase 5 hardening and compliance flows in a deterministic integration test:
1. **Minimum-Supported Version Gate:**
   - When `ClientPolicy` returns `minSupportedAppVersion: "9.0.0"` against app version `"1.0.0"`, verifies `ForceUpdateScreen` blocks navigation; when policy updates to `"1.0.0"` and user taps *Retry*, app proceeds to `/explore`.
2. **Public Legal & Web Account-Deletion Flow (Guest):**
   - Navigates to `/privacy`, `/terms`, and `/account-deletion` as a guest and verifies localized policy content and the *Sign in to Delete Your Account* CTA.
3. **UGC Recipe Reporting & Chef Blocking (Authenticated):**
   - Signs in as `@mario`, opens `oscar/carbonara-clasica`, opens `ReportRecipeSheet`, selects `inappropriate`, submits report, and verifies confirmation snackbar.
   - Navigates to `/users/oscar` (`PublicChefProfileScreen`), taps *Block @oscar*, confirms dialog, and verifies `@oscar`'s recipes are filtered from `/explore`.
   - Navigates to `/settings/blocked-users` (`BlockedChefsScreen`), unblocks `@oscar`, and verifies `@oscar`'s recipes return to `/explore`.
4. **GDPR Personal Data Export & Account Deletion:**
   - In `/settings`, opens `DataExportSheet` (*Export my data*), verifies JSON export summary and clipboard copy action.
   - Navigates to `/account-deletion` while signed in → taps *Proceed to Delete Account* → lands on `/settings/delete-account`, confirms `@mario`, deletes account, and returns to `/welcome`.

---

## 5. Phase 5 Exit Gate Checklist

Run from the repository root:

```powershell
# 1. Backend full verification (Unit, ArchUnit, Testcontainers IT, SecurityAuditIT, ObservabilityAndMetricsIT, PerformanceBenchmarkIT, Spotless, Error Prone, JaCoCo)
mvn -f backend/pom.xml spotless:check verify

# 2. Frontend API drift check, codegen, analyze, unit/widget/a11y/perf/integration, goldens, and web release build
cd app
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
flutter build web --release --dart-define-from-file=env/prod.json

# 3. Widgetbook catalogue verification
cd widgetbook
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release --base-href /

# 4. Self-contained production stack verification
cd ../..
docker compose -f infra/docker-compose.prod.yml config
```

- [ ] **[ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)** is accepted and indexed in `docs/decisions/README.md`.
- [ ] All backend unit, architecture, security audit, OpenTelemetry metric/trace, and 1,000-commit performance (`p95 < 200 ms`) tests pass.
- [ ] All frontend unit, widget, architecture import, accessibility, `200 %` text scaling, 1,000-commit graph scroll, golden, and Phase 4 + Phase 5 E2E journey tests pass.
- [ ] Store readiness & compliance documentation (`docs/release/`) and self-contained release packaging (`backend/Dockerfile`, `app/Dockerfile`, `infra/docker-compose.prod.yml`, `.github/workflows/release.yml`) are complete.
- [ ] `PROJECT_PLAN.md` Phase 5 & §8 compliance checkboxes are marked complete.
