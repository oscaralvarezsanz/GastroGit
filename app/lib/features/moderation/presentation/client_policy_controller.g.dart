// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'client_policy_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$clientPolicyControllerHash() =>
    r'bb2f41c324f2d7ad672528b14b1d484ae493e5ca';

/// Evaluates whether the running app version meets the backend minimum-supported
/// version policy (`GET /api/v1/meta/client-policy`).
///
/// Fails open on network or server errors so offline recipe browsing is never blocked.
///
/// Copied from [ClientPolicyController].
@ProviderFor(ClientPolicyController)
final clientPolicyControllerProvider =
    AsyncNotifierProvider<
      ClientPolicyController,
      ClientCompatibilityState
    >.internal(
      ClientPolicyController.new,
      name: r'clientPolicyControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$clientPolicyControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ClientPolicyController = AsyncNotifier<ClientCompatibilityState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
