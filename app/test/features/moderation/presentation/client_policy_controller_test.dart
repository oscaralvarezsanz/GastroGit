import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/moderation/data/moderation_repository.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:logging/logging.dart';
import 'package:mocktail/mocktail.dart';

class _MockModerationRepository extends Mock implements ModerationRepository {}

void main() {
  const testEnv = AppEnvironment(
    apiBaseUrl: 'http://localhost:8080',
    envName: EnvName.local,
    logLevel: Level.INFO,
  );

  late _MockModerationRepository mockRepo;

  setUp(() {
    mockRepo = _MockModerationRepository();
  });

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        environmentProvider.overrideWithValue(testEnv),
        moderationRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('mediaEnabledProvider & ClientPolicyController', () {
    test('mediaEnabledProvider defaults to false while loading', () async {
      final completer = Completer<Result<ClientPolicyModel, AppFailure>>();
      when(
        () => mockRepo.getClientPolicy(),
      ).thenAnswer((_) => completer.future);

      final container = createContainer();
      final sub = container.listen(mediaEnabledProvider, (_, _) {});
      addTearDown(sub.close);

      expect(container.read(mediaEnabledProvider), isFalse);

      completer.complete(
        const Ok(
          ClientPolicyModel(
            apiVersion: '1.0.0',
            minSupportedAppVersion: '1.0.0',
            latestAppVersion: '1.0.0',
            mediaEnabled: true,
          ),
        ),
      );
      await container.read(clientPolicyControllerProvider.future);
      expect(container.read(mediaEnabledProvider), isTrue);
    });

    test(
      'mediaEnabledProvider exposes true when policy has mediaEnabled true',
      () async {
        when(() => mockRepo.getClientPolicy()).thenAnswer(
          (_) async => const Ok(
            ClientPolicyModel(
              apiVersion: '1.0.0',
              minSupportedAppVersion: '1.0.0',
              latestAppVersion: '1.2.0',
              mediaEnabled: true,
            ),
          ),
        );

        final container = createContainer();
        final sub = container.listen(mediaEnabledProvider, (_, _) {});
        addTearDown(sub.close);

        final compat = await container.read(
          clientPolicyControllerProvider.future,
        );
        expect(compat, const ClientCompatibilityState.compatible());
        expect(container.read(mediaEnabledProvider), isTrue);
        verify(() => mockRepo.getClientPolicy()).called(1);
      },
    );

    test('mediaEnabledProvider exposes false on repository error', () async {
      when(
        () => mockRepo.getClientPolicy(),
      ).thenAnswer((_) async => const Err(NetworkFailure()));

      final container = createContainer();
      final sub = container.listen(mediaEnabledProvider, (_, _) {});
      addTearDown(sub.close);

      final compat = await container.read(
        clientPolicyControllerProvider.future,
      );
      expect(compat, const ClientCompatibilityState.compatible());
      expect(container.read(mediaEnabledProvider), isFalse);
    });

    test(
      'retry refreshes mediaEnabledProvider alongside compatibility state',
      () async {
        var enabled = false;
        when(() => mockRepo.getClientPolicy()).thenAnswer(
          (_) async => Ok(
            ClientPolicyModel(
              apiVersion: '1.0.0',
              minSupportedAppVersion: '2.0.0',
              latestAppVersion: '2.1.0',
              mediaEnabled: enabled,
            ),
          ),
        );

        final container = createContainer();
        final sub = container.listen(mediaEnabledProvider, (_, _) {});
        addTearDown(sub.close);

        final first = await container.read(
          clientPolicyControllerProvider.future,
        );
        expect(first, isA<ClientUpdateRequired>());
        expect(container.read(mediaEnabledProvider), isFalse);

        enabled = true;
        await container.read(clientPolicyControllerProvider.notifier).retry();

        expect(container.read(mediaEnabledProvider), isTrue);
      },
    );
  });
}
