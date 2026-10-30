// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'temperature_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$TemperatureView {
  int get degrees => throw _privateConstructorUsedError;
  TemperatureUnitView get unit => throw _privateConstructorUsedError;

  /// Create a copy of TemperatureView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TemperatureViewCopyWith<TemperatureView> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TemperatureViewCopyWith<$Res> {
  factory $TemperatureViewCopyWith(
    TemperatureView value,
    $Res Function(TemperatureView) then,
  ) = _$TemperatureViewCopyWithImpl<$Res, TemperatureView>;
  @useResult
  $Res call({int degrees, TemperatureUnitView unit});
}

/// @nodoc
class _$TemperatureViewCopyWithImpl<$Res, $Val extends TemperatureView>
    implements $TemperatureViewCopyWith<$Res> {
  _$TemperatureViewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TemperatureView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? degrees = null, Object? unit = null}) {
    return _then(
      _value.copyWith(
            degrees: null == degrees
                ? _value.degrees
                : degrees // ignore: cast_nullable_to_non_nullable
                      as int,
            unit: null == unit
                ? _value.unit
                : unit // ignore: cast_nullable_to_non_nullable
                      as TemperatureUnitView,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TemperatureViewImplCopyWith<$Res>
    implements $TemperatureViewCopyWith<$Res> {
  factory _$$TemperatureViewImplCopyWith(
    _$TemperatureViewImpl value,
    $Res Function(_$TemperatureViewImpl) then,
  ) = __$$TemperatureViewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int degrees, TemperatureUnitView unit});
}

/// @nodoc
class __$$TemperatureViewImplCopyWithImpl<$Res>
    extends _$TemperatureViewCopyWithImpl<$Res, _$TemperatureViewImpl>
    implements _$$TemperatureViewImplCopyWith<$Res> {
  __$$TemperatureViewImplCopyWithImpl(
    _$TemperatureViewImpl _value,
    $Res Function(_$TemperatureViewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TemperatureView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? degrees = null, Object? unit = null}) {
    return _then(
      _$TemperatureViewImpl(
        degrees: null == degrees
            ? _value.degrees
            : degrees // ignore: cast_nullable_to_non_nullable
                  as int,
        unit: null == unit
            ? _value.unit
            : unit // ignore: cast_nullable_to_non_nullable
                  as TemperatureUnitView,
      ),
    );
  }
}

/// @nodoc

class _$TemperatureViewImpl implements _TemperatureView {
  const _$TemperatureViewImpl({required this.degrees, required this.unit});

  @override
  final int degrees;
  @override
  final TemperatureUnitView unit;

  @override
  String toString() {
    return 'TemperatureView(degrees: $degrees, unit: $unit)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TemperatureViewImpl &&
            (identical(other.degrees, degrees) || other.degrees == degrees) &&
            (identical(other.unit, unit) || other.unit == unit));
  }

  @override
  int get hashCode => Object.hash(runtimeType, degrees, unit);

  /// Create a copy of TemperatureView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TemperatureViewImplCopyWith<_$TemperatureViewImpl> get copyWith =>
      __$$TemperatureViewImplCopyWithImpl<_$TemperatureViewImpl>(
        this,
        _$identity,
      );
}

abstract class _TemperatureView implements TemperatureView {
  const factory _TemperatureView({
    required final int degrees,
    required final TemperatureUnitView unit,
  }) = _$TemperatureViewImpl;

  @override
  int get degrees;
  @override
  TemperatureUnitView get unit;

  /// Create a copy of TemperatureView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TemperatureViewImplCopyWith<_$TemperatureViewImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
