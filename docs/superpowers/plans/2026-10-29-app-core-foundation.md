# App Core: Structure, Config, Localisation & Failures Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Establish the app foundation in `app/lib/core`, `app/lib/app.dart`, and `app/lib/main.dart` with Riverpod code generation, typed environment configuration, ARB localisation (en/es), persisted user preferences, AppFailure model with localised messages, structured logging, font licenses, and architecture import rules.

**Architecture:** Feature-first modular architecture following ADR-018 and ADR-016. Riverpod provides dependency injection and state management with persistent storage through `SharedPreferences`. All error codes from the backend API map to a sealed `AppFailure` hierarchy with localised messages. Localisation uses Flutter's ARB generation with 100% key and placeholder parity across English and Spanish.

**Tech Stack:** Flutter 3.37 / Dart 3.10, `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`, `freezed`, `freezed_annotation`, `json_annotation`, `json_serializable`, `shared_preferences`, `logging`, `intl`, `flutter_localizations`, `mocktail`.

**Spec:** `docs/tasks/phase-3/03-app-core-config-l10n-failures.md`

## Global Constraints

- Folder layout and import rules conform strictly to ADR-018 §1.
- No user-facing string literals in widgets; all strings resolve via `AppLocalizations`.
- Every localisation key must exist in both `app_en.arb` and `app_es.arb` with identical placeholders.
- Riverpod 2 with `riverpod_annotation` + `riverpod_generator`.
- Freezed + `json_serializable` for immutable models where applicable.
- All generated files (`*.g.dart`, `*.freezed.dart`, `gen/*.dart`) are committed.
- `main.dart` must fail fast with a clear error if `API_BASE_URL` is missing.
- Android emulator locally rewrites `localhost`/`127.0.0.1` in `API_BASE_URL` to `10.0.2.2`.
- Logger prints only in debug mode and redacts sensitive tokens (`Authorization`, `refreshToken`, `password`).

## Review Focus

1. `API_BASE_URL` missing or empty at startup must throw a descriptive `StateError` instead of causing runtime null crashes.
2. Android platform detection with `local` env rewrites `http://localhost:8080` and `http://127.0.0.1:8080` to `http://10.0.2.2:8080` while preserving path and port, but leaves non-Android and remote URLs unchanged.
3. Unrecognized or null error codes in `AppFailure.fromErrorCode` map safely to `UnknownFailure` without throwing exceptions.
4. Setting locale to `null` in `PreferencesController` removes the persisted key so the app returns to device locale resolution.
5. `app_en.arb` and `app_es.arb` key sets and placeholder names must match 1:1, verified by an automated parity test.

---

### Task 1: Dependencies, Build Setup & Configuration Environments

**Files:**
- Modify: `app/pubspec.yaml`
- Modify: `app/analysis_options.yaml`
- Create: `app/build.yaml`
- Create: `app/l10n.yaml`
- Create: `app/env/local.json`
- Create: `app/env/staging.json`
- Create: `app/env/prod.json`
- Create: `app/.vscode/launch.json`
- Modify: `app/README.md`

**Interfaces:**
- Consumes: Flutter SDK dependencies and Pub packages.
- Produces: Configured build runner, l10n compiler, and environment JSON files.

- [ ] **Step 1: Update `app/pubspec.yaml` with required dependencies and dev dependencies**
  Add `flutter_riverpod`, `riverpod_annotation`, `freezed_annotation`, `json_annotation`, `shared_preferences`, `logging`, `intl`, `flutter_localizations` (`sdk: flutter`). Add dev dependencies: `build_runner`, `riverpod_generator`, `freezed`, `json_serializable`, `mocktail`. Under `flutter:`, set `generate: true`.
- [ ] **Step 2: Update `app/analysis_options.yaml`**
  Ensure exclusions include generated files: `**/*.g.dart`, `**/*.freezed.dart`, `lib/core/l10n/gen/**`.
