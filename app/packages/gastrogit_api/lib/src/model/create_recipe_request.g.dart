// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_recipe_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateRecipeRequestCWProxy {
  CreateRecipeRequest name(String name);

  CreateRecipeRequest description(String? description);

  CreateRecipeRequest visibility(RecipeVisibility visibility);

  CreateRecipeRequest initialCommitMessage(String? initialCommitMessage);

  CreateRecipeRequest initialSnapshot(RecipeSnapshot initialSnapshot);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateRecipeRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateRecipeRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateRecipeRequest call({
    String name,
    String? description,
    RecipeVisibility visibility,
    String? initialCommitMessage,
    RecipeSnapshot initialSnapshot,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateRecipeRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateRecipeRequest.copyWith.fieldName(...)`
class _$CreateRecipeRequestCWProxyImpl implements _$CreateRecipeRequestCWProxy {
  const _$CreateRecipeRequestCWProxyImpl(this._value);

  final CreateRecipeRequest _value;

  @override
  CreateRecipeRequest name(String name) => this(name: name);

  @override
  CreateRecipeRequest description(String? description) =>
      this(description: description);

  @override
  CreateRecipeRequest visibility(RecipeVisibility visibility) =>
      this(visibility: visibility);

  @override
  CreateRecipeRequest initialCommitMessage(String? initialCommitMessage) =>
      this(initialCommitMessage: initialCommitMessage);

  @override
  CreateRecipeRequest initialSnapshot(RecipeSnapshot initialSnapshot) =>
      this(initialSnapshot: initialSnapshot);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateRecipeRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateRecipeRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateRecipeRequest call({
    Object? name = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? visibility = const $CopyWithPlaceholder(),
    Object? initialCommitMessage = const $CopyWithPlaceholder(),
    Object? initialSnapshot = const $CopyWithPlaceholder(),
  }) {
    return CreateRecipeRequest(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
      visibility: visibility == const $CopyWithPlaceholder()
          ? _value.visibility
          // ignore: cast_nullable_to_non_nullable
          : visibility as RecipeVisibility,
      initialCommitMessage: initialCommitMessage == const $CopyWithPlaceholder()
          ? _value.initialCommitMessage
          // ignore: cast_nullable_to_non_nullable
          : initialCommitMessage as String?,
      initialSnapshot: initialSnapshot == const $CopyWithPlaceholder()
          ? _value.initialSnapshot
          // ignore: cast_nullable_to_non_nullable
          : initialSnapshot as RecipeSnapshot,
    );
  }
}

extension $CreateRecipeRequestCopyWith on CreateRecipeRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateRecipeRequest.copyWith(...)` or like so:`instanceOfCreateRecipeRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateRecipeRequestCWProxy get copyWith =>
      _$CreateRecipeRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateRecipeRequest _$CreateRecipeRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateRecipeRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['name', 'visibility', 'initialSnapshot'],
      );
      final val = CreateRecipeRequest(
        name: $checkedConvert('name', (v) => v as String),
        description: $checkedConvert('description', (v) => v as String?),
        visibility: $checkedConvert(
          'visibility',
          (v) => $enumDecode(_$RecipeVisibilityEnumMap, v),
        ),
        initialCommitMessage: $checkedConvert(
          'initialCommitMessage',
          (v) => v as String? ?? 'Initial recipe',
        ),
        initialSnapshot: $checkedConvert(
          'initialSnapshot',
          (v) => RecipeSnapshot.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreateRecipeRequestToJson(
  CreateRecipeRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'description': ?instance.description,
  'visibility': _$RecipeVisibilityEnumMap[instance.visibility]!,
  'initialCommitMessage': ?instance.initialCommitMessage,
  'initialSnapshot': instance.initialSnapshot.toJson(),
};

const _$RecipeVisibilityEnumMap = {
  RecipeVisibility.PUBLIC: 'PUBLIC',
  RecipeVisibility.PRIVATE: 'PRIVATE',
};
