# Task 10 — Accessibility Audit, CI Pipeline & Phase 3 Exit Verification

- **Phase:** Phase 3 — Brand Identity, Design System & App Shell
- **Area:** Cross-cutting quality, accessibility, CI/CD, multi-platform verification
- **Decision Record:** [ADR-002](../../decisions/002-frontend-stack-flutter.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md)
- **Depends On:** [Task 01](01-brand-assets.md)–[Task 09](09-authentication-flow-and-settings.md)
- **Suggested Branch:** `feat/app-a11y-and-phase3-exit`

---

## 1. Objective

Complete Phase 3 by running a systematic accessibility audit across every component and screen (WCAG AA contrast, 48 dp tap targets, screen-reader semantics, 200 % dynamic type scaling, keyboard focus traversal, reduce-motion), hardening the GitHub Actions CI pipeline, and verifying the complete app shell on **iOS simulator, Android emulator, and Web** against the seeded local backend.

---

## 2. Constraints

1. **Automated accessibility assertions are mandatory:** Every screen and interactive design-system component must pass Flutter's `meetsGuideline` checks in automated widget tests.
2. **200 % text scaling without overflow:** Every screen in Phase 3 (`WelcomeScreen`, `SignInScreen`, `SignUpScreen`, `ExploreShellPlaceholderScreen`, `MyRecipesPlaceholderScreen`, `ProfilePlaceholderScreen`, `SettingsScreen`, `DeleteAccountScreen`, `NotFoundScreen`) must pump at `TextScaler.linear(2.0)` on a compact `375×667` viewport with **zero `RenderFlex` overflow errors**.
3. **CI parity:** Every check that runs locally must be enforced in `.github/workflows/ci.yml`.

---

## 3. Files to Create / Modify

```text
app/
├── test/
│   ├── accessibility/
│   │   ├── a11y_guidelines_suite_test.dart    # runs tap-target, label & contrast guidelines across all screens/components
│   │   ├── text_scaling_200_test.dart         # pumps all screens & domain widgets at 2.0x text scale on 375x667
│   │   ├── keyboard_navigation_test.dart      # Tab / Shift+Tab / Enter / Escape traversal on forms & shell
│   │   └── reduce_motion_suite_test.dart      # verifies zero active animations when disableAnimations: true
│   └── integration_smoke/
│       └── phase3_shell_journey_test.dart     # full guest → sign up → settings (theme/lang) → delete account flow
├── README.md                                  # developer guide: commands, env files, Widgetbook, goldens, OpenAPI regen
└── .github/workflows/ci.yml                   # complete frontend verification pipeline
```

---

## 4. Detailed Specifications

### 4.1 Accessibility Suite (`a11y_guidelines_suite_test.dart`)
For each screen and interactive component (in both light and dark themes):
```dart
final handle = tester.ensureSemantics();
await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
await expectLater(tester, meetsGuideline(textContrastGuideline));
handle.dispose();
```
Specific screen-reader semantics checks:
- `CommitHash('a3f8a80...')` announces `"commit a 3 f 8 a 8 0"` with copy action hint.
- `IngredientRow` announces quantity, unit (spelled out, e.g. `"320 grams"` / `"320 gramos"`), ingredient name, preparation, and `"anchor ingredient"` / `"optional"` flags.
- `StepCard` announces `"Step 1"`, instruction, duration, and temperature.
- `GgIconButton` and `VisibilityBadge` have non-empty semantics labels in both `en` and `es`.

### 4.2 Dynamic Type (`text_scaling_200_test.dart`)
- Pumps each screen and each composite domain widget (Carbonara ingredients, steps, commit nodes with multiple branch pills) inside a `375×667` surface with `MediaQueryData(textScaler: TextScaler.linear(2.0))`.
- Wraps rows that can grow vertically (e.g. `IngredientRow`, `CommitNode` metadata, dialog action buttons) using `Wrap` or adaptive column fallback so no text clips or overflows.

### 4.3 Keyboard & Focus Navigation (`keyboard_navigation_test.dart`)
- On `SignInScreen` and `SignUpScreen`: `Tab` moves focus in visual order (Handle → Display Name → Password → Show/Hide toggle → Submit button); `Enter` in the password field submits the form.
- On `AdaptiveScaffold`: `Tab` reaches navigation destinations and activates with `Enter`/`Space`; `Escape` dismisses open `GgDialog` / `GgBottomSheet`.

### 4.4 CI Pipeline (`.github/workflows/ci.yml`)
Ensure the `app` job in `.github/workflows/ci.yml` executes in order:
1. Checkout + setup Flutter (stable) + setup Java/Node (for OpenAPI generator).
2. **OpenAPI drift check:** run `app/tool/openapi/generate_api.sh` and fail if `git status --porcelain app/packages/gastrogit_api` is non-empty.
3. **Codegen & l10n drift check:** `flutter pub get`, `flutter gen-l10n`, `dart run build_runner build --delete-conflicting-outputs`, and fail if `git status --porcelain app/lib` is non-empty.
4. **Static analysis & formatting:** `dart format --output=none --set-exit-if-changed app/lib app/test` and `flutter analyze`.
5. **Unit, widget & accessibility tests:** `flutter test --exclude-tags golden --coverage`.
6. **Golden tests:** `flutter test --tags golden` (uploads failure diffs on error).
7. **Web release build:** `flutter build web --release --dart-define-from-file=env/prod.json`.
8. **Widgetbook web build (`widgetbook` job):** builds `app/widgetbook` for web and uploads the `widgetbook-web` artifact.

---

## 5. Phase 3 Exit Gate Checklist

Run from the repository root:

```powershell
# 1. Backend up with Carbonara seed data
docker compose -f infra/docker-compose.yml up -d
mvn -f backend/pom.xml spring-boot:run "-Dspring-boot.run.profiles=local"

# 2. Frontend verification
pwsh app/tool/openapi/generate_api.ps1
cd app
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
flutter build web --release --dart-define-from-file=env/prod.json
```

- [ ] **ADR-017 & ADR-018** are accepted and linked in `docs/decisions/README.md` and `PROJECT_PLAN.md`.
- [ ] All unit, widget, architecture, accessibility, and golden tests pass with zero analyzer warnings.
- [ ] **Web (Chrome):** App launches with brand favicon/title, guest browsing works, deep links (`/oscar/carbonara-clasica/commits/<hash>`) resolve, sign-up / sign-in / HttpOnly cookie refresh / sign-out / delete-account work against the local backend, responsive layout switches cleanly across compact/medium/expanded widths.
- [ ] **Android Emulator:** Adaptive icon + Android 12 splash render in light & dark, `10.0.2.2` backend connection works, secure storage session restore survives app restart, back button handling works.
- [ ] **iOS Simulator:** App icon + launch screen render in light & dark, Keychain session restore works, Dynamic Type and swipe-back gestures work.
- [ ] **Widgetbook:** Catalogue builds and showcases every token, foundation component, state component, domain component, layout, and auth screen in light/dark and es/en.
- [ ] GitHub Actions CI is green on the PR.
