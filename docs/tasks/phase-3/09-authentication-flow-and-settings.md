# Task 09 — Authentication Flow, Guest Mode & Settings

- **Phase:** Phase 3 — Brand Identity, Design System & App Shell
- **Area:** `app/lib/features/auth`, `app/lib/features/settings`
- **Decision Record:** [ADR-003](../../decisions/003-authentication-spring-security-tokens.md), [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md)
- **Depends On:** [Task 06](06-domain-components.md), [Task 08](08-routing-and-responsive-shell.md)
- **Suggested Branch:** `feat/app-auth-and-settings`

---

## 1. Objective

Implement the complete end-to-end authentication and account lifecycle against the Phase 2 `identity` API: startup session restore, Welcome screen, Sign up (with live handle validation matching ADR-014), Sign in, Guest mode with contextual sign-in prompts, Sign out, Settings (language es/en, theme system/light/dark, legal links, licenses), and **store-compliant Account Deletion** (`DELETE /api/v1/users/me` with handle confirmation).

---

## 2. Constraints

1. **Handle & password validation rules match ADR-014 exactly:**
   - Handle: trimmed, lowercased, `3..30` chars, regex `^[a-z0-9]+(-[a-z0-9]+)*$`, and rejected if in the 19 reserved handles (`admin`, `api`, `auth`, `explore`, `health`, `login`, `logout`, `me`, `null`, `profile`, `recipes`, `register`, `root`, `search`, `settings`, `signup`, `system`, `undefined`, `users`).
   - Display name: optional, `1..80` chars when provided (defaults to handle on the server).
   - Password: `8..128` characters.
2. **No third-party social login in MVP:** Username (handle) + password only, avoiding the Apple 4.8 Sign in with Apple requirement in the MVP.
3. **Store-mandated Account Deletion (Apple 5.1.1(v) & Google Play):**
   - Directly reachable inside the app (`Profile → Settings → Delete account`).
   - Clearly explains what is permanently deleted (account, recipes, branches, commits, sessions) and that commits in others' forks are anonymised as "deleted chef" (ADR-014 §2.5).
   - Requires typing the user's exact `@handle` to enable the destructive button.
   - Calls `DELETE /api/v1/users/me`, clears tokens and HTTP cache, and returns to `/welcome` with a confirmation snackbar.

---

## 3. Files to Create

```text
app/lib/features/
├── auth/
│   ├── domain/
│   │   ├── authenticated_user.dart    # @freezed {id, handle, displayName, email, createdAt}
│   │   ├── auth_state.dart            # @freezed sealed: Initializing, Guest, Authenticated(user)
│   │   └── handle_validator.dart      # pure validator matching ADR-014 rules
│   ├── data/
│   │   └── auth_repository.dart       # wraps AuthApi & UsersApi + TokenStorage + HttpCacheController
│   └── presentation/
│       ├── auth_controller.dart       # @Riverpod(keepAlive: true) Notifier<AuthState>
│       ├── welcome_screen.dart
│       ├── sign_in_screen.dart
│       ├── sign_up_screen.dart
│       └── widgets/
│           └── require_auth_sheet.dart # showRequireAuthSheet(context) → Future<bool> for guest actions
└── settings/
    └── presentation/
        ├── settings_screen.dart       # appearance, language, legal links, about/licenses, account actions
        └── delete_account_screen.dart # confirmation flow with handle input

app/widgetbook/lib/features/auth/…     # Welcome, SignIn, SignUp, Settings, DeleteAccount use cases
app/test/features/auth/
├── domain/handle_validator_test.dart
├── data/auth_repository_test.dart
├── presentation/auth_controller_test.dart
├── presentation/sign_in_screen_test.dart
├── presentation/sign_up_screen_test.dart
└── presentation/delete_account_screen_test.dart
app/test/goldens/features/auth/
└── auth_screens_golden_test.dart
```

---

## 4. Detailed Specifications

