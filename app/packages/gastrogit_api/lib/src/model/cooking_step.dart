//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/temperature.dart';
import 'package:gastrogit_api/src/model/media_ref.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cooking_step.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CookingStep {
  /// Returns a new [CookingStep] instance.
  CookingStep({
    required this.id,

    required this.stepNumber,

    required this.instruction,

    this.durationSeconds,

    this.temperature,

    this.photo,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  // minimum: 1
  @JsonKey(name: r'stepNumber', required: true, includeIfNull: false)
  final int stepNumber;

  @JsonKey(name: r'instruction', required: true, includeIfNull: false)
  final String instruction;

  // minimum: 1
  // maximum: 604800
  @JsonKey(name: r'durationSeconds', required: false, includeIfNull: false)
  final int? durationSeconds;

  @JsonKey(name: r'temperature', required: false, includeIfNull: false)
  final Temperature? temperature;

  @JsonKey(name: r'photo', required: false, includeIfNull: false)
  final MediaRef? photo;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CookingStep &&
          other.id == id &&
          other.stepNumber == stepNumber &&
          other.instruction == instruction &&
          other.durationSeconds == durationSeconds &&
          other.temperature == temperature &&
          other.photo == photo;

  @override
  int get hashCode =>
      id.hashCode +
      stepNumber.hashCode +
      instruction.hashCode +
      (durationSeconds == null ? 0 : durationSeconds.hashCode) +
      temperature.hashCode +
      photo.hashCode;

  factory CookingStep.fromJson(Map<String, dynamic> json) =>
      _$CookingStepFromJson(json);

  Map<String, dynamic> toJson() => _$CookingStepToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
