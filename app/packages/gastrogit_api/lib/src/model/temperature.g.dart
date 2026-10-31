// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'temperature.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TemperatureCWProxy {
  Temperature degrees(int degrees);

  Temperature unit(TemperatureUnit unit);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Temperature(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Temperature(...).copyWith(id: 12, name: "My name")
  /// ````
  Temperature call({int degrees, TemperatureUnit unit});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTemperature.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTemperature.copyWith.fieldName(...)`
class _$TemperatureCWProxyImpl implements _$TemperatureCWProxy {
  const _$TemperatureCWProxyImpl(this._value);

  final Temperature _value;

  @override
  Temperature degrees(int degrees) => this(degrees: degrees);

  @override
  Temperature unit(TemperatureUnit unit) => this(unit: unit);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Temperature(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Temperature(...).copyWith(id: 12, name: "My name")
  /// ````
  Temperature call({
    Object? degrees = const $CopyWithPlaceholder(),
    Object? unit = const $CopyWithPlaceholder(),
  }) {
    return Temperature(
      degrees: degrees == const $CopyWithPlaceholder()
          ? _value.degrees
          // ignore: cast_nullable_to_non_nullable
          : degrees as int,
      unit: unit == const $CopyWithPlaceholder()
          ? _value.unit
          // ignore: cast_nullable_to_non_nullable
          : unit as TemperatureUnit,
    );
  }
}

extension $TemperatureCopyWith on Temperature {
  /// Returns a callable class that can be used as follows: `instanceOfTemperature.copyWith(...)` or like so:`instanceOfTemperature.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TemperatureCWProxy get copyWith => _$TemperatureCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Temperature _$TemperatureFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Temperature', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['degrees', 'unit']);
      final val = Temperature(
        degrees: $checkedConvert('degrees', (v) => (v as num).toInt()),
        unit: $checkedConvert(
          'unit',
          (v) => $enumDecode(_$TemperatureUnitEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TemperatureToJson(Temperature instance) =>
    <String, dynamic>{
      'degrees': instance.degrees,
      'unit': _$TemperatureUnitEnumMap[instance.unit]!,
    };

const _$TemperatureUnitEnumMap = {
  TemperatureUnit.C: 'C',
  TemperatureUnit.F: 'F',
};
