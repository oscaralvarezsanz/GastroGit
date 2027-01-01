// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'media_upload_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$mediaImageProcessorHash() =>
    r'0e5ee4b8e72e4e34c6c2254352aebe0e2f32807d';

/// Provides the platform-specific [MediaImageProcessor].
///
/// Copied from [mediaImageProcessor].
@ProviderFor(mediaImageProcessor)
final mediaImageProcessorProvider = Provider<MediaImageProcessor>.internal(
  mediaImageProcessor,
  name: r'mediaImageProcessorProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$mediaImageProcessorHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MediaImageProcessorRef = ProviderRef<MediaImageProcessor>;
String _$mediaUploadServiceHash() =>
    r'68276d490a0d1d2ac7e8fb9bd342fe6db602c19f';

/// Provides the [MediaUploadService] using a dedicated bare [Dio] instance
/// without GastroGit auth, cache, or retry interceptors.
///
/// Copied from [mediaUploadService].
@ProviderFor(mediaUploadService)
final mediaUploadServiceProvider = Provider<MediaUploadService>.internal(
  mediaUploadService,
  name: r'mediaUploadServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$mediaUploadServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MediaUploadServiceRef = ProviderRef<MediaUploadService>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
