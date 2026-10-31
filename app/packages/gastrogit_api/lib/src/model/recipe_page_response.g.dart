// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_page_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RecipePageResponseCWProxy {
  RecipePageResponse items(List<RecipeSummaryResponse> items);

  RecipePageResponse nextCursor(String? nextCursor);

  RecipePageResponse hasMore(bool hasMore);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecipePageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecipePageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RecipePageResponse call({
    List<RecipeSummaryResponse> items,
    String? nextCursor,
    bool hasMore,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRecipePageResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRecipePageResponse.copyWith.fieldName(...)`
class _$RecipePageResponseCWProxyImpl implements _$RecipePageResponseCWProxy {
  const _$RecipePageResponseCWProxyImpl(this._value);

  final RecipePageResponse _value;

  @override
  RecipePageResponse items(List<RecipeSummaryResponse> items) =>
      this(items: items);

  @override
  RecipePageResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  RecipePageResponse hasMore(bool hasMore) => this(hasMore: hasMore);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecipePageResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecipePageResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RecipePageResponse call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
    Object? hasMore = const $CopyWithPlaceholder(),
  }) {
    return RecipePageResponse(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<RecipeSummaryResponse>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
      hasMore: hasMore == const $CopyWithPlaceholder()
          ? _value.hasMore
          // ignore: cast_nullable_to_non_nullable
          : hasMore as bool,
    );
  }
}

extension $RecipePageResponseCopyWith on RecipePageResponse {
  /// Returns a callable class that can be used as follows: `instanceOfRecipePageResponse.copyWith(...)` or like so:`instanceOfRecipePageResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RecipePageResponseCWProxy get copyWith =>
      _$RecipePageResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecipePageResponse _$RecipePageResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RecipePageResponse', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'hasMore']);
      final val = RecipePageResponse(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    RecipeSummaryResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
        hasMore: $checkedConvert('hasMore', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$RecipePageResponseToJson(RecipePageResponse instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': ?instance.nextCursor,
      'hasMore': instance.hasMore,
    };
