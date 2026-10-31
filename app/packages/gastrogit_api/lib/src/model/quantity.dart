//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'quantity.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Quantity {
  /// Returns a new [Quantity] instance.
  Quantity({this.amount, required this.unit});

  @JsonKey(name: r'amount', required: false, includeIfNull: false)
  final num? amount;

  @JsonKey(name: r'unit', required: true, includeIfNull: false)
  final String unit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Quantity && other.amount == amount && other.unit == unit;

  @override
  int get hashCode => (amount == null ? 0 : amount.hashCode) + unit.hashCode;

  factory Quantity.fromJson(Map<String, dynamic> json) =>
      _$QuantityFromJson(json);

  Map<String, dynamic> toJson() => _$QuantityToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