### 4.1 `AuthRepository` & `AuthController`
- **Startup restore (`restoreSession`):**
  - On mobile: if `TokenStorage.readRefreshToken()` is null → transition to `AuthState.guest()`. Otherwise call `POST /api/v1/auth/refresh` (followed by `GET /api/v1/users/me` if user profile is not already in `AuthResponse`).
  - On web: always attempt `POST /api/v1/auth/refresh` once on startup (since the `HttpOnly` cookie isn't readable from JS). `200` → `AuthState.authenticated(user)`; `401` or network error → `AuthState.guest()`.
- **`signIn(handle, password)` & `signUp(handle, displayName?, password)`:**
  - Saves `accessToken` in memory and `refreshToken` in `TokenStorage`, updates state to `Authenticated(user)`.
- **`signOut()`:**
  - Calls `POST /api/v1/auth/logout` (best-effort; ignores network failure), clears `TokenStorage` and `HttpCacheController`, sets `AuthState.guest()`.
- **`deleteAccount()`:**
  - Calls `DELETE /api/v1/users/me` (must succeed), then clears `TokenStorage` and `HttpCacheController`, sets `AuthState.guest()`.
- **Interceptor callbacks:**
  - `onSessionExpired` → sets `AuthState.guest()`.
  - `onSessionCompromised` → sets `AuthState.guest()` and shows a global snackbar/dialog explaining `errorTokenCompromised`.

### 4.2 Screens
1. **`WelcomeScreen` (`/welcome`):**
   - Editorial layout: Fork Graph symbol + `GastroGit` wordmark, `welcome.svg` illustration, headline ("Version your recipes like code."), primary CTA *Create account* (`/sign-up`), secondary CTA *Sign in* (`/sign-in`), ghost button *Browse as guest* (`/explore`), and footer links for Privacy Policy & Terms of Service.
2. **`SignUpScreen` (`/sign-up`):**
   - `GgTextField` for **Handle** (`monospace: true`, prefix `@`, live validation via `HandleValidator`, helper text `"3–30 lowercase letters, numbers or hyphens"`).
   - `GgTextField` for **Display name** (optional).
   - `GgTextField` for **Password** (`obscure: true`, helper `"At least 8 characters"`).
   - Server error mapping:
     - `ConflictFailure` (`RESOURCE_CONFLICT`) → attaches field error to the Handle input (`"That handle is already taken"`).
     - `ValidationFailure(fieldErrors)` → attaches each `fieldError` to its corresponding field (`handle`, `displayName`, `password`), falling back to a top `GgBanner` for general errors.
   - On success: navigates to `from` query parameter if present and internal (starts with `/`), else `/explore`.
3. **`SignInScreen` (`/sign-in`):**
   - Handle + Password fields, *Sign in* button (`GgButton` with `isLoading`), link to `/sign-up` (preserving `?from=`).
   - `UnauthenticatedFailure` → top `GgBanner(tone: error)` with `errorInvalidCredentials` ("Incorrect handle or password.").
   - `RateLimitedFailure` → `GgBanner` showing countdown seconds and disabling submit until countdown finishes.
4. **`SettingsScreen` (`/settings`):**
   - **Appearance:** Segmented/radio selection for System, Light, Dark (`PreferencesController.setThemeMode`).
   - **Language:** System default, English, Español (`PreferencesController.setLocale`).
   - **About & Legal:** Privacy Policy, Terms of Service, Open-source licenses (`showLicensePage`), app version.
   - **Account section** (shown when `Authenticated`): shows current `ChefChip`, *Sign out* button (confirmation dialog), and *Delete account* row (` Beet` destructive text, navigates to `/settings/delete-account`).
5. **`DeleteAccountScreen` (`/settings/delete-account`):**
   - Warning card with bullet list of consequences (recipes, branches, commits, forks attribution note).
   - `GgTextField` (`monospace: true`) instructing: *"Type `@<handle>` to confirm"*.
   - `GgButton(variant: destructive)` stays disabled (`onPressed: null`) until the input matches `user.handle`.

---

## 5. Required Tests

1. **`handle_validator_test`:** valid (`oscar`, `chef-1`, `a-b-c`), invalid (`ab` too short, `A` uppercase normalized or rejected before normalize, `-oscar`, `oscar-`, `oscar--1`, all 19 reserved handles including `explore`, `settings`, `admin`).
2. **`auth_repository_test`:**
   - `signIn` stores access token in memory and refresh token in `TokenStorage` on mobile; on web strategy refresh token is not persisted.
   - `signOut` clears storage and HTTP cache even when `/auth/logout` returns `500`.
   - `deleteAccount` calls `DELETE /api/v1/users/me` and clears storage + cache.
3. **`sign_up_screen_test`:**
   - Submitting invalid handle shows inline error without calling API.
   - `RESOURCE_CONFLICT` from API highlights the handle field with "taken" message.
   - Successful sign-up with `?from=%2Fme%2Frecipes` navigates to `/me/recipes`.
4. **`sign_in_screen_test`:**
   - `AUTHENTICATION_FAILED` shows error banner.
   - `RATE_LIMIT_EXCEEDED` (10 s) disables button and displays countdown.
5. **`delete_account_screen_test`:**
   - Destructive button is disabled initially and when wrong handle is typed.
   - Typing exact handle enables button; tapping calls `deleteAccount()` and navigates to `/welcome`.
6. **Goldens (`auth_screens_golden_test`):** Welcome, SignIn (idle + error), SignUp (idle + field error), Settings (authenticated + guest), DeleteAccount (disabled + enabled) in light + dark.

---

## 6. Verification Checklist

```powershell
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
```

- [ ] Full sign-up → sign-out → sign-in → session restore (page reload on web / app restart on mobile) → delete account flow verified against the running local backend (`docker compose up` + Spring Boot `local` profile).
- [ ] Developer visual review of auth & settings screens approved.
