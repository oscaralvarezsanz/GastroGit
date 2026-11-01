// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'chef_profile_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$chefProfileControllerHash() =>
    r'0ef55134e67d3d42e19e2276530e803d26d2ebc4';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$ChefProfileController
    extends BuildlessAutoDisposeAsyncNotifier<ChefProfileState> {
  late final String? handle;

  FutureOr<ChefProfileState> build([String? handle]);
}

/// Controller managing chef profile state, pagination, and visibility filtering.
///
/// When [handle] is null, fetches the authenticated chef's own profile and recipes.
/// When [handle] is provided, fetches the public profile and public recipes for that chef.
///
/// Copied from [ChefProfileController].
@ProviderFor(ChefProfileController)
const chefProfileControllerProvider = ChefProfileControllerFamily();

/// Controller managing chef profile state, pagination, and visibility filtering.
///
/// When [handle] is null, fetches the authenticated chef's own profile and recipes.
/// When [handle] is provided, fetches the public profile and public recipes for that chef.
///
/// Copied from [ChefProfileController].
class ChefProfileControllerFamily extends Family<AsyncValue<ChefProfileState>> {
  /// Controller managing chef profile state, pagination, and visibility filtering.
  ///
  /// When [handle] is null, fetches the authenticated chef's own profile and recipes.
  /// When [handle] is provided, fetches the public profile and public recipes for that chef.
  ///
  /// Copied from [ChefProfileController].
  const ChefProfileControllerFamily();

  /// Controller managing chef profile state, pagination, and visibility filtering.
  ///
  /// When [handle] is null, fetches the authenticated chef's own profile and recipes.
  /// When [handle] is provided, fetches the public profile and public recipes for that chef.
  ///
  /// Copied from [ChefProfileController].
  ChefProfileControllerProvider call([String? handle]) {
    return ChefProfileControllerProvider(handle);
  }

  @override
  ChefProfileControllerProvider getProviderOverride(
    covariant ChefProfileControllerProvider provider,
  ) {
    return call(provider.handle);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'chefProfileControllerProvider';
}

/// Controller managing chef profile state, pagination, and visibility filtering.
///
/// When [handle] is null, fetches the authenticated chef's own profile and recipes.
/// When [handle] is provided, fetches the public profile and public recipes for that chef.
///
/// Copied from [ChefProfileController].
class ChefProfileControllerProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          ChefProfileController,
          ChefProfileState
        > {
  /// Controller managing chef profile state, pagination, and visibility filtering.
  ///
  /// When [handle] is null, fetches the authenticated chef's own profile and recipes.
  /// When [handle] is provided, fetches the public profile and public recipes for that chef.
  ///
  /// Copied from [ChefProfileController].
  ChefProfileControllerProvider([String? handle])
    : this._internal(
        () => ChefProfileController()..handle = handle,
        from: chefProfileControllerProvider,
        name: r'chefProfileControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$chefProfileControllerHash,
        dependencies: ChefProfileControllerFamily._dependencies,
        allTransitiveDependencies:
            ChefProfileControllerFamily._allTransitiveDependencies,
        handle: handle,
      );

  ChefProfileControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.handle,
  }) : super.internal();

  final String? handle;

  @override
  FutureOr<ChefProfileState> runNotifierBuild(
    covariant ChefProfileController notifier,
  ) {
    return notifier.build(handle);
  }

  @override
  Override overrideWith(ChefProfileController Function() create) {
    return ProviderOverride(
      origin: this,
      override: ChefProfileControllerProvider._internal(
        () => create()..handle = handle,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        handle: handle,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<
    ChefProfileController,
    ChefProfileState
  >
  createElement() {
    return _ChefProfileControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ChefProfileControllerProvider && other.handle == handle;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, handle.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ChefProfileControllerRef
    on AutoDisposeAsyncNotifierProviderRef<ChefProfileState> {
  /// The parameter `handle` of this provider.
  String? get handle;
}

class _ChefProfileControllerProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          ChefProfileController,
          ChefProfileState
        >
    with ChefProfileControllerRef {
  _ChefProfileControllerProviderElement(super.provider);

  @override
  String? get handle => (origin as ChefProfileControllerProvider).handle;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
