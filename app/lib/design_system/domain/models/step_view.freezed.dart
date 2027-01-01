// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'step_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$StepView {
  String get id => throw _privateConstructorUsedError;
  int get number => throw _privateConstructorUsedError;
  String get instruction => throw _privateConstructorUsedError;
  int? get durationSeconds => throw _privateConstructorUsedError;
  TemperatureView? get temperature => throw _privateConstructorUsedError;
  MediaRefView? get photo => throw _privateConstructorUsedError;

  /// Create a copy of StepView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StepViewCopyWith<StepView> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StepViewCopyWith<$Res> {
  factory $StepViewCopyWith(StepView value, $Res Function(StepView) then) =
      _$StepViewCopyWithImpl<$Res, StepView>;
  @useResult
  $Res call({
    String id,
    int number,
    String instruction,
    int? durationSeconds,
    TemperatureView? temperature,
    MediaRefView? photo,
  });

  $TemperatureViewCopyWith<$Res>? get temperature;
  $MediaRefViewCopyWith<$Res>? get photo;
}

/// @nodoc
class _$StepViewCopyWithImpl<$Res, $Val extends StepView>
    implements $StepViewCopyWith<$Res> {
  _$StepViewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StepView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? number = null,
    Object? instruction = null,
    Object? durationSeconds = freezed,
    Object? temperature = freezed,
    Object? photo = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            number: null == number
                ? _value.number
                : number // ignore: cast_nullable_to_non_nullable
                      as int,
            instruction: null == instruction
                ? _value.instruction
                : instruction // ignore: cast_nullable_to_non_nullable
                      as String,
            durationSeconds: freezed == durationSeconds
                ? _value.durationSeconds
                : durationSeconds // ignore: cast_nullable_to_non_nullable
                      as int?,
            temperature: freezed == temperature
                ? _value.temperature
                : temperature // ignore: cast_nullable_to_non_nullable
                      as TemperatureView?,
            photo: freezed == photo
                ? _value.photo
                : photo // ignore: cast_nullable_to_non_nullable
                      as MediaRefView?,
          )
          as $Val,
    );
  }

  /// Create a copy of StepView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TemperatureViewCopyWith<$Res>? get temperature {
    if (_value.temperature == null) {
      return null;
    }

    return $TemperatureViewCopyWith<$Res>(_value.temperature!, (value) {
      return _then(_value.copyWith(temperature: value) as $Val);
    });
  }

  /// Create a copy of StepView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MediaRefViewCopyWith<$Res>? get photo {
    if (_value.photo == null) {
      return null;
    }

    return $MediaRefViewCopyWith<$Res>(_value.photo!, (value) {
      return _then(_value.copyWith(photo: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$StepViewImplCopyWith<$Res>
    implements $StepViewCopyWith<$Res> {
  factory _$$StepViewImplCopyWith(
    _$StepViewImpl value,
    $Res Function(_$StepViewImpl) then,
  ) = __$$StepViewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    int number,
    String instruction,
    int? durationSeconds,
    TemperatureView? temperature,
    MediaRefView? photo,
  });

  @override
  $TemperatureViewCopyWith<$Res>? get temperature;
  @override
  $MediaRefViewCopyWith<$Res>? get photo;
}

/// @nodoc
class __$$StepViewImplCopyWithImpl<$Res>
    extends _$StepViewCopyWithImpl<$Res, _$StepViewImpl>
    implements _$$StepViewImplCopyWith<$Res> {
  __$$StepViewImplCopyWithImpl(
    _$StepViewImpl _value,
    $Res Function(_$StepViewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StepView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? number = null,
    Object? instruction = null,
    Object? durationSeconds = freezed,
    Object? temperature = freezed,
    Object? photo = freezed,
  }) {
    return _then(
      _$StepViewImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        number: null == number
            ? _value.number
            : number // ignore: cast_nullable_to_non_nullable
                  as int,
        instruction: null == instruction
            ? _value.instruction
            : instruction // ignore: cast_nullable_to_non_nullable
                  as String,
        durationSeconds: freezed == durationSeconds
            ? _value.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        temperature: freezed == temperature
            ? _value.temperature
            : temperature // ignore: cast_nullable_to_non_nullable
                  as TemperatureView?,
        photo: freezed == photo
            ? _value.photo
            : photo // ignore: cast_nullable_to_non_nullable
                  as MediaRefView?,
      ),
    );
  }
}

/// @nodoc

class _$StepViewImpl implements _StepView {
  const _$StepViewImpl({
    required this.id,
    required this.number,
    required this.instruction,
    this.durationSeconds,
    this.temperature,
    this.photo,
  });

  @override
  final String id;
  @override
  final int number;
  @override
  final String instruction;
  @override
  final int? durationSeconds;
  @override
  final TemperatureView? temperature;
  @override
  final MediaRefView? photo;

  @override
  String toString() {
    return 'StepView(id: $id, number: $number, instruction: $instruction, durationSeconds: $durationSeconds, temperature: $temperature, photo: $photo)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StepViewImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.number, number) || other.number == number) &&
            (identical(other.instruction, instruction) ||
                other.instruction == instruction) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.temperature, temperature) ||
                other.temperature == temperature) &&
            (identical(other.photo, photo) || other.photo == photo));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    number,
    instruction,
    durationSeconds,
    temperature,
    photo,
  );

  /// Create a copy of StepView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StepViewImplCopyWith<_$StepViewImpl> get copyWith =>
      __$$StepViewImplCopyWithImpl<_$StepViewImpl>(this, _$identity);
}

abstract class _StepView implements StepView {
  const factory _StepView({
    required final String id,
    required final int number,
    required final String instruction,
    final int? durationSeconds,
    final TemperatureView? temperature,
    final MediaRefView? photo,
  }) = _$StepViewImpl;

  @override
  String get id;
  @override
  int get number;
  @override
  String get instruction;
  @override
  int? get durationSeconds;
  @override
  TemperatureView? get temperature;
  @override
  MediaRefView? get photo;

  /// Create a copy of StepView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StepViewImplCopyWith<_$StepViewImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
