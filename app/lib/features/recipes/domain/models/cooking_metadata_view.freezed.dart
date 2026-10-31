// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cooking_metadata_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CookingMetadataView {
  int get servings => throw _privateConstructorUsedError;
  int? get prepTimeMinutes => throw _privateConstructorUsedError;
  int? get cookTimeMinutes => throw _privateConstructorUsedError;
  String get difficulty => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;

  /// Create a copy of CookingMetadataView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CookingMetadataViewCopyWith<CookingMetadataView> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CookingMetadataViewCopyWith<$Res> {
  factory $CookingMetadataViewCopyWith(
    CookingMetadataView value,
    $Res Function(CookingMetadataView) then,
  ) = _$CookingMetadataViewCopyWithImpl<$Res, CookingMetadataView>;
  @useResult
  $Res call({
    int servings,
    int? prepTimeMinutes,
    int? cookTimeMinutes,
    String difficulty,
    String? notes,
  });
}

/// @nodoc
class _$CookingMetadataViewCopyWithImpl<$Res, $Val extends CookingMetadataView>
    implements $CookingMetadataViewCopyWith<$Res> {
  _$CookingMetadataViewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CookingMetadataView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? servings = null,
    Object? prepTimeMinutes = freezed,
    Object? cookTimeMinutes = freezed,
    Object? difficulty = null,
    Object? notes = freezed,
  }) {
    return _then(
      _value.copyWith(
            servings: null == servings
                ? _value.servings
                : servings // ignore: cast_nullable_to_non_nullable
                      as int,
            prepTimeMinutes: freezed == prepTimeMinutes
                ? _value.prepTimeMinutes
                : prepTimeMinutes // ignore: cast_nullable_to_non_nullable
                      as int?,
            cookTimeMinutes: freezed == cookTimeMinutes
                ? _value.cookTimeMinutes
                : cookTimeMinutes // ignore: cast_nullable_to_non_nullable
                      as int?,
            difficulty: null == difficulty
                ? _value.difficulty
                : difficulty // ignore: cast_nullable_to_non_nullable
                      as String,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CookingMetadataViewImplCopyWith<$Res>
    implements $CookingMetadataViewCopyWith<$Res> {
  factory _$$CookingMetadataViewImplCopyWith(
    _$CookingMetadataViewImpl value,
    $Res Function(_$CookingMetadataViewImpl) then,
  ) = __$$CookingMetadataViewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int servings,
    int? prepTimeMinutes,
    int? cookTimeMinutes,
    String difficulty,
    String? notes,
  });
}

/// @nodoc
class __$$CookingMetadataViewImplCopyWithImpl<$Res>
    extends _$CookingMetadataViewCopyWithImpl<$Res, _$CookingMetadataViewImpl>
    implements _$$CookingMetadataViewImplCopyWith<$Res> {
  __$$CookingMetadataViewImplCopyWithImpl(
    _$CookingMetadataViewImpl _value,
    $Res Function(_$CookingMetadataViewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CookingMetadataView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? servings = null,
    Object? prepTimeMinutes = freezed,
    Object? cookTimeMinutes = freezed,
    Object? difficulty = null,
    Object? notes = freezed,
  }) {
    return _then(
      _$CookingMetadataViewImpl(
        servings: null == servings
            ? _value.servings
            : servings // ignore: cast_nullable_to_non_nullable
                  as int,
        prepTimeMinutes: freezed == prepTimeMinutes
            ? _value.prepTimeMinutes
            : prepTimeMinutes // ignore: cast_nullable_to_non_nullable
                  as int?,
        cookTimeMinutes: freezed == cookTimeMinutes
            ? _value.cookTimeMinutes
            : cookTimeMinutes // ignore: cast_nullable_to_non_nullable
                  as int?,
        difficulty: null == difficulty
            ? _value.difficulty
            : difficulty // ignore: cast_nullable_to_non_nullable
                  as String,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$CookingMetadataViewImpl implements _CookingMetadataView {
  const _$CookingMetadataViewImpl({
    required this.servings,
    this.prepTimeMinutes,
    this.cookTimeMinutes,
    required this.difficulty,
    this.notes,
  });

  @override
  final int servings;
  @override
  final int? prepTimeMinutes;
  @override
  final int? cookTimeMinutes;
  @override
  final String difficulty;
  @override
  final String? notes;

  @override
  String toString() {
    return 'CookingMetadataView(servings: $servings, prepTimeMinutes: $prepTimeMinutes, cookTimeMinutes: $cookTimeMinutes, difficulty: $difficulty, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CookingMetadataViewImpl &&
            (identical(other.servings, servings) ||
                other.servings == servings) &&
            (identical(other.prepTimeMinutes, prepTimeMinutes) ||
                other.prepTimeMinutes == prepTimeMinutes) &&
            (identical(other.cookTimeMinutes, cookTimeMinutes) ||
                other.cookTimeMinutes == cookTimeMinutes) &&
            (identical(other.difficulty, difficulty) ||
                other.difficulty == difficulty) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    servings,
    prepTimeMinutes,
    cookTimeMinutes,
    difficulty,
    notes,
  );

  /// Create a copy of CookingMetadataView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CookingMetadataViewImplCopyWith<_$CookingMetadataViewImpl> get copyWith =>
      __$$CookingMetadataViewImplCopyWithImpl<_$CookingMetadataViewImpl>(
        this,
        _$identity,
      );
}

abstract class _CookingMetadataView implements CookingMetadataView {
  const factory _CookingMetadataView({
    required final int servings,
    final int? prepTimeMinutes,
    final int? cookTimeMinutes,
    required final String difficulty,
    final String? notes,
  }) = _$CookingMetadataViewImpl;

  @override
  int get servings;
  @override
  int? get prepTimeMinutes;
  @override
  int? get cookTimeMinutes;
  @override
  String get difficulty;
  @override
  String? get notes;

  /// Create a copy of CookingMetadataView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CookingMetadataViewImplCopyWith<_$CookingMetadataViewImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
