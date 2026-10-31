// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cooking_metadata.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CookingMetadataCWProxy {
  CookingMetadata servings(int servings);

  CookingMetadata prepTimeMinutes(int prepTimeMinutes);

  CookingMetadata cookTimeMinutes(int cookTimeMinutes);

  CookingMetadata difficulty(Difficulty difficulty);

  CookingMetadata notes(String? notes);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CookingMetadata(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CookingMetadata(...).copyWith(id: 12, name: "My name")
  /// ````
  CookingMetadata call({
    int servings,
    int prepTimeMinutes,
    int cookTimeMinutes,
    Difficulty difficulty,
    String? notes,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCookingMetadata.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCookingMetadata.copyWith.fieldName(...)`
class _$CookingMetadataCWProxyImpl implements _$CookingMetadataCWProxy {
  const _$CookingMetadataCWProxyImpl(this._value);

  final CookingMetadata _value;

  @override
  CookingMetadata servings(int servings) => this(servings: servings);

  @override
  CookingMetadata prepTimeMinutes(int prepTimeMinutes) =>
      this(prepTimeMinutes: prepTimeMinutes);

  @override
  CookingMetadata cookTimeMinutes(int cookTimeMinutes) =>
      this(cookTimeMinutes: cookTimeMinutes);

  @override
  CookingMetadata difficulty(Difficulty difficulty) =>
      this(difficulty: difficulty);

  @override
  CookingMetadata notes(String? notes) => this(notes: notes);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CookingMetadata(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CookingMetadata(...).copyWith(id: 12, name: "My name")
  /// ````
  CookingMetadata call({
    Object? servings = const $CopyWithPlaceholder(),
    Object? prepTimeMinutes = const $CopyWithPlaceholder(),
    Object? cookTimeMinutes = const $CopyWithPlaceholder(),
    Object? difficulty = const $CopyWithPlaceholder(),
    Object? notes = const $CopyWithPlaceholder(),
  }) {
    return CookingMetadata(
      servings: servings == const $CopyWithPlaceholder()
          ? _value.servings
          // ignore: cast_nullable_to_non_nullable
          : servings as int,
      prepTimeMinutes: prepTimeMinutes == const $CopyWithPlaceholder()
          ? _value.prepTimeMinutes
          // ignore: cast_nullable_to_non_nullable
          : prepTimeMinutes as int,
      cookTimeMinutes: cookTimeMinutes == const $CopyWithPlaceholder()
          ? _value.cookTimeMinutes
          // ignore: cast_nullable_to_non_nullable
          : cookTimeMinutes as int,
      difficulty: difficulty == const $CopyWithPlaceholder()
          ? _value.difficulty
          // ignore: cast_nullable_to_non_nullable
          : difficulty as Difficulty,
      notes: notes == const $CopyWithPlaceholder()
          ? _value.notes
          // ignore: cast_nullable_to_non_nullable
          : notes as String?,
    );
  }
}

extension $CookingMetadataCopyWith on CookingMetadata {
  /// Returns a callable class that can be used as follows: `instanceOfCookingMetadata.copyWith(...)` or like so:`instanceOfCookingMetadata.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CookingMetadataCWProxy get copyWith => _$CookingMetadataCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CookingMetadata _$CookingMetadataFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CookingMetadata', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'servings',
          'prepTimeMinutes',
          'cookTimeMinutes',
          'difficulty',
        ],
      );
      final val = CookingMetadata(
        servings: $checkedConvert('servings', (v) => (v as num).toInt()),
        prepTimeMinutes: $checkedConvert(
          'prepTimeMinutes',
          (v) => (v as num).toInt(),
        ),
        cookTimeMinutes: $checkedConvert(
          'cookTimeMinutes',
          (v) => (v as num).toInt(),
        ),
        difficulty: $checkedConvert(
          'difficulty',
          (v) => $enumDecode(_$DifficultyEnumMap, v),
        ),
        notes: $checkedConvert('notes', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CookingMetadataToJson(CookingMetadata instance) =>
    <String, dynamic>{
      'servings': instance.servings,
      'prepTimeMinutes': instance.prepTimeMinutes,
      'cookTimeMinutes': instance.cookTimeMinutes,
      'difficulty': _$DifficultyEnumMap[instance.difficulty]!,
      'notes': ?instance.notes,
    };

const _$DifficultyEnumMap = {
  Difficulty.EASY: 'EASY',
  Difficulty.MEDIUM: 'MEDIUM',
  Difficulty.HARD: 'HARD',
};
