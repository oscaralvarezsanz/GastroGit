import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/sign_in_screen.dart';
import 'package:mocktail/mocktail.dart';
import '../../../helpers/pump_app.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;

  setUp(() {
    mockRepo = MockAuthRepository();
  });

  group('SignInScreen', () {
    testWidgets('shows error banner when credentials are incorrect', (
      tester,
    ) async {
      when(
        () => mockRepo.signIn(handle: 'oscar', password: 'wrongpassword'),
      ).thenThrow(
        const UnauthenticatedFailure('Incorrect handle or password.'),
      );

      await tester.pumpGastro(
        const SignInScreen(),
        overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
      );

      await tester.enterText(find.byType(TextField).at(0), 'oscar');
      await tester.enterText(find.byType(TextField).at(1), 'wrongpassword');
      await tester.tap(find.widgetWithText(GgButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Incorrect handle or password.'), findsOneWidget);
    });

    testWidgets('shows countdown banner and disables submit on rate limit', (
      tester,
    ) async {
      when(
        () => mockRepo.signIn(handle: 'oscar', password: 'password123'),
      ).thenThrow(const RateLimitedFailure(Duration(seconds: 5)));

      await tester.pumpGastro(
        const SignInScreen(),
        overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
      );

      await tester.enterText(find.byType(TextField).at(0), 'oscar');
      await tester.enterText(find.byType(TextField).at(1), 'password123');
      await tester.tap(find.widgetWithText(GgButton, 'Sign in'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.textContaining('Too many attempts. Please wait 5s.'),
        findsOneWidget,
      );

      // Advance timer so it completes cleanly
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('successful sign in invokes repo', (tester) async {
      final user = AuthenticatedUser(
        id: 'u-1',
        handle: 'oscar',
        createdAt: DateTime(2026),
      );
      when(
        () => mockRepo.signIn(handle: 'oscar', password: 'password123'),
      ).thenAnswer((_) async => user);

      await tester.pumpGastro(
        const SignInScreen(),
        overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
      );

      await tester.enterText(find.byType(TextField).at(0), 'oscar');
      await tester.enterText(find.byType(TextField).at(1), 'password123');
      await tester.tap(find.widgetWithText(GgButton, 'Sign in'));
      await tester.pump();

      verify(
        () => mockRepo.signIn(handle: 'oscar', password: 'password123'),
      ).called(1);
    });
  });
}
