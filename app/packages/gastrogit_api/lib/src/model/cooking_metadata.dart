//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/difficulty.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cooking_metadata.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CookingMetadata {
  /// Returns a new [CookingMetadata] instance.
  CookingMetadata({
    required this.servings,

    required this.prepTimeMinutes,

    required this.cookTimeMinutes,

    required this.difficulty,

    this.notes,
  });

  // minimum: 1
  // maximum: 100
  @JsonKey(name: r'servings', required: true, includeIfNull: false)
  final int servings;

  // minimum: 0
  // maximum: 10080
  @JsonKey(name: r'prepTimeMinutes', required: true, includeIfNull: false)
  final int prepTimeMinutes;

  // minimum: 0
  // maximum: 10080
  @JsonKey(name: r'cookTimeMinutes', required: true, includeIfNull: false)
  final int cookTimeMinutes;

  @JsonKey(name: r'difficulty', required: true, includeIfNull: false)
  final Difficulty difficulty;

  @JsonKey(name: r'notes', required: false, includeIfNull: false)
  final String? notes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CookingMetadata &&
          other.servings == servings &&
          other.prepTimeMinutes == prepTimeMinutes &&
          other.cookTimeMinutes == cookTimeMinutes &&
          other.difficulty == difficulty &&
          other.notes == notes;

  @override
  int get hashCode =>
      servings.hashCode +
      prepTimeMinutes.hashCode +
      cookTimeMinutes.hashCode +
      difficulty.hashCode +
      (notes == null ? 0 : notes.hashCode);

  factory CookingMetadata.fromJson(Map<String, dynamic> json) =>
      _$CookingMetadataFromJson(json);

  Map<String, dynamic> toJson() => _$CookingMetadataToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
