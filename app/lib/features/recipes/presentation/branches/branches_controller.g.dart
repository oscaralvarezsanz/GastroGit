// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'branches_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$branchesControllerHash() =>
    r'fa9b4a0981b3693090c34b5c6f2543cba58304da';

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

abstract class _$BranchesController
    extends BuildlessAutoDisposeAsyncNotifier<List<BranchView>> {
  late final String owner;
  late final String slug;

  FutureOr<List<BranchView>> build(String owner, String slug);
}

/// Riverpod controller managing branch listing, creation, and deletion for a recipe (ADR-012, ADR-019).
///
/// Copied from [BranchesController].
@ProviderFor(BranchesController)
const branchesControllerProvider = BranchesControllerFamily();

/// Riverpod controller managing branch listing, creation, and deletion for a recipe (ADR-012, ADR-019).
///
/// Copied from [BranchesController].
class BranchesControllerFamily extends Family<AsyncValue<List<BranchView>>> {
  /// Riverpod controller managing branch listing, creation, and deletion for a recipe (ADR-012, ADR-019).
  ///
  /// Copied from [BranchesController].
  const BranchesControllerFamily();

  /// Riverpod controller managing branch listing, creation, and deletion for a recipe (ADR-012, ADR-019).
  ///
  /// Copied from [BranchesController].
  BranchesControllerProvider call(String owner, String slug) {
    return BranchesControllerProvider(owner, slug);
  }

  @override
  BranchesControllerProvider getProviderOverride(
    covariant BranchesControllerProvider provider,
  ) {
    return call(provider.owner, provider.slug);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'branchesControllerProvider';
}

/// Riverpod controller managing branch listing, creation, and deletion for a recipe (ADR-012, ADR-019).
///
/// Copied from [BranchesController].
class BranchesControllerProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          BranchesController,
          List<BranchView>
        > {
  /// Riverpod controller managing branch listing, creation, and deletion for a recipe (ADR-012, ADR-019).
  ///
  /// Copied from [BranchesController].
  BranchesControllerProvider(String owner, String slug)
    : this._internal(
        () => BranchesController()
          ..owner = owner
          ..slug = slug,
        from: branchesControllerProvider,
        name: r'branchesControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$branchesControllerHash,
        dependencies: BranchesControllerFamily._dependencies,
        allTransitiveDependencies:
            BranchesControllerFamily._allTransitiveDependencies,
        owner: owner,
        slug: slug,
      );

  BranchesControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.owner,
    required this.slug,
  }) : super.internal();

  final String owner;
  final String slug;

  @override
  FutureOr<List<BranchView>> runNotifierBuild(
    covariant BranchesController notifier,
  ) {
    return notifier.build(owner, slug);
  }

  @override
  Override overrideWith(BranchesController Function() create) {
    return ProviderOverride(
      origin: this,
      override: BranchesControllerProvider._internal(
        () => create()
          ..owner = owner
          ..slug = slug,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        owner: owner,
        slug: slug,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<BranchesController, List<BranchView>>
  createElement() {
    return _BranchesControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BranchesControllerProvider &&
        other.owner == owner &&
        other.slug == slug;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, owner.hashCode);
    hash = _SystemHash.combine(hash, slug.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin BranchesControllerRef
    on AutoDisposeAsyncNotifierProviderRef<List<BranchView>> {
  /// The parameter `owner` of this provider.
  String get owner;

  /// The parameter `slug` of this provider.
  String get slug;
}

class _BranchesControllerProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          BranchesController,
          List<BranchView>
        >
    with BranchesControllerRef {
  _BranchesControllerProviderElement(super.provider);

  @override
  String get owner => (origin as BranchesControllerProvider).owner;
  @override
  String get slug => (origin as BranchesControllerProvider).slug;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
