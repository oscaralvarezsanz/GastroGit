import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/sign_up_screen.dart';
import 'package:mocktail/mocktail.dart';
import '../../../helpers/pump_app.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;

  setUp(() {
    mockRepo = MockAuthRepository();
  });

  group('SignUpScreen', () {
    testWidgets(
      'submitting invalid handle shows inline error without calling API',
      (tester) async {
        await tester.pumpGastro(
          const SignUpScreen(),
          overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
        );

        await tester.enterText(
          find.byType(TextField).at(0),
          'ab',
        ); // invalid length
        await tester.enterText(find.byType(TextField).at(2), 'password123');
        await tester.tap(find.widgetWithText(GgButton, 'Create account'));
        await tester.pumpAndSettle();

        expect(
          find.text('Handle must be at least 3 characters'),
          findsOneWidget,
        );
        verifyNever(
          () => mockRepo.signUp(
            handle: any(named: 'handle'),
            displayName: any(named: 'displayName'),
            password: any(named: 'password'),
          ),
        );
      },
    );

    testWidgets(
      'shows inline handle error when handle is conflict (RESOURCE_CONFLICT)',
      (tester) async {
        when(
          () => mockRepo.signUp(
            handle: 'existinguser',
            displayName: any(named: 'displayName'),
            password: 'password123',
          ),
        ).thenThrow(const ConflictFailure('That handle is already taken'));

        await tester.pumpGastro(
          const SignUpScreen(),
          overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
        );

        await tester.enterText(find.byType(TextField).at(0), 'existinguser');
        await tester.enterText(find.byType(TextField).at(2), 'password123');
        await tester.tap(find.widgetWithText(GgButton, 'Create account'));
        await tester.pumpAndSettle();

        expect(find.text('That handle is already taken'), findsOneWidget);
      },
    );

    testWidgets('successful sign up invokes repo', (tester) async {
      final user = AuthenticatedUser(
        id: 'u-1',
        handle: 'newchef',
        displayName: 'Chef New',
        createdAt: DateTime(2026),
      );
      when(
        () => mockRepo.signUp(
          handle: 'newchef',
          displayName: 'Chef New',
          password: 'password123',
        ),
      ).thenAnswer((_) async => user);

      await tester.pumpGastro(
        const SignUpScreen(),
        overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
      );

      await tester.enterText(find.byType(TextField).at(0), 'newchef');
      await tester.enterText(find.byType(TextField).at(1), 'Chef New');
      await tester.enterText(find.byType(TextField).at(2), 'password123');
      await tester.tap(find.widgetWithText(GgButton, 'Create account'));
      await tester.pump();

      verify(
        () => mockRepo.signUp(
          handle: 'newchef',
          displayName: 'Chef New',
          password: 'password123',
        ),
      ).called(1);
    });
  });
}