- [ ] **Step 3: Create `app/l10n.yaml` and `app/build.yaml`**
  `l10n.yaml`:
  ```yaml
  arb-dir: lib/core/l10n/arb
  output-dir: lib/core/l10n/gen
  template-arb-file: app_en.arb
  output-localization-file: app_localizations.dart
  synthetic-package: false
  nullable-getter: false
  ```
- [ ] **Step 4: Create environment files in `app/env/`**
  - `local.json`: `{"API_BASE_URL":"http://localhost:8080","ENV_NAME":"local","LOG_LEVEL":"debug"}`
  - `staging.json`: `{"API_BASE_URL":"https://staging-api.gastrogit.com","ENV_NAME":"staging","LOG_LEVEL":"info"}`
  - `prod.json`: `{"API_BASE_URL":"https://api.gastrogit.com","ENV_NAME":"prod","LOG_LEVEL":"warning"}`
- [ ] **Step 5: Create `app/.vscode/launch.json` and document run commands in `app/README.md`**
  Configure VS Code launch configurations for local, staging, and prod with `--dart-define-from-file=env/<env>.json`.
- [ ] **Step 6: Run `flutter pub get`**
  Verify dependencies resolve cleanly.
- [ ] **Step 7: Commit configuration setup**
  `git commit -m "chore(app): configure dependencies, environments and build tools"`

---

### Task 2: Architecture Import Rules Test

**Files:**
- Create: `app/test/architecture/import_rules_test.dart`

**Interfaces:**
- Consumes: Files under `app/lib/`.
- Produces: Architecture test verifying layer boundary enforcement.

- [ ] **Step 1: Write the failing architecture test in `app/test/architecture/import_rules_test.dart`**
  Scans all `.dart` files in `app/lib/`:
  - Files under `lib/design_system/` must not import `core/network`, `core/routing`, or `features/`.
  - Files under `lib/features/<featureA>/` must not import `features/<featureB>/data/`.
