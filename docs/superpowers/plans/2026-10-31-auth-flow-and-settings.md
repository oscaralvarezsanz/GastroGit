# Authentication Flow, Guest Mode & Settings Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the end-to-end authentication, guest mode, settings, and store-compliant account deletion lifecycle for GastroGit against the OpenAPI `identity` API.

**Architecture:** Domain layer defines immutable models (`AuthenticatedUser`, `AuthState`) and validation rules (`HandleValidator`). Data layer (`AuthRepository`) coordinates `IdentityApi` with platform-specific `TokenStorage` (secure storage on mobile vs HttpOnly cookie on web) and `HttpCacheStore`. State layer (`AuthController`) manages session restoration, credential exchange, logout, and deletion with reactive GoRouter redirects. Presentation layer provides `WelcomeScreen`, `SignInScreen`, `SignUpScreen`, `SettingsScreen`, `DeleteAccountScreen`, and `RequireAuthSheet`.

**Tech Stack:** Flutter, Dart 3.9+, Riverpod 2.6 (`@riverpod`), Freezed 2.5, Dio 5.7 (`ProblemDetailsInterceptor`, `AuthInterceptor`), flutter_secure_storage, Alchemist (goldens), Widgetbook.

**Spec:** `docs/tasks/phase-3/09-authentication-flow-and-settings.md` (and references `ADR-014`, `ADR-017`, `ADR-018`).

## Global Constraints

- Handle validation: trimmed, lowercased, length `3..30`, regex `^[a-z0-9]+(-[a-z0-9]+)*$`, rejects all 19 reserved handles (`admin`, `api`, `auth`, `explore`, `health`, `login`, `logout`, `me`, `null`, `profile`, `recipes`, `register`, `root`, `search`, `settings`, `signup`, `system`, `undefined`, `users`).
- Display name validation: optional, `1..80` characters when provided.
- Password validation: `8..128` characters.
- No third-party social login in MVP: Handle + password only (Apple 4.8 compliant).
- Account deletion (`DELETE /api/v1/users/me`): reachable at `/settings/delete-account`, requires typing user handle to enable destructive action, purges credentials and HTTP cache, returns to `/welcome` with info snackbar.
- Responsive shell: sheets on compact, modal dialogs on medium/expanded.

## Review Focus

1. **Case-insensitive and whitespace handling in handle inputs:** Typing `"  Oscar  "` during sign up or sign in must normalize to `"oscar"` without unexpected validation errors.
2. **Server conflict error handling on sign up:** When `/api/v1/auth/register` returns `409 ConflictFailure` (`RESOURCE_CONFLICT`), the handle input must display the inline error `"That handle is already taken"`.
3. **Rate limit countdown timer during sign in:** When `/api/v1/auth/login` returns `429 RateLimitedFailure`, submit must be disabled and countdown timer must tick down until zero.
4. **Offline and token compromised recovery:** When session compromised callback fires or refresh fails permanently, state resets to `AuthState.guest()` and cache is cleared cleanly without crashes.
5. **Exact handle match in account deletion:** Destructive delete button must remain strictly disabled until the text field exactly matches the active user's handle (`user.handle` or `@${user.handle}`).

---

### Task 1: Auth Domain Models & Handle Validator

**Files:**
- Create: `app/lib/features/auth/domain/authenticated_user.dart`
- Modify: `app/lib/features/auth/domain/auth_state.dart`
- Create: `app/lib/features/auth/domain/handle_validator.dart`
- Test: `app/test/features/auth/domain/handle_validator_test.dart`

**Interfaces:**
- Produces:
  - `AuthenticatedUser`: `@freezed` class with `{String id, String handle, String? displayName, String? email, DateTime createdAt}` and factory `fromProfile(UserProfileResponse profile)`.
  - `AuthState`: `@freezed sealed` with `initializing()`, `guest()`, `authenticated({required AuthenticatedUser user})`, and backwards-compatible getters `currentUserHandle`, `displayName`, `email`.
  - `HandleValidator`: `static String normalize(String raw)`, `static String? validate(String? handle)`, `static bool isValid(String? handle)`, `static String? validateDisplayName(String? name)`, `static String? validatePassword(String? password)`.

- [ ] **Step 1: Write failing unit test for `HandleValidator`**

