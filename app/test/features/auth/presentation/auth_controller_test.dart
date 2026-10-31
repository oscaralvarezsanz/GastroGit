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

  final testUser = AuthenticatedUser(
    id: '123e4567-e89b-12d3-a456-426614174000',
    handle: 'oscar',
    displayName: 'Oscar Álvarez',
    email: 'oscar@gastrogit.com',
    createdAt: DateTime.utc(2026, 10, 22),
  );

  setUp(() {
    mockRepo = MockAuthRepository();
    // Default restoreSession behavior for tests
    when(
      () => mockRepo.restoreSession(),
    ).thenAnswer((_) async => const AuthState.guest());

    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
    );
  });

  tearDown(() => container.dispose());

  group('AuthController', () {
    test(
      'restoreSession updates state from initializing to authenticated',
      () async {
        when(
          () => mockRepo.restoreSession(),
        ).thenAnswer((_) async => AuthState.authenticated(user: testUser));

        final controller = container.read(authControllerProvider.notifier);
        await controller.restoreSession();

        expect(
          container.read(authControllerProvider),
          AuthState.authenticated(user: testUser),
        );
      },
    );

    test('signIn updates state to authenticated user', () async {
      when(
        () => mockRepo.signIn(handle: 'oscar', password: 'password123'),
      ).thenAnswer((_) async => testUser);

      final controller = container.read(authControllerProvider.notifier);
      await controller.signIn(handle: 'oscar', password: 'password123');

      expect(
        container.read(authControllerProvider),
        AuthState.authenticated(user: testUser),
      );
    });

    test('signUp updates state to authenticated user', () async {
      when(
        () => mockRepo.signUp(
          handle: 'oscar',
          displayName: 'Oscar Álvarez',
          password: 'password123',
        ),
      ).thenAnswer((_) async => testUser);

      final controller = container.read(authControllerProvider.notifier);
      await controller.signUp(
        handle: 'oscar',
        displayName: 'Oscar Álvarez',
        password: 'password123',
      );

      expect(
        container.read(authControllerProvider),
        AuthState.authenticated(user: testUser),
      );
    });

    test('signOut transitions state to guest', () async {
      when(() => mockRepo.signOut()).thenAnswer((_) async {});

      final controller = container.read(authControllerProvider.notifier);
      controller.setAuthenticated(handle: 'oscar', user: testUser);
      expect(container.read(authControllerProvider).isAuthenticated, isTrue);

      await controller.signOut();

      expect(container.read(authControllerProvider), const AuthState.guest());
    });

    test('deleteAccount calls repo and transitions state to guest', () async {
      when(() => mockRepo.deleteAccount()).thenAnswer((_) async {});

      final controller = container.read(authControllerProvider.notifier);
      controller.setAuthenticated(handle: 'oscar', user: testUser);

      await controller.deleteAccount();

      verify(() => mockRepo.deleteAccount()).called(1);
      expect(container.read(authControllerProvider), const AuthState.guest());
    });

    test('handleSessionExpired sets state to guest', () {
      final controller = container.read(authControllerProvider.notifier);
      controller.setAuthenticated(handle: 'oscar', user: testUser);

      controller.handleSessionExpired();

      expect(container.read(authControllerProvider), const AuthState.guest());
    });

    test('handleSessionCompromised sets state to guest and notifies flag', () {
      final controller = container.read(authControllerProvider.notifier);
      controller.setAuthenticated(handle: 'oscar', user: testUser);

      controller.handleSessionCompromised();

      expect(container.read(authControllerProvider), const AuthState.guest());
      expect(controller.wasSessionCompromised, isTrue);
      controller.clearCompromisedFlag();
      expect(controller.wasSessionCompromised, isFalse);
    });
  });
}
