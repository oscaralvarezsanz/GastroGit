import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/moderation/data/moderation_repository.dart';
import 'package:gastrogit/features/moderation/presentation/blocked_chefs_screen.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:mocktail/mocktail.dart';

class MockModerationRepository extends Mock implements ModerationRepository {}

class _FakeAuthController extends AuthController {
  @override
  AuthState build() => AuthState.authenticated(
    user: AuthenticatedUser(
      id: 'u-me',
      handle: 'oscar',
      displayName: 'Oscar',
      email: 'oscar@gastrogit.com',
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  );
}

void main() {
  late MockModerationRepository mockRepo;

  setUp(() {
    mockRepo = MockModerationRepository();
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => _FakeAuthController()),
        moderationRepositoryProvider.overrideWithValue(mockRepo),
      ],
      child: MaterialApp(
        theme: GastroTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const BlockedChefsScreen(),
      ),
    );
  }

  testWidgets('renders blocked chefs and unblocks on tap', (tester) async {
    when(() => mockRepo.listBlockedUsers()).thenAnswer(
      (_) async => Ok([
        ChefProfile(
          id: 'u-1',
          handle: 'spam_chef',
          displayName: 'Spam Chef',
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      ]),
    );
    when(
      () => mockRepo.unblockUser('spam_chef'),
    ).thenAnswer((_) async => const Ok<void, AppFailure>(null));

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('Spam Chef'), findsOneWidget);
    expect(find.text('Unblock'), findsOneWidget);

    await tester.tap(find.text('Unblock'));
    await tester.pumpAndSettle();

    verify(() => mockRepo.unblockUser('spam_chef')).called(1);
    expect(find.text("You haven't blocked any chefs."), findsOneWidget);
  });

  testWidgets('renders empty state when list is empty', (tester) async {
    when(
      () => mockRepo.listBlockedUsers(),
    ).thenAnswer((_) async => const Ok([]));

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('No blocked chefs'), findsOneWidget);
    expect(find.text("You haven't blocked any chefs."), findsOneWidget);
  });
}
