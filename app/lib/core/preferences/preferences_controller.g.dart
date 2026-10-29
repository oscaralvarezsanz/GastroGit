// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'preferences_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$sharedPreferencesHash() => r'f1e6f80b446d1aade8bd7d2b33e38c9f1777275c';

/// Provides access to the platform [SharedPreferences] instance.
///
/// Must be overridden in [ProviderScope] at bootstrap.
///
/// Copied from [sharedPreferences].
@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = Provider<SharedPreferences>.internal(
  sharedPreferences,
  name: r'sharedPreferencesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$sharedPreferencesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SharedPreferencesRef = ProviderRef<SharedPreferences>;
String _$preferencesControllerHash() =>
    r'64457ef5f77384b186a9d1f54d996552594b2540';

/// Manages persisted application preferences (theme mode and locale override).
///
/// Copied from [PreferencesController].
@ProviderFor(PreferencesController)
final preferencesControllerProvider =
    NotifierProvider<PreferencesController, AppPreferences>.internal(
      PreferencesController.new,
      name: r'preferencesControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$preferencesControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$PreferencesController = Notifier<AppPreferences>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
