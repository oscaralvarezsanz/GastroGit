// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'commit_detail_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$commitDetailControllerHash() =>
    r'a7c92dc0fe4242bd35ad6ac65ef444a7746c840c';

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

abstract class _$CommitDetailController
    extends BuildlessAutoDisposeAsyncNotifier<CommitDetailState> {
  late final String owner;
  late final String slug;
  late final String hash;

  FutureOr<CommitDetailState> build(String owner, String slug, String hash);
}

/// Controller managing historical CommitDetail, parent commit diffing, and snapshot scaling.
///
/// Copied from [CommitDetailController].
@ProviderFor(CommitDetailController)
const commitDetailControllerProvider = CommitDetailControllerFamily();

/// Controller managing historical CommitDetail, parent commit diffing, and snapshot scaling.
///
/// Copied from [CommitDetailController].
class CommitDetailControllerFamily
    extends Family<AsyncValue<CommitDetailState>> {
  /// Controller managing historical CommitDetail, parent commit diffing, and snapshot scaling.
  ///
  /// Copied from [CommitDetailController].
  const CommitDetailControllerFamily();

  /// Controller managing historical CommitDetail, parent commit diffing, and snapshot scaling.
  ///
  /// Copied from [CommitDetailController].
  CommitDetailControllerProvider call(String owner, String slug, String hash) {
    return CommitDetailControllerProvider(owner, slug, hash);
  }

  @override
  CommitDetailControllerProvider getProviderOverride(
    covariant CommitDetailControllerProvider provider,
  ) {
    return call(provider.owner, provider.slug, provider.hash);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'commitDetailControllerProvider';
}

/// Controller managing historical CommitDetail, parent commit diffing, and snapshot scaling.
///
/// Copied from [CommitDetailController].
class CommitDetailControllerProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          CommitDetailController,
          CommitDetailState
        > {
  /// Controller managing historical CommitDetail, parent commit diffing, and snapshot scaling.
  ///
  /// Copied from [CommitDetailController].
  CommitDetailControllerProvider(String owner, String slug, String hash)
    : this._internal(
        () => CommitDetailController()
          ..owner = owner
          ..slug = slug
          ..hash = hash,
        from: commitDetailControllerProvider,
        name: r'commitDetailControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$commitDetailControllerHash,
        dependencies: CommitDetailControllerFamily._dependencies,
        allTransitiveDependencies:
            CommitDetailControllerFamily._allTransitiveDependencies,
        owner: owner,
        slug: slug,
        hash: hash,
      );

  CommitDetailControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.owner,
    required this.slug,
    required this.hash,
  }) : super.internal();

  final String owner;
  final String slug;
  final String hash;

  @override
  FutureOr<CommitDetailState> runNotifierBuild(
    covariant CommitDetailController notifier,
  ) {
    return notifier.build(owner, slug, hash);
  }

  @override
  Override overrideWith(CommitDetailController Function() create) {
    return ProviderOverride(
      origin: this,
      override: CommitDetailControllerProvider._internal(
        () => create()
          ..owner = owner
          ..slug = slug
          ..hash = hash,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        owner: owner,
        slug: slug,
        hash: hash,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<
    CommitDetailController,
    CommitDetailState
  >
  createElement() {
    return _CommitDetailControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CommitDetailControllerProvider &&
        other.owner == owner &&
        other.slug == slug &&
        other.hash == hash;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, owner.hashCode);
    hash = _SystemHash.combine(hash, slug.hashCode);
    hash = _SystemHash.combine(hash, hash.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CommitDetailControllerRef
    on AutoDisposeAsyncNotifierProviderRef<CommitDetailState> {
  /// The parameter `owner` of this provider.
  String get owner;

  /// The parameter `slug` of this provider.
  String get slug;

  /// The parameter `hash` of this provider.
  String get hash;
}

class _CommitDetailControllerProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          CommitDetailController,
          CommitDetailState
        >
    with CommitDetailControllerRef {
  _CommitDetailControllerProviderElement(super.provider);

  @override
  String get owner => (origin as CommitDetailControllerProvider).owner;
  @override
  String get slug => (origin as CommitDetailControllerProvider).slug;
  @override
  String get hash => (origin as CommitDetailControllerProvider).hash;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