```dart
// app/test/features/auth/domain/handle_validator_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/auth/domain/handle_validator.dart';

void main() {
  group('HandleValidator', () {
    test('normalizes whitespace and uppercase characters', () {
      expect(HandleValidator.normalize('  Chef-1  '), 'chef-1');
    });

    test('valid handles pass validation', () {
      expect(HandleValidator.validate('oscar'), isNull);
      expect(HandleValidator.validate('chef-1'), isNull);
      expect(HandleValidator.validate('a-b-c'), isNull);
      expect(HandleValidator.validate('valid-handle-123'), isNull);
    });

    test('invalid handles return error reason', () {
      expect(HandleValidator.validate(''), isNotNull);
      expect(HandleValidator.validate('ab'), isNotNull); // < 3 chars
      expect(HandleValidator.validate('a' * 31), isNotNull); // > 30 chars
      expect(HandleValidator.validate('-oscar'), isNotNull); // leading hyphen
      expect(HandleValidator.validate('oscar-'), isNotNull); // trailing hyphen
      expect(HandleValidator.validate('oscar--1'), isNotNull); // consecutive hyphens
      expect(HandleValidator.validate('chef_1'), isNotNull); // underscore not allowed
      expect(HandleValidator.validate('chef 1'), isNotNull); // internal space
    });

    test('rejects all 19 reserved handles', () {
      const reserved = [
        'admin', 'api', 'auth', 'explore', 'health', 'login', 'logout', 'me',
        'null', 'profile', 'recipes', 'register', 'root', 'search', 'settings',
        'signup', 'system', 'undefined', 'users',
      ];
      for (final handle in reserved) {
        expect(HandleValidator.validate(handle), isNotNull);
        expect(HandleValidator.validate(handle.toUpperCase()), isNotNull);
      }
    });

    test('validates display name and password', () {
      expect(HandleValidator.validateDisplayName(null), isNull);
      expect(HandleValidator.validateDisplayName(''), isNull);
      expect(HandleValidator.validateDisplayName('Chef Mario'), isNull);
      expect(HandleValidator.validateDisplayName('a' * 81), isNotNull);

      expect(HandleValidator.validatePassword('1234567'), isNotNull); // < 8 chars
      expect(HandleValidator.validatePassword('password123'), isNull);
      expect(HandleValidator.validatePassword('a' * 129), isNotNull); // > 128 chars
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app; flutter test test/features/auth/domain/handle_validator_test.dart`
Expected: FAIL (file or class not found)

- [ ] **Step 3: Implement `handle_validator.dart`, `authenticated_user.dart`, and update `auth_state.dart`**

Implement `HandleValidator` with ADR-014 regex `^[a-z0-9]+(-[a-z0-9]+)*$`, 3..30 char limit, and 19 reserved handle check.
Implement `AuthenticatedUser` and `AuthState` with `@freezed`.
Run `dart run build_runner build --delete-conflicting-outputs` in `app`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/auth/domain/handle_validator_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/auth/domain/ app/test/features/auth/domain/
git commit -m "feat(auth): define AuthenticatedUser, AuthState and HandleValidator with ADR-014 rules"
```

---

### Task 2: Auth Repository

**Files:**
- Create: `app/lib/features/auth/data/auth_repository.dart`
- Test: `app/test/features/auth/data/auth_repository_test.dart`

**Interfaces:**
- Consumes: `IdentityApi` (from `gastrogit_api`), `TokenStorage`, `HttpCacheStore`.
- Produces: `AuthRepository`:
  - `Future<AuthState> restoreSession()`
  - `Future<AuthenticatedUser> signIn({required String handle, required String password})`
  - `Future<AuthenticatedUser> signUp({required String handle, String? displayName, required String password})`
  - `Future<void> signOut()`
  - `Future<void> deleteAccount()`
  - Riverpod provider: `authRepositoryProvider`.

- [ ] **Step 1: Write failing unit test for `AuthRepository`**

```dart
// app/test/features/auth/data/auth_repository_test.dart
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/storage/http_cache_store.dart';
import 'package:gastrogit/core/storage/token_storage.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

class MockIdentityApi extends Mock implements IdentityApi {}
class MockTokenStorage extends Mock implements TokenStorage {}
class MockHttpCacheStore extends Mock implements HttpCacheStore {}

