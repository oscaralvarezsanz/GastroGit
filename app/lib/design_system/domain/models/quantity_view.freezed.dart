// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quantity_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$QuantityView {
  double? get amount => throw _privateConstructorUsedError;
  String get unitCode => throw _privateConstructorUsedError;

  /// Create a copy of QuantityView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $QuantityViewCopyWith<QuantityView> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $QuantityViewCopyWith<$Res> {
  factory $QuantityViewCopyWith(
    QuantityView value,
    $Res Function(QuantityView) then,
  ) = _$QuantityViewCopyWithImpl<$Res, QuantityView>;
  @useResult
  $Res call({double? amount, String unitCode});
}

/// @nodoc
class _$QuantityViewCopyWithImpl<$Res, $Val extends QuantityView>
    implements $QuantityViewCopyWith<$Res> {
  _$QuantityViewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of QuantityView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? amount = freezed, Object? unitCode = null}) {
    return _then(
      _value.copyWith(
            amount: freezed == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double?,
            unitCode: null == unitCode
                ? _value.unitCode
                : unitCode // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$QuantityViewImplCopyWith<$Res>
    implements $QuantityViewCopyWith<$Res> {
  factory _$$QuantityViewImplCopyWith(
    _$QuantityViewImpl value,
    $Res Function(_$QuantityViewImpl) then,
  ) = __$$QuantityViewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({double? amount, String unitCode});
}

/// @nodoc
class __$$QuantityViewImplCopyWithImpl<$Res>
    extends _$QuantityViewCopyWithImpl<$Res, _$QuantityViewImpl>
    implements _$$QuantityViewImplCopyWith<$Res> {
  __$$QuantityViewImplCopyWithImpl(
    _$QuantityViewImpl _value,
    $Res Function(_$QuantityViewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of QuantityView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? amount = freezed, Object? unitCode = null}) {
    return _then(
      _$QuantityViewImpl(
        amount: freezed == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double?,
        unitCode: null == unitCode
            ? _value.unitCode
            : unitCode // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$QuantityViewImpl implements _QuantityView {
  const _$QuantityViewImpl({this.amount, required this.unitCode});

  @override
  final double? amount;
  @override
  final String unitCode;

  @override
  String toString() {
    return 'QuantityView(amount: $amount, unitCode: $unitCode)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QuantityViewImpl &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.unitCode, unitCode) ||
                other.unitCode == unitCode));
  }

  @override
  int get hashCode => Object.hash(runtimeType, amount, unitCode);

  /// Create a copy of QuantityView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$QuantityViewImplCopyWith<_$QuantityViewImpl> get copyWith =>
      __$$QuantityViewImplCopyWithImpl<_$QuantityViewImpl>(this, _$identity);
}

abstract class _QuantityView implements QuantityView {
  const factory _QuantityView({
    final double? amount,
    required final String unitCode,
  }) = _$QuantityViewImpl;

  @override
  double? get amount;
  @override
  String get unitCode;

  /// Create a copy of QuantityView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$QuantityViewImplCopyWith<_$QuantityViewImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
