// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cooking_step.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CookingStepCWProxy {
  CookingStep id(String id);

  CookingStep stepNumber(int stepNumber);

  CookingStep instruction(String instruction);

  CookingStep durationSeconds(int? durationSeconds);

  CookingStep temperature(Temperature? temperature);

  CookingStep photo(MediaRef? photo);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CookingStep(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CookingStep(...).copyWith(id: 12, name: "My name")
  /// ````
  CookingStep call({
    String id,
    int stepNumber,
    String instruction,
    int? durationSeconds,
    Temperature? temperature,
    MediaRef? photo,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCookingStep.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCookingStep.copyWith.fieldName(...)`
class _$CookingStepCWProxyImpl implements _$CookingStepCWProxy {
  const _$CookingStepCWProxyImpl(this._value);

  final CookingStep _value;

  @override
  CookingStep id(String id) => this(id: id);

  @override
  CookingStep stepNumber(int stepNumber) => this(stepNumber: stepNumber);

  @override
  CookingStep instruction(String instruction) => this(instruction: instruction);

  @override
  CookingStep durationSeconds(int? durationSeconds) =>
      this(durationSeconds: durationSeconds);

  @override
  CookingStep temperature(Temperature? temperature) =>
      this(temperature: temperature);

  @override
  CookingStep photo(MediaRef? photo) => this(photo: photo);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CookingStep(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CookingStep(...).copyWith(id: 12, name: "My name")
  /// ````
  CookingStep call({
    Object? id = const $CopyWithPlaceholder(),
    Object? stepNumber = const $CopyWithPlaceholder(),
    Object? instruction = const $CopyWithPlaceholder(),
    Object? durationSeconds = const $CopyWithPlaceholder(),
    Object? temperature = const $CopyWithPlaceholder(),
    Object? photo = const $CopyWithPlaceholder(),
  }) {
    return CookingStep(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      stepNumber: stepNumber == const $CopyWithPlaceholder()
          ? _value.stepNumber
          // ignore: cast_nullable_to_non_nullable
          : stepNumber as int,
      instruction: instruction == const $CopyWithPlaceholder()
          ? _value.instruction
          // ignore: cast_nullable_to_non_nullable
          : instruction as String,
      durationSeconds: durationSeconds == const $CopyWithPlaceholder()
          ? _value.durationSeconds
          // ignore: cast_nullable_to_non_nullable
          : durationSeconds as int?,
      temperature: temperature == const $CopyWithPlaceholder()
          ? _value.temperature
          // ignore: cast_nullable_to_non_nullable
          : temperature as Temperature?,
      photo: photo == const $CopyWithPlaceholder()
          ? _value.photo
          // ignore: cast_nullable_to_non_nullable
          : photo as MediaRef?,
    );
  }
}

extension $CookingStepCopyWith on CookingStep {
  /// Returns a callable class that can be used as follows: `instanceOfCookingStep.copyWith(...)` or like so:`instanceOfCookingStep.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CookingStepCWProxy get copyWith => _$CookingStepCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CookingStep _$CookingStepFromJson(Map<String, dynamic> json) => $checkedCreate(
  'CookingStep',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['id', 'stepNumber', 'instruction']);
    final val = CookingStep(
      id: $checkedConvert('id', (v) => v as String),
      stepNumber: $checkedConvert('stepNumber', (v) => (v as num).toInt()),
      instruction: $checkedConvert('instruction', (v) => v as String),
      durationSeconds: $checkedConvert(
        'durationSeconds',
        (v) => (v as num?)?.toInt(),
      ),
      temperature: $checkedConvert(
        'temperature',
        (v) =>
            v == null ? null : Temperature.fromJson(v as Map<String, dynamic>),
      ),
      photo: $checkedConvert(
        'photo',
        (v) => v == null ? null : MediaRef.fromJson(v as Map<String, dynamic>),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$CookingStepToJson(CookingStep instance) =>
    <String, dynamic>{
      'id': instance.id,
      'stepNumber': instance.stepNumber,
      'instruction': instance.instruction,
      'durationSeconds': ?instance.durationSeconds,
      'temperature': ?instance.temperature?.toJson(),
      'photo': ?instance.photo?.toJson(),
    };
