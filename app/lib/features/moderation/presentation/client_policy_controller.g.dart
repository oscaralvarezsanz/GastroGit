// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'client_policy_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$clientPolicyHash() => r'6d15e65a9cfe883f3533d831466d8302c3021aa4';

/// Fetches and caches the backend client policy (`GET /api/v1/meta/client-policy`).
///
/// Resolves to `null` on network or server errors so callers fail open.
///
/// Copied from [clientPolicy].
@ProviderFor(clientPolicy)
final clientPolicyProvider = FutureProvider<ClientPolicyModel?>.internal(
  clientPolicy,
  name: r'clientPolicyProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$clientPolicyHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ClientPolicyRef = FutureProviderRef<ClientPolicyModel?>;
String _$mediaEnabledHash() => r'd09ddc1655313405b692fe39d237b7cfb4e84906';

/// Exposes whether object-storage media features are enabled by backend policy.
///
/// Defaults to `false` while loading or when the policy request fails.
///
/// Copied from [mediaEnabled].
@ProviderFor(mediaEnabled)
final mediaEnabledProvider = Provider<bool>.internal(
  mediaEnabled,
  name: r'mediaEnabledProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$mediaEnabledHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MediaEnabledRef = ProviderRef<bool>;
String _$clientPolicyControllerHash() =>
    r'18e0d0bf26b90f7a04d020f4c1a7729e04d6377f';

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