void main() {
  late MockIdentityApi mockIdentityApi;
  late MockTokenStorage mockTokenStorage;
  late MockHttpCacheStore mockHttpCacheStore;
  late AuthRepository repository;

  setUp(() {
    mockIdentityApi = MockIdentityApi();
    mockTokenStorage = MockTokenStorage();
    mockHttpCacheStore = MockHttpCacheStore();
    repository = AuthRepository(
      identityApi: mockIdentityApi,
      tokenStorage: mockTokenStorage,
      cacheStore: mockHttpCacheStore,
      isWeb: false,
    );
  });

  group('AuthRepository', () {
    test('signIn stores access token in memory and refresh token in secure storage on mobile', () async {
      final userProfile = UserProfileResponse(
        id: '123e4567-e89b-12d3-a456-426614174000',
        handle: 'oscar',
        displayName: 'Oscar Álvarez',
        email: 'oscar@gastrogit.com',
        createdAt: DateTime.utc(2026, 10, 22),
      );
      final authResponse = AuthResponse(
        user: userProfile,
        accessToken: 'access.jwt.token',
        expiresIn: 900,
        refreshToken: 'raw-refresh-token',
      );

      when(() => mockIdentityApi.login(loginRequest: any(named: 'loginRequest')))
          .thenAnswer((_) async => Response(
                data: authResponse,
                statusCode: 200,
                requestOptions: RequestOptions(path: '/api/v1/auth/login'),
              ));
      when(() => mockTokenStorage.setAccessToken(any())).thenReturn(null);
      when(() => mockTokenStorage.writeRefreshToken(any())).thenAnswer((_) async {});

      final user = await repository.signIn(handle: 'oscar', password: 'password123');

      expect(user.handle, 'oscar');
      verify(() => mockTokenStorage.setAccessToken('access.jwt.token')).called(1);
      verify(() => mockTokenStorage.writeRefreshToken('raw-refresh-token')).called(1);
    });

    test('signOut clears token storage and HTTP cache even if API call fails', () async {
      when(() => mockTokenStorage.readRefreshToken()).thenAnswer((_) async => 'token');
      when(() => mockIdentityApi.logout(refreshRequest: any(named: 'refreshRequest')))
          .thenThrow(DioException(
            requestOptions: RequestOptions(path: '/api/v1/auth/logout'),
            type: DioExceptionType.badResponse,
          ));
      when(() => mockTokenStorage.clear()).thenAnswer((_) async {});
      when(() => mockHttpCacheStore.clear()).thenAnswer((_) async {});

      await repository.signOut();

      verify(() => mockTokenStorage.clear()).called(1);
      verify(() => mockHttpCacheStore.clear()).called(1);
    });

    test('deleteAccount calls deleteCurrentUser, clears tokens and cache', () async {
      when(() => mockIdentityApi.deleteCurrentUser())
          .thenAnswer((_) async => Response(
                data: null,
                statusCode: 204,
                requestOptions: RequestOptions(path: '/api/v1/users/me'),
              ));
      when(() => mockTokenStorage.clear()).thenAnswer((_) async {});
      when(() => mockHttpCacheStore.clear()).thenAnswer((_) async {});

      await repository.deleteAccount();

      verify(() => mockIdentityApi.deleteCurrentUser()).called(1);
      verify(() => mockTokenStorage.clear()).called(1);
      verify(() => mockHttpCacheStore.clear()).called(1);
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app; flutter test test/features/auth/data/auth_repository_test.dart`
Expected: FAIL (file or class not found)

- [ ] **Step 3: Implement `AuthRepository` and register provider**

Implement `AuthRepository` with `restoreSession()`, `signIn()`, `signUp()`, `signOut()`, and `deleteAccount()`.
Define `@Riverpod(keepAlive: true) AuthRepository authRepository(Ref ref)`.
Run `dart run build_runner build --delete-conflicting-outputs` in `app`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/auth/data/auth_repository_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/auth/data/ app/test/features/auth/data/
git commit -m "feat(auth): implement AuthRepository with mobile/web token handling, cache clearing and account deletion"
```

---

### Task 3: AuthController & AuthInterceptor Callbacks

**Files:**
- Modify: `app/lib/features/auth/presentation/auth_controller.dart`
- Modify: `app/lib/core/network/dio_provider.dart`
- Test: `app/test/features/auth/presentation/auth_controller_test.dart`

**Interfaces:**
- Consumes: `AuthRepository`.
- Produces:
  - `AuthController`: `@riverpod Notifier<AuthState>` managing startup restoration, `signIn()`, `signUp()`, `signOut()`, `deleteAccount()`, `setGuest()`, and session compromised signal.
  - Interceptor callbacks in `dio_provider.dart`: wire `onSessionExpired` and `onSessionCompromised` to notify `AuthController`.

- [ ] **Step 1: Write failing unit test for `AuthController`**

```dart
// app/test/features/auth/presentation/auth_controller_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;
  late ProviderContainer container;

  setUp(() {
    mockRepo = MockAuthRepository();
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('initial state is initializing and restoreSession updates to authenticated', () async {
    final user = AuthenticatedUser(
      id: 'uuid-1',
      handle: 'oscar',
      displayName: 'Oscar',
      email: null,
      createdAt: DateTime.utc(2026, 10, 22),
    );
    when(() => mockRepo.restoreSession())
        .thenAnswer((_) async => AuthState.authenticated(user: user));

    final controller = container.read(authControllerProvider.notifier);
    await controller.restoreSession();

    expect(container.read(authControllerProvider), AuthState.authenticated(user: user));
  });

  test('signOut transitions state to guest', () async {
    when(() => mockRepo.signOut()).thenAnswer((_) async {});
    final controller = container.read(authControllerProvider.notifier);

    await controller.signOut();

    expect(container.read(authControllerProvider), const AuthState.guest());
  });

  test('deleteAccount calls repo and transitions state to guest', () async {
    when(() => mockRepo.deleteAccount()).thenAnswer((_) async {});
    final controller = container.read(authControllerProvider.notifier);

    await controller.deleteAccount();

    expect(container.read(authControllerProvider), const AuthState.guest());
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app; flutter test test/features/auth/presentation/auth_controller_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement `AuthController` and update `dio_provider.dart`**

Implement `AuthController` methods.
In `dio_provider.dart`, pass `onSessionExpired` and `onSessionCompromised` callbacks that call `ref.read(authControllerProvider.notifier).handleSessionExpired()` and `ref.read(authControllerProvider.notifier).handleSessionCompromised()`.
Run `dart run build_runner build --delete-conflicting-outputs` in `app`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/auth/presentation/auth_controller_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/auth/presentation/auth_controller.dart app/lib/core/network/dio_provider.dart app/test/features/auth/presentation/auth_controller_test.dart
git commit -m "feat(auth): enhance AuthController with restore, sign in, sign out, delete account and session callbacks"
```

---

### Task 4: Localization Strings for Auth, Settings & Account Deletion

**Files:**
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`

**Interfaces:**
- Produces: Typed getters on `AppLocalizations`:
  - `authWelcomeTitle`, `authWelcomePitch`, `authCreateAccount`, `authSignInCTA`, `authHaveAccount`, `authNoAccount`, `authSignUpCTA`
  - `authHandleLabel`, `authHandleHint`, `authHandleHelper`, `authDisplayNameLabel`, `authDisplayNameHint`, `authDisplayNameHelper`, `authPasswordLabel`, `authPasswordHelper`
  - `errorHandleTaken`, `errorInvalidCredentials`, `errorHandleInvalid`, `errorPasswordTooShort`
  - `settingsTitle`, `settingsAppearance`, `settingsThemeSystem`, `settingsThemeLight`, `settingsThemeDark`, `settingsLanguage`, `settingsLangSystem`, `settingsLangEn`, `settingsLangEs`, `settingsAboutLegal`, `settingsPrivacyPolicy`, `settingsTermsOfService`, `settingsLicenses`, `settingsAppVersion`, `settingsAccount`, `settingsSignOutConfirmTitle`, `settingsSignOutConfirmMessage`, `settingsDeleteAccount`, `settingsDeleteAccountConfirmTitle`, `settingsDeleteAccountConfirmMessage`, `settingsDeleteAccountTypeInstruction`, `settingsDeleteAccountWarningTitle`, `settingsDeleteAccountConsequence1`, `settingsDeleteAccountConsequence2`, `settingsDeleteAccountConsequence3`, `settingsDeleteAccountConsequence4`, `settingsAccountDeletedSuccess`

- [ ] **Step 1: Add localization keys to `app_en.arb` and `app_es.arb`**

Add all auth, settings, legal, and account deletion strings to both `app_en.arb` and `app_es.arb`.

- [ ] **Step 2: Run `flutter gen-l10n`**

Run: `cd app; flutter gen-l10n`
Expected: Generation succeeds without ARB validation errors.

- [ ] **Step 3: Run existing widget test to ensure no l10n regression**

Run: `cd app; flutter test test/app_widget_test.dart`
Expected: PASS

- [ ] **Step 4: Commit**

```bash
git add app/lib/core/l10n/
git commit -m "feat(l10n): add English and Spanish translations for auth, settings, and account deletion"
```

---

### Task 5: Contextual Guest Auth Sheet

**Files:**
- Create: `app/lib/features/auth/presentation/widgets/require_auth_sheet.dart`
- Test: `app/test/features/auth/presentation/widgets/require_auth_sheet_test.dart`

**Interfaces:**
- Produces: `Future<bool> showRequireAuthSheet(BuildContext context, {String? title, String? description, String? returnUri})` using `showGgBottomSheet` on compact or `showGgDialog` on wide screens.

- [ ] **Step 1: Write failing widget test for `require_auth_sheet.dart`**

```dart
// app/test/features/auth/presentation/widgets/require_auth_sheet_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/auth/presentation/widgets/require_auth_sheet.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('showRequireAuthSheet renders title, description, and navigation actions', (tester) async {
    await tester.pumpGastro(
      Consumer(
        builder: (context, ref, _) => ElevatedButton(
          onPressed: () => showRequireAuthSheet(
            context,
            title: 'Sign in to fork',
            description: 'You need an account to create your own recipe fork.',
            returnUri: '/oscar/carbonara',
          ),
          child: const Text('Open Sheet'),
        ),
      ),
    );

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to fork'), findsOneWidget);
    expect(find.text('You need an account to create your own recipe fork.'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app; flutter test test/features/auth/presentation/widgets/require_auth_sheet_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement `require_auth_sheet.dart`**

Implement `showRequireAuthSheet` supporting responsive presentation (bottom sheet on compact, modal dialog on medium/expanded).

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/auth/presentation/widgets/require_auth_sheet_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/auth/presentation/widgets/require_auth_sheet.dart app/test/features/auth/presentation/widgets/require_auth_sheet_test.dart
git commit -m "feat(auth): implement showRequireAuthSheet for contextual guest prompts"
```

---

### Task 6: Presentation — Welcome, SignIn & SignUp Screens

**Files:**
- Create: `app/lib/features/auth/presentation/welcome_screen.dart`
- Create: `app/lib/features/auth/presentation/sign_in_screen.dart`
- Create: `app/lib/features/auth/presentation/sign_up_screen.dart`
- Test: `app/test/features/auth/presentation/sign_in_screen_test.dart`
- Test: `app/test/features/auth/presentation/sign_up_screen_test.dart`
- Test: `app/test/features/auth/presentation/welcome_screen_test.dart`

**Interfaces:**
- Produces:
  - `WelcomeScreen`: Editorial hero layout with `BrandAssets.symbol`, `BrandAssets.illustrationWelcome`, headline, *Create account*, *Sign in*, *Browse as guest*, and legal footer links.
  - `SignInScreen`: Handle + Password fields, *Sign in* button with loading state, `UnauthenticatedFailure` error banner, `RateLimitedFailure` countdown timer, link to `/sign-up`.
  - `SignUpScreen`: Handle (prefix `@`, monospace, live validation), Display name, Password fields, *Create account* button, server conflict (`RESOURCE_CONFLICT`) field error, `ValidationFailure` mapping, link to `/sign-in`.

- [ ] **Step 1: Write failing tests for `SignInScreen` and `SignUpScreen`**

```dart
// app/test/features/auth/presentation/sign_in_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/presentation/sign_in_screen.dart';
import 'package:mocktail/mocktail.dart';
import '../../../helpers/pump_app.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;

  setUp(() {
    mockRepo = MockAuthRepository();
  });

  testWidgets('shows error banner when credentials are invalid', (tester) async {
    when(() => mockRepo.signIn(handle: any(named: 'handle'), password: any(named: 'password')))
        .thenThrow(const UnauthenticatedFailure(message: 'Incorrect handle or password.'));

    await tester.pumpGastro(
      const SignInScreen(),
      overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
    );

    await tester.enterText(find.byType(TextField).at(0), 'oscar');
    await tester.enterText(find.byType(TextField).at(1), 'wrongpass');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect handle or password.'), findsOneWidget);
  });
}
```

```dart
// app/test/features/auth/presentation/sign_up_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/presentation/sign_up_screen.dart';
import 'package:mocktail/mocktail.dart';
import '../../../helpers/pump_app.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;

  setUp(() {
    mockRepo = MockAuthRepository();
  });

  testWidgets('shows inline field error on handle conflict (RESOURCE_CONFLICT)', (tester) async {
    when(() => mockRepo.signUp(
          handle: any(named: 'handle'),
          displayName: any(named: 'displayName'),
          password: any(named: 'password'),
        )).thenThrow(const ConflictFailure(message: 'That handle is already taken'));

    await tester.pumpGastro(
      const SignUpScreen(),
      overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
    );

    await tester.enterText(find.byType(TextField).at(0), 'existinguser');
    await tester.enterText(find.byType(TextField).at(2), 'secretpass');
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();

    expect(find.text('That handle is already taken'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app; flutter test test/features/auth/presentation/sign_in_screen_test.dart test/features/auth/presentation/sign_up_screen_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement `WelcomeScreen`, `SignInScreen`, and `SignUpScreen`**

Build `WelcomeScreen`, `SignInScreen` (with rate-limit countdown and unauthenticated banner), and `SignUpScreen` (with live handle validation and conflict error mapping).

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd app; flutter test test/features/auth/presentation/sign_in_screen_test.dart test/features/auth/presentation/sign_up_screen_test.dart test/features/auth/presentation/welcome_screen_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/auth/presentation/ app/test/features/auth/presentation/
git commit -m "feat(auth): implement WelcomeScreen, SignInScreen and SignUpScreen with validation and error handling"
```

---

### Task 7: Presentation — Settings & Delete Account Screens

**Files:**
- Create: `app/lib/features/settings/presentation/settings_screen.dart`
- Create: `app/lib/features/settings/presentation/delete_account_screen.dart`
- Test: `app/test/features/settings/presentation/settings_screen_test.dart`
- Test: `app/test/features/settings/presentation/delete_account_screen_test.dart`

**Interfaces:**
- Produces:
  - `SettingsScreen`: Theme mode selector, Locale selector, Legal links (dialogs / licenses), Account section with `ChefChip`, *Sign out* (confirmation dialog), *Delete account* navigation row.
  - `DeleteAccountScreen`: Warning card explaining consequences, monospace text input requiring `@<handle>`, destructive delete button disabled until matched, calls `deleteAccount()` and redirects to `/welcome`.

- [ ] **Step 1: Write failing tests for `SettingsScreen` and `DeleteAccountScreen`**

```dart
// app/test/features/settings/presentation/delete_account_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/settings/presentation/delete_account_screen.dart';
import 'package:mocktail/mocktail.dart';
import '../../../helpers/pump_app.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;
  final testUser = AuthenticatedUser(
    id: 'user-id-1',
    handle: 'oscar',
    displayName: 'Oscar',
    createdAt: DateTime.utc(2026, 10, 22),
  );

  setUp(() {
    mockRepo = MockAuthRepository();
  });

  testWidgets('delete button disabled until exact handle is typed, then triggers delete', (tester) async {
    when(() => mockRepo.deleteAccount()).thenAnswer((_) async {});

    await tester.pumpGastro(
      const DeleteAccountScreen(),
      overrides: [
        authRepositoryProvider.overrideWithValue(mockRepo),
        authControllerProvider.overrideWith(() => _TestAuthController(AuthState.authenticated(user: testUser))),
      ],
    );

    // Button should be disabled initially
    final deleteBtn = find.widgetWithText(ElevatedButton, 'Permanently delete account'); // or GgButton
    expect(tester.widget<ElevatedButton>(deleteBtn).onPressed, isNull);

    // Typing wrong handle
    await tester.enterText(find.byType(TextField), 'wrong');
    await tester.pump();
    expect(tester.widget<ElevatedButton>(deleteBtn).onPressed, isNull);

    // Typing exact handle
    await tester.enterText(find.byType(TextField), '@oscar');
    await tester.pump();
    expect(tester.widget<ElevatedButton>(deleteBtn).onPressed, isNotNull);

    // Tap delete
    await tester.tap(deleteBtn);
    await tester.pumpAndSettle();
    verify(() => mockRepo.deleteAccount()).called(1);
  });
}

class _TestAuthController extends AuthController {
  _TestAuthController(this._initial);
  final AuthState _initial;
  @override
  AuthState build() => _initial;
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app; flutter test test/features/settings/presentation/delete_account_screen_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement `SettingsScreen` and `DeleteAccountScreen`**

Implement `SettingsScreen` and `DeleteAccountScreen` adhering strictly to ADR-014 and ADR-017 tokens.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd app; flutter test test/features/settings/presentation/settings_screen_test.dart test/features/settings/presentation/delete_account_screen_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/settings/presentation/ app/test/features/settings/presentation/
git commit -m "feat(settings): implement SettingsScreen and store-compliant DeleteAccountScreen"
```

---

### Task 8: Router Integration & Shell Wiring

**Files:**
- Modify: `app/lib/core/routing/app_router.dart`
- Modify: `app/test/core/routing/app_router_test.dart`

**Interfaces:**
- Replace `_StaticPlaceholderScreen` for `/welcome`, `/sign-in`, `/sign-up`, `/settings`, `/settings/delete-account` with real screen widgets.
- Wire route guards so `/settings/delete-account` redirects unauthenticated sessions to sign-in preserving location in `?from=`.

- [ ] **Step 1: Update `app_router.dart` route builders**

Connect `WelcomeScreen`, `SignInScreen`, `SignUpScreen`, `SettingsScreen`, and `DeleteAccountScreen`.

- [ ] **Step 2: Run router tests to ensure routing and guards behave as specified**

Run: `cd app; flutter test test/core/routing/app_router_test.dart`
Expected: PASS

- [ ] **Step 3: Commit**

```bash
git add app/lib/core/routing/app_router.dart app/test/core/routing/app_router_test.dart
git commit -m "feat(routing): wire auth and settings screens into GoRouter with deep links and guards"
```

---

### Task 9: Widgetbook Use Cases & Golden Tests

**Files:**
- Create: `app/widgetbook/lib/features/auth/welcome_use_case.dart`
- Create: `app/widgetbook/lib/features/auth/sign_in_use_case.dart`
- Create: `app/widgetbook/lib/features/auth/sign_up_use_case.dart`
- Create: `app/widgetbook/lib/features/settings/settings_use_case.dart`
- Create: `app/widgetbook/lib/features/settings/delete_account_use_case.dart`
- Create: `app/test/goldens/features/auth/auth_screens_golden_test.dart`

**Interfaces:**
- Produces:
  - Widgetbook use cases for Welcome, SignIn, SignUp, Settings, and DeleteAccount.
  - Alchemist golden tests for:
    - Welcome screen (light + dark)
    - SignIn screen (idle, error, rate-limited)
    - SignUp screen (idle, field validation error)
    - Settings screen (authenticated, guest)
    - DeleteAccount screen (disabled button, enabled button)

- [ ] **Step 1: Write Widgetbook use cases**

Add use cases under `app/widgetbook/lib/features/auth/` and `app/widgetbook/lib/features/settings/`.
Run `dart run build_runner build --delete-conflicting-outputs` in `app/widgetbook`.

- [ ] **Step 2: Write Alchemist golden test suite**

Implement `auth_screens_golden_test.dart` using `gastroGoldenGroup`.

- [ ] **Step 3: Run golden tests or generate baseline goldens**

Run: `cd app; flutter test test/goldens/features/auth/auth_screens_golden_test.dart --update-goldens`
Expected: PASS and golden files generated.

- [ ] **Step 4: Commit**

```bash
git add app/widgetbook/lib/features/ app/test/goldens/features/auth/
git commit -m "test(goldens): add widgetbook use cases and golden tests for auth and settings screens"
```

---

### Task 10: Full Verification & Static Analysis

**Files:**
- None (verification task across workspace)

- [ ] **Step 1: Run static analyzer**

Run: `cd app; flutter analyze`
Expected: `No issues found!`

- [ ] **Step 2: Run all unit and widget tests**

Run: `cd app; flutter test --exclude-tags golden`
Expected: All tests pass.

- [ ] **Step 3: Run all golden tests**

Run: `cd app; flutter test --tags golden`
Expected: All golden tests pass.

- [ ] **Step 4: Check git status and cleanliness**

Run: `git status`
Expected: Clean working tree on `feat/app-auth-and-settings`.
