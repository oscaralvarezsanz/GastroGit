// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quantity.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$QuantityCWProxy {
  Quantity amount(num? amount);

  Quantity unit(String unit);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Quantity(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Quantity(...).copyWith(id: 12, name: "My name")
  /// ````
  Quantity call({num? amount, String unit});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfQuantity.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfQuantity.copyWith.fieldName(...)`
class _$QuantityCWProxyImpl implements _$QuantityCWProxy {
  const _$QuantityCWProxyImpl(this._value);

  final Quantity _value;

  @override
  Quantity amount(num? amount) => this(amount: amount);

  @override
  Quantity unit(String unit) => this(unit: unit);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `Quantity(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// Quantity(...).copyWith(id: 12, name: "My name")
  /// ````
  Quantity call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? unit = const $CopyWithPlaceholder(),
  }) {
    return Quantity(
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as num?,
      unit: unit == const $CopyWithPlaceholder()
          ? _value.unit
          // ignore: cast_nullable_to_non_nullable
          : unit as String,
    );
  }
}

extension $QuantityCopyWith on Quantity {
  /// Returns a callable class that can be used as follows: `instanceOfQuantity.copyWith(...)` or like so:`instanceOfQuantity.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$QuantityCWProxy get copyWith => _$QuantityCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Quantity _$QuantityFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Quantity', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['unit']);
      final val = Quantity(
        amount: $checkedConvert('amount', (v) => v as num?),
        unit: $checkedConvert('unit', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$QuantityToJson(Quantity instance) => <String, dynamic>{
  'amount': ?instance.amount,
  'unit': instance.unit,
};