- [ ] **Step 2: Run test to verify it passes on current codebase**
  Run: `flutter test test/architecture/import_rules_test.dart`
  Expected: PASS (current `design_system` doesn't violate rules; zero `features/` exist yet).
- [ ] **Step 3: Commit architecture test**
  `git commit -m "test(app): add architecture layer import rules test"`

---

### Task 3: Localisation (ARB Parity, Ext, and Compilation)

**Files:**
- Create: `app/lib/core/l10n/arb/app_en.arb`
- Create: `app/lib/core/l10n/arb/app_es.arb`
- Create: `app/lib/core/l10n/l10n_ext.dart`
- Create: `app/test/core/l10n/arb_parity_test.dart`
- Generate: `app/lib/core/l10n/gen/app_localizations.dart` and language files.

**Interfaces:**
- Consumes: `app_en.arb`, `app_es.arb`.
- Produces: `AppLocalizations` class and `BuildContext.l10n` extension.

- [ ] **Step 1: Write `arb_parity_test.dart`**
  Reads `app_en.arb` and `app_es.arb` as JSON. Asserts keys are identical. Asserts placeholders defined inside messages or metadata match for each key.
- [ ] **Step 2: Run test to verify failure (files not created yet)**
  Run: `flutter test test/core/l10n/arb_parity_test.dart`
  Expected: FAIL (files missing).
- [ ] **Step 3: Create `app_en.arb` and `app_es.arb` with full key set**
  Include all keys:
  - `app*`: `appName`, `appTagline`
  - `nav*`: `navExplore`, `navMyRecipes`, `navProfile`
  - `action*`: `actionRetry`, `actionCancel`, `actionContinue`, `actionSave`, `actionDelete`, `actionCopy`, `actionCopied`, `actionSignIn`, `actionSignUp`, `actionSignOut`, `actionBrowseAsGuest`
  - `error*`: `errorValidation`, `errorUnauthenticated`, `errorTokenCompromised`, `errorForbidden`, `errorNotFound`, `errorNonFastForward`, `errorConflict`, `errorRateLimited` (placeholder `{seconds}`), `errorNetwork`, `errorGeneric`
  - `empty*` / `offline*`: `emptyMyRecipes`, `emptySearch`, `offlineBanner`
  - `quantity*` / `unit*`: `unitG`, `unitKg`, `unitMg`, `unitMl`, `unitCl`, `unitDl`, `unitL`, `unitTsp`, `unitTbsp`, `unitCup`, `unitTimes`, `unitPiece`, `unitClove`, `unitSlice`, `unitPinch`, `unitToTaste`
- [ ] **Step 4: Generate code using `flutter gen-l10n`**
  Run: `flutter gen-l10n`
  Verify generated files in `app/lib/core/l10n/gen/`.
- [ ] **Step 5: Create `l10n_ext.dart`**
  `extension AppLocalizationsX on BuildContext { AppLocalizations get l10n => AppLocalizations.of(this); }`
- [ ] **Step 6: Run parity test to verify PASS**
  Run: `flutter test test/core/l10n/arb_parity_test.dart`
  Expected: PASS
- [ ] **Step 7: Commit localisation foundation**
  `git commit -m "feat(app): add bilingual arb localisation and parity tests"`

---

### Task 4: Environment Configuration & AppEnvironment Provider

**Files:**
- Create: `app/lib/core/config/app_environment.dart`
- Create: `app/lib/core/config/environment_provider.dart`
- Create: `app/test/core/config/app_environment_test.dart`

**Interfaces:**
- Consumes: `--dart-define` values `API_BASE_URL`, `ENV_NAME`, `LOG_LEVEL`.
- Produces: `AppEnvironment` model, `EnvName` enum, and `environmentProvider`.

- [ ] **Step 1: Write failing test in `app/test/core/config/app_environment_test.dart`**
  Tests:
  - Parses valid inputs (`apiBaseUrl`, `envName: EnvName.local`, `logLevel: Level.FINE`).
  - Throws `StateError` if `API_BASE_URL` is empty.
  - Rewrites `http://localhost:8080` to `http://10.0.2.2:8080` on Android when `envName == EnvName.local`.
  - Does NOT rewrite when platform is not Android or envName is staging/prod.
- [ ] **Step 2: Run test to verify it fails**
  Run: `flutter test test/core/config/app_environment_test.dart`
  Expected: FAIL
- [ ] **Step 3: Implement `AppEnvironment` and `environment_provider.dart`**
  - `enum EnvName { local, staging, prod }`
  - `class AppEnvironment` (freezed or immutable class) with `fromDefines({TargetPlatform? platform, bool isWeb = kIsWeb})`.
  - `@Riverpod(keepAlive: true) AppEnvironment environment(EnvironmentRef ref)`
- [ ] **Step 4: Run build_runner if using freezed/riverpod generator**
  Run: `dart run build_runner build --delete-conflicting-outputs`
- [ ] **Step 5: Run tests to verify PASS**
  Run: `flutter test test/core/config/app_environment_test.dart`
  Expected: PASS
- [ ] **Step 6: Commit environment configuration**
  `git commit -m "feat(app): add typed app environment configuration with android host rewriting"`

---

### Task 5: AppFailure Model & Localised Error Mapping

**Files:**
- Create: `app/lib/core/errors/app_failure.dart`
- Create: `app/lib/core/errors/app_failure_l10n.dart`
- Create: `app/test/core/errors/app_failure_test.dart`

**Interfaces:**
- Consumes: ADR-016 error codes and `AppLocalizations`.
- Produces: Sealed `AppFailure` hierarchy and `AppFailure.message(AppLocalizations)`.

- [ ] **Step 1: Write failing test in `test/core/errors/app_failure_test.dart`**
  Tests:
  - Maps every ADR-016 code: `VALIDATION_ERROR`, `AUTHENTICATION_FAILED`, `TOKEN_COMPROMISED`, `ACCESS_DENIED`, `RESOURCE_NOT_FOUND`, `NON_FAST_FORWARD`, `RESOURCE_CONFLICT`, `RATE_LIMIT_EXCEEDED` to correct `AppFailure` subclass.
  - Unknown code or null maps to `UnknownFailure`.
  - For each failure subclass, `failure.message(l10n)` returns non-empty string in both `en` and `es`.
  - `RateLimitedFailure(Duration(seconds: 42)).message(l10n)` contains `"42"`.
- [ ] **Step 2: Run test to verify failure**
  Run: `flutter test test/core/errors/app_failure_test.dart`
  Expected: FAIL
- [ ] **Step 3: Implement `AppFailure` sealed class and `FieldErrorInfo`**
  Subclasses:
  `ValidationFailure`, `UnauthenticatedFailure`, `TokenCompromisedFailure`, `ForbiddenFailure`, `NotFoundFailure`, `NonFastForwardFailure`, `ConflictFailure`, `RateLimitedFailure`, `NetworkFailure`, `UnknownFailure`.
  Static method `fromErrorCode(String? errorCode, ...)`.
- [ ] **Step 4: Implement `app_failure_l10n.dart` extension**
  Implements `String message(AppLocalizations l10n)` mapping each failure to its `l10n.error*` key.
- [ ] **Step 5: Run test to verify PASS**
  Run: `flutter test test/core/errors/app_failure_test.dart`
  Expected: PASS
- [ ] **Step 6: Commit failure model and error localisation**
  `git commit -m "feat(app): add sealed AppFailure model and localised messages"`

---

### Task 6: Structured Logging & Sensitive Token Redaction

**Files:**
- Create: `app/lib/core/logging/app_logger.dart`
- Create: `app/test/core/logging/app_logger_test.dart`

**Interfaces:**
- Consumes: `package:logging` `Level` and log records.
- Produces: `AppLogger.init(Level level)` and token redaction filter.

- [ ] **Step 1: Write failing test in `test/core/logging/app_logger_test.dart`**
  Tests:
  - Sensitive terms (`Authorization: Bearer xyz`, `refreshToken=abc`, `password: 123456`) are redacted to `[REDACTED]`.
  - Log level configuration filters logs below threshold.
- [ ] **Step 2: Run test to verify failure**
  Run: `flutter test test/core/logging/app_logger_test.dart`
  Expected: FAIL
- [ ] **Step 3: Implement `AppLogger`**
  `AppLogger.init(Level level, {bool isDebug = kDebugMode, void Function(String)? output})`
  Redaction regexes for `Authorization`, `refreshToken`, `password`.
- [ ] **Step 4: Run test to verify PASS**
  Run: `flutter test test/core/logging/app_logger_test.dart`
  Expected: PASS
- [ ] **Step 5: Commit logging setup**
  `git commit -m "feat(app): add structured logging with sensitive token redaction"`

---

### Task 7: User Preferences & Persistence Controller

**Files:**
- Create: `app/lib/core/preferences/app_preferences.dart`
- Create: `app/lib/core/preferences/preferences_controller.dart`
- Create: `app/test/core/preferences/preferences_controller_test.dart`

**Interfaces:**
- Consumes: `SharedPreferences`.
- Produces: `AppPreferences` model and `preferencesControllerProvider`.

- [ ] **Step 1: Write failing test in `test/core/preferences/preferences_controller_test.dart`**
  Using `SharedPreferences.setMockInitialValues({})`:
  - Defaults to `ThemeMode.system` and `localeOverride: null`.
  - Calling `setThemeMode(ThemeMode.dark)` updates state and persists `"dark"` to `pref.themeMode`.
  - Calling `setLocale(Locale('es'))` updates state and persists `"es"` to `pref.locale`.
  - Calling `setLocale(null)` removes `pref.locale` from `SharedPreferences`.
  - Survives re-reading when re-initialized from existing `SharedPreferences`.
- [ ] **Step 2: Run test to verify failure**
  Run: `flutter test test/core/preferences/preferences_controller_test.dart`
  Expected: FAIL
- [ ] **Step 3: Implement `AppPreferences` and `PreferencesController`**
  - `@freezed class AppPreferences` with `ThemeMode themeMode`, `Locale? localeOverride`.
  - `@Riverpod(keepAlive: true) class PreferencesController extends _$PreferencesController`
- [ ] **Step 4: Run build_runner**
  Run: `dart run build_runner build --delete-conflicting-outputs`
- [ ] **Step 5: Run test to verify PASS**
  Run: `flutter test test/core/preferences/preferences_controller_test.dart`
  Expected: PASS
- [ ] **Step 6: Commit preferences controller**
  `git commit -m "feat(app): add persisted user preferences controller for theme and language"`

---

### Task 8: Env Ribbon, Font Licenses, Bootstrap & GastroGitApp

**Files:**
- Create: `app/lib/core/widgets/env_ribbon.dart`
- Create: `app/lib/bootstrap.dart`
- Modify: `app/lib/app.dart` (or create if not present, move from main.dart)
- Modify: `app/lib/main.dart`
- Create: `app/test/app_widget_test.dart`

**Interfaces:**
- Consumes: `AppEnvironment`, `PreferencesController`, `GastroTheme`, `AppLocalizations`.
- Produces: `bootstrap()` entrypoint and reactive `GastroGitApp`.

- [ ] **Step 1: Implement `EnvRibbon` widget**
  Non-prod ribbon displaying "LOCAL" or "STAGING" at corner; transparent/no-op in prod.
- [ ] **Step 2: Implement font license registration and `bootstrap.dart`**
  Registers `assets/fonts/fraunces/OFL.txt`, `assets/fonts/inter/OFL.txt`, `assets/fonts/jetbrains_mono/OFL.txt` via `LicenseRegistry.addLicense`.
  Initializes `SharedPreferences`, `AppEnvironment.fromDefines()`, `AppLogger.init()`.
  Runs app with Riverpod `ProviderScope`.
- [ ] **Step 3: Update `GastroGitApp` in `app/lib/app.dart` and `app/lib/main.dart`**
  - `ConsumerWidget`
  - Watches `preferencesControllerProvider` and `environmentProvider`.
  - Sets `theme: GastroTheme.light()`, `darkTheme: GastroTheme.dark()`, `themeMode` from preferences.
  - Configures `locale`: preferences override, or device locale resolution (`es*` -> `Locale('es')`, default `Locale('en')`).
  - Wraps root with `EnvRibbon`.
- [ ] **Step 4: Write `test/app_widget_test.dart`**
  - Pumping `GastroGitApp` with `Locale('es')` renders Spanish app name/tagline.
  - Toggling preference to `ThemeMode.dark` updates `Theme.of(context).brightness == Brightness.dark`.
  - Non-prod environment displays `EnvRibbon`.
- [ ] **Step 5: Run widget test to verify PASS**
  Run: `flutter test test/app_widget_test.dart`
  Expected: PASS
- [ ] **Step 6: Commit app bootstrap, ribbon and widget integration**
  `git commit -m "feat(app): bootstrap Riverpod app shell with env ribbon and dynamic preferences"`

---

### Task 9: CI Pipeline Verification Step & Full Checklist Verification

**Files:**
- Modify: `.github/workflows/ci.yml`

**Interfaces:**
- Consumes: GitHub Actions runner.
- Produces: CI step failing on uncommitted generated code or out-of-sync localisations.

- [ ] **Step 1: Update `.github/workflows/ci.yml`**
  In the `app` job, add verification step:
  ```yaml
      - name: Verify generated code is committed and up to date
        run: |
          dart run build_runner build --delete-conflicting-outputs
          flutter gen-l10n
          git diff --exit-code lib
  ```
- [ ] **Step 2: Run full verification checklist locally**
  Run:
  ```powershell
  cd app
  dart run build_runner build --delete-conflicting-outputs
  flutter gen-l10n
  flutter analyze
  flutter test
  ```
  Expected: All commands exit 0 with no errors or warnings.
- [ ] **Step 3: Commit CI updates and final generated code**
  `git commit -m "ci(app): verify generated code and localisation sync in CI"`
