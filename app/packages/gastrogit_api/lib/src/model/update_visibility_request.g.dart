// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_visibility_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdateVisibilityRequestCWProxy {
  UpdateVisibilityRequest visibility(RecipeVisibility visibility);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateVisibilityRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateVisibilityRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateVisibilityRequest call({RecipeVisibility visibility});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUpdateVisibilityRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUpdateVisibilityRequest.copyWith.fieldName(...)`
class _$UpdateVisibilityRequestCWProxyImpl
    implements _$UpdateVisibilityRequestCWProxy {
  const _$UpdateVisibilityRequestCWProxyImpl(this._value);

  final UpdateVisibilityRequest _value;

  @override
  UpdateVisibilityRequest visibility(RecipeVisibility visibility) =>
      this(visibility: visibility);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateVisibilityRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateVisibilityRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateVisibilityRequest call({
    Object? visibility = const $CopyWithPlaceholder(),
  }) {
    return UpdateVisibilityRequest(
      visibility: visibility == const $CopyWithPlaceholder()
          ? _value.visibility
          // ignore: cast_nullable_to_non_nullable
          : visibility as RecipeVisibility,
    );
  }
}

extension $UpdateVisibilityRequestCopyWith on UpdateVisibilityRequest {
  /// Returns a callable class that can be used as follows: `instanceOfUpdateVisibilityRequest.copyWith(...)` or like so:`instanceOfUpdateVisibilityRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UpdateVisibilityRequestCWProxy get copyWith =>
      _$UpdateVisibilityRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateVisibilityRequest _$UpdateVisibilityRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UpdateVisibilityRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['visibility']);
  final val = UpdateVisibilityRequest(
    visibility: $checkedConvert(
      'visibility',
      (v) => $enumDecode(_$RecipeVisibilityEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$UpdateVisibilityRequestToJson(
  UpdateVisibilityRequest instance,
) => <String, dynamic>{
  'visibility': _$RecipeVisibilityEnumMap[instance.visibility]!,
};

const _$RecipeVisibilityEnumMap = {
  RecipeVisibility.PUBLIC: 'PUBLIC',
  RecipeVisibility.PRIVATE: 'PRIVATE',
};
