// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'recipe_detail_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$recipeDetailControllerHash() =>
    r'f65c44913fc8bda37d463bbeebdb99bd7ed3b5a4';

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

abstract class _$RecipeDetailController
    extends BuildlessAutoDisposeAsyncNotifier<RecipeDetailState> {
  late final String owner;
  late final String slug;
  late final String? branch;

  FutureOr<RecipeDetailState> build(
    String owner,
    String slug, [
    String? branch,
  ]);
}

/// Controller managing RecipeDetail, active branch head commit, display scaling and mutations.
///
/// Copied from [RecipeDetailController].
@ProviderFor(RecipeDetailController)
const recipeDetailControllerProvider = RecipeDetailControllerFamily();

/// Controller managing RecipeDetail, active branch head commit, display scaling and mutations.
///
/// Copied from [RecipeDetailController].
class RecipeDetailControllerFamily
    extends Family<AsyncValue<RecipeDetailState>> {
  /// Controller managing RecipeDetail, active branch head commit, display scaling and mutations.
  ///
  /// Copied from [RecipeDetailController].
  const RecipeDetailControllerFamily();

  /// Controller managing RecipeDetail, active branch head commit, display scaling and mutations.
  ///
  /// Copied from [RecipeDetailController].
  RecipeDetailControllerProvider call(
    String owner,
    String slug, [
    String? branch,
  ]) {
    return RecipeDetailControllerProvider(owner, slug, branch);
  }

  @override
  RecipeDetailControllerProvider getProviderOverride(
    covariant RecipeDetailControllerProvider provider,
  ) {
    return call(provider.owner, provider.slug, provider.branch);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'recipeDetailControllerProvider';
}

/// Controller managing RecipeDetail, active branch head commit, display scaling and mutations.
///
/// Copied from [RecipeDetailController].
class RecipeDetailControllerProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          RecipeDetailController,
          RecipeDetailState
        > {
  /// Controller managing RecipeDetail, active branch head commit, display scaling and mutations.
  ///
  /// Copied from [RecipeDetailController].
  RecipeDetailControllerProvider(String owner, String slug, [String? branch])
    : this._internal(
        () => RecipeDetailController()
          ..owner = owner
          ..slug = slug
          ..branch = branch,
        from: recipeDetailControllerProvider,
        name: r'recipeDetailControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$recipeDetailControllerHash,
        dependencies: RecipeDetailControllerFamily._dependencies,
        allTransitiveDependencies:
            RecipeDetailControllerFamily._allTransitiveDependencies,
        owner: owner,
        slug: slug,
        branch: branch,
      );

  RecipeDetailControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.owner,
    required this.slug,
    required this.branch,
  }) : super.internal();

  final String owner;
  final String slug;
  final String? branch;

  @override
  FutureOr<RecipeDetailState> runNotifierBuild(
    covariant RecipeDetailController notifier,
  ) {
    return notifier.build(owner, slug, branch);
  }

  @override
  Override overrideWith(RecipeDetailController Function() create) {
    return ProviderOverride(
      origin: this,
      override: RecipeDetailControllerProvider._internal(
        () => create()
          ..owner = owner
          ..slug = slug
          ..branch = branch,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        owner: owner,
        slug: slug,
        branch: branch,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<
    RecipeDetailController,
    RecipeDetailState
  >
  createElement() {
    return _RecipeDetailControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeDetailControllerProvider &&
        other.owner == owner &&
        other.slug == slug &&
        other.branch == branch;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, owner.hashCode);
    hash = _SystemHash.combine(hash, slug.hashCode);
    hash = _SystemHash.combine(hash, branch.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin RecipeDetailControllerRef
    on AutoDisposeAsyncNotifierProviderRef<RecipeDetailState> {
  /// The parameter `owner` of this provider.
  String get owner;

  /// The parameter `slug` of this provider.
  String get slug;

  /// The parameter `branch` of this provider.
  String? get branch;
}

class _RecipeDetailControllerProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          RecipeDetailController,
          RecipeDetailState
        >
    with RecipeDetailControllerRef {
  _RecipeDetailControllerProviderElement(super.provider);

  @override
  String get owner => (origin as RecipeDetailControllerProvider).owner;
  @override
  String get slug => (origin as RecipeDetailControllerProvider).slug;
  @override
  String? get branch => (origin as RecipeDetailControllerProvider).branch;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
