// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'blocked_chefs_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$blockedChefsControllerHash() =>
    r'887c2bd185ff283c66ed79153410d7db4e8c5850';

/// Manages the authenticated user's list of blocked chefs and block/unblock mutations.
///
/// Copied from [BlockedChefsController].
@ProviderFor(BlockedChefsController)
final blockedChefsControllerProvider =
    AutoDisposeAsyncNotifierProvider<
      BlockedChefsController,
      List<ChefProfile>
    >.internal(
      BlockedChefsController.new,
      name: r'blockedChefsControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$blockedChefsControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$BlockedChefsController = AutoDisposeAsyncNotifier<List<ChefProfile>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
