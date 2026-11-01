// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'branch_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$BranchView {
  String get name => throw _privateConstructorUsedError;
  bool get isDefault => throw _privateConstructorUsedError;
  int get laneIndex => throw _privateConstructorUsedError;
  String? get headCommitId => throw _privateConstructorUsedError;

  /// Create a copy of BranchView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BranchViewCopyWith<BranchView> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BranchViewCopyWith<$Res> {
  factory $BranchViewCopyWith(
    BranchView value,
    $Res Function(BranchView) then,
  ) = _$BranchViewCopyWithImpl<$Res, BranchView>;
  @useResult
  $Res call({String name, bool isDefault, int laneIndex, String? headCommitId});
}

/// @nodoc
class _$BranchViewCopyWithImpl<$Res, $Val extends BranchView>
    implements $BranchViewCopyWith<$Res> {
  _$BranchViewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BranchView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? isDefault = null,
    Object? laneIndex = null,
    Object? headCommitId = freezed,
  }) {
    return _then(
      _value.copyWith(
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            isDefault: null == isDefault
                ? _value.isDefault
                : isDefault // ignore: cast_nullable_to_non_nullable
                      as bool,
            laneIndex: null == laneIndex
                ? _value.laneIndex
                : laneIndex // ignore: cast_nullable_to_non_nullable
                      as int,
            headCommitId: freezed == headCommitId
                ? _value.headCommitId
                : headCommitId // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$BranchViewImplCopyWith<$Res>
    implements $BranchViewCopyWith<$Res> {
  factory _$$BranchViewImplCopyWith(
    _$BranchViewImpl value,
    $Res Function(_$BranchViewImpl) then,
  ) = __$$BranchViewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String name, bool isDefault, int laneIndex, String? headCommitId});
}

/// @nodoc
class __$$BranchViewImplCopyWithImpl<$Res>
    extends _$BranchViewCopyWithImpl<$Res, _$BranchViewImpl>
    implements _$$BranchViewImplCopyWith<$Res> {
  __$$BranchViewImplCopyWithImpl(
    _$BranchViewImpl _value,
    $Res Function(_$BranchViewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of BranchView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? isDefault = null,
    Object? laneIndex = null,
    Object? headCommitId = freezed,
  }) {
    return _then(
      _$BranchViewImpl(
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        isDefault: null == isDefault
            ? _value.isDefault
            : isDefault // ignore: cast_nullable_to_non_nullable
                  as bool,
        laneIndex: null == laneIndex
            ? _value.laneIndex
            : laneIndex // ignore: cast_nullable_to_non_nullable
                  as int,
        headCommitId: freezed == headCommitId
            ? _value.headCommitId
            : headCommitId // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$BranchViewImpl implements _BranchView {
  const _$BranchViewImpl({
    required this.name,
    this.isDefault = false,
    this.laneIndex = 0,
    this.headCommitId,
  });

  @override
  final String name;
  @override
  @JsonKey()
  final bool isDefault;
  @override
  @JsonKey()
  final int laneIndex;
  @override
  final String? headCommitId;

  @override
  String toString() {
    return 'BranchView(name: $name, isDefault: $isDefault, laneIndex: $laneIndex, headCommitId: $headCommitId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BranchViewImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.isDefault, isDefault) ||
                other.isDefault == isDefault) &&
            (identical(other.laneIndex, laneIndex) ||
                other.laneIndex == laneIndex) &&
            (identical(other.headCommitId, headCommitId) ||
                other.headCommitId == headCommitId));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, name, isDefault, laneIndex, headCommitId);

  /// Create a copy of BranchView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BranchViewImplCopyWith<_$BranchViewImpl> get copyWith =>
      __$$BranchViewImplCopyWithImpl<_$BranchViewImpl>(this, _$identity);
}

abstract class _BranchView implements BranchView {
  const factory _BranchView({
    required final String name,
    final bool isDefault,
    final int laneIndex,
    final String? headCommitId,
  }) = _$BranchViewImpl;

  @override
  String get name;
  @override
  bool get isDefault;
  @override
  int get laneIndex;
  @override
  String? get headCommitId;

  /// Create a copy of BranchView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BranchViewImplCopyWith<_$BranchViewImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
