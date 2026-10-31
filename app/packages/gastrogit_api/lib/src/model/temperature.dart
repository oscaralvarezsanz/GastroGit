//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/temperature_unit.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'temperature.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Temperature {
  /// Returns a new [Temperature] instance.
  Temperature({required this.degrees, required this.unit});

  @JsonKey(name: r'degrees', required: true, includeIfNull: false)
  final int degrees;

  @JsonKey(name: r'unit', required: true, includeIfNull: false)
  final TemperatureUnit unit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Temperature && other.degrees == degrees && other.unit == unit;

  @override
  int get hashCode => degrees.hashCode + unit.hashCode;

  factory Temperature.fromJson(Map<String, dynamic> json) =>
      _$TemperatureFromJson(json);

  Map<String, dynamic> toJson() => _$TemperatureToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
