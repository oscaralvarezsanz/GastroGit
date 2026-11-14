// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'recipe_editor_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$recipeEditorControllerHash() =>
    r'0957f3b1172f8a52de96f3934494645582f85eda';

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

abstract class _$RecipeEditorController
    extends BuildlessAutoDisposeAsyncNotifier<RecipeEditorState> {
  late final RecipeEditorArgs args;

  FutureOr<RecipeEditorState> build(RecipeEditorArgs args);
}

/// Riverpod family notifier managing create recipe and edit iteration (ADR-011, ADR-016, ADR-019).
///
/// Copied from [RecipeEditorController].
@ProviderFor(RecipeEditorController)
const recipeEditorControllerProvider = RecipeEditorControllerFamily();

/// Riverpod family notifier managing create recipe and edit iteration (ADR-011, ADR-016, ADR-019).
///
/// Copied from [RecipeEditorController].
class RecipeEditorControllerFamily
    extends Family<AsyncValue<RecipeEditorState>> {
  /// Riverpod family notifier managing create recipe and edit iteration (ADR-011, ADR-016, ADR-019).
  ///
  /// Copied from [RecipeEditorController].
  const RecipeEditorControllerFamily();

  /// Riverpod family notifier managing create recipe and edit iteration (ADR-011, ADR-016, ADR-019).
  ///
  /// Copied from [RecipeEditorController].
  RecipeEditorControllerProvider call(RecipeEditorArgs args) {
    return RecipeEditorControllerProvider(args);
  }

  @override
  RecipeEditorControllerProvider getProviderOverride(
    covariant RecipeEditorControllerProvider provider,
  ) {
    return call(provider.args);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'recipeEditorControllerProvider';
}

/// Riverpod family notifier managing create recipe and edit iteration (ADR-011, ADR-016, ADR-019).
///
/// Copied from [RecipeEditorController].
class RecipeEditorControllerProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          RecipeEditorController,
          RecipeEditorState
        > {
  /// Riverpod family notifier managing create recipe and edit iteration (ADR-011, ADR-016, ADR-019).
  ///
  /// Copied from [RecipeEditorController].
  RecipeEditorControllerProvider(RecipeEditorArgs args)
    : this._internal(
        () => RecipeEditorController()..args = args,
        from: recipeEditorControllerProvider,
        name: r'recipeEditorControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$recipeEditorControllerHash,
        dependencies: RecipeEditorControllerFamily._dependencies,
        allTransitiveDependencies:
            RecipeEditorControllerFamily._allTransitiveDependencies,
        args: args,
      );

  RecipeEditorControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.args,
  }) : super.internal();

  final RecipeEditorArgs args;

  @override
  FutureOr<RecipeEditorState> runNotifierBuild(
    covariant RecipeEditorController notifier,
  ) {
    return notifier.build(args);
  }

  @override
  Override overrideWith(RecipeEditorController Function() create) {
    return ProviderOverride(
      origin: this,
      override: RecipeEditorControllerProvider._internal(
        () => create()..args = args,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        args: args,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<
    RecipeEditorController,
    RecipeEditorState
  >
  createElement() {
    return _RecipeEditorControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeEditorControllerProvider && other.args == args;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, args.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin RecipeEditorControllerRef
    on AutoDisposeAsyncNotifierProviderRef<RecipeEditorState> {
  /// The parameter `args` of this provider.
  RecipeEditorArgs get args;
}

class _RecipeEditorControllerProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          RecipeEditorController,
          RecipeEditorState
        >
    with RecipeEditorControllerRef {
  _RecipeEditorControllerProviderElement(super.provider);

  @override
  RecipeEditorArgs get args => (origin as RecipeEditorControllerProvider).args;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
