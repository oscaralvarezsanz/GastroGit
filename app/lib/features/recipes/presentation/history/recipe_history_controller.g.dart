// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'recipe_history_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$recipeHistoryControllerHash() =>
    r'4434983d787c970fc25ca4e63e1582297970ebf5';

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

abstract class _$RecipeHistoryController
    extends BuildlessAutoDisposeAsyncNotifier<RecipeHistoryState> {
  late final String owner;
  late final String slug;

  FutureOr<RecipeHistoryState> build(String owner, String slug);
}

/// Controller managing commit history fetching, branch filtering, main-line toggling, and commit inspection.
///
/// Copied from [RecipeHistoryController].
@ProviderFor(RecipeHistoryController)
const recipeHistoryControllerProvider = RecipeHistoryControllerFamily();

/// Controller managing commit history fetching, branch filtering, main-line toggling, and commit inspection.
///
/// Copied from [RecipeHistoryController].
class RecipeHistoryControllerFamily
    extends Family<AsyncValue<RecipeHistoryState>> {
  /// Controller managing commit history fetching, branch filtering, main-line toggling, and commit inspection.
  ///
  /// Copied from [RecipeHistoryController].
  const RecipeHistoryControllerFamily();

  /// Controller managing commit history fetching, branch filtering, main-line toggling, and commit inspection.
  ///
  /// Copied from [RecipeHistoryController].
  RecipeHistoryControllerProvider call(String owner, String slug) {
    return RecipeHistoryControllerProvider(owner, slug);
  }

  @override
  RecipeHistoryControllerProvider getProviderOverride(
    covariant RecipeHistoryControllerProvider provider,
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
  String? get name => r'recipeHistoryControllerProvider';
}

/// Controller managing commit history fetching, branch filtering, main-line toggling, and commit inspection.
///
/// Copied from [RecipeHistoryController].
class RecipeHistoryControllerProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          RecipeHistoryController,
          RecipeHistoryState
        > {
  /// Controller managing commit history fetching, branch filtering, main-line toggling, and commit inspection.
  ///
  /// Copied from [RecipeHistoryController].
  RecipeHistoryControllerProvider(String owner, String slug)
    : this._internal(
        () => RecipeHistoryController()
          ..owner = owner
          ..slug = slug,
        from: recipeHistoryControllerProvider,
        name: r'recipeHistoryControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$recipeHistoryControllerHash,
        dependencies: RecipeHistoryControllerFamily._dependencies,
        allTransitiveDependencies:
            RecipeHistoryControllerFamily._allTransitiveDependencies,
        owner: owner,
        slug: slug,
      );

  RecipeHistoryControllerProvider._internal(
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
  FutureOr<RecipeHistoryState> runNotifierBuild(
    covariant RecipeHistoryController notifier,
  ) {
    return notifier.build(owner, slug);
  }

  @override
  Override overrideWith(RecipeHistoryController Function() create) {
    return ProviderOverride(
      origin: this,
      override: RecipeHistoryControllerProvider._internal(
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
  AutoDisposeAsyncNotifierProviderElement<
    RecipeHistoryController,
    RecipeHistoryState
  >
  createElement() {
    return _RecipeHistoryControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeHistoryControllerProvider &&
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
mixin RecipeHistoryControllerRef
    on AutoDisposeAsyncNotifierProviderRef<RecipeHistoryState> {
  /// The parameter `owner` of this provider.
  String get owner;

  /// The parameter `slug` of this provider.
  String get slug;
}

class _RecipeHistoryControllerProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          RecipeHistoryController,
          RecipeHistoryState
        >
    with RecipeHistoryControllerRef {
  _RecipeHistoryControllerProviderElement(super.provider);

  @override
  String get owner => (origin as RecipeHistoryControllerProvider).owner;
  @override
  String get slug => (origin as RecipeHistoryControllerProvider).slug;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
