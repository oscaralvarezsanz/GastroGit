// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_editor_args.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$RecipeEditorArgs {
  String? get owner => throw _privateConstructorUsedError;
  String? get slug => throw _privateConstructorUsedError;
  String? get branch => throw _privateConstructorUsedError;

  /// Create a copy of RecipeEditorArgs
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecipeEditorArgsCopyWith<RecipeEditorArgs> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecipeEditorArgsCopyWith<$Res> {
  factory $RecipeEditorArgsCopyWith(
    RecipeEditorArgs value,
    $Res Function(RecipeEditorArgs) then,
  ) = _$RecipeEditorArgsCopyWithImpl<$Res, RecipeEditorArgs>;
  @useResult
  $Res call({String? owner, String? slug, String? branch});
}

/// @nodoc
class _$RecipeEditorArgsCopyWithImpl<$Res, $Val extends RecipeEditorArgs>
    implements $RecipeEditorArgsCopyWith<$Res> {
  _$RecipeEditorArgsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecipeEditorArgs
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? owner = freezed,
    Object? slug = freezed,
    Object? branch = freezed,
  }) {
    return _then(
      _value.copyWith(
            owner: freezed == owner
                ? _value.owner
                : owner // ignore: cast_nullable_to_non_nullable
                      as String?,
            slug: freezed == slug
                ? _value.slug
                : slug // ignore: cast_nullable_to_non_nullable
                      as String?,
            branch: freezed == branch
                ? _value.branch
                : branch // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$RecipeEditorArgsImplCopyWith<$Res>
    implements $RecipeEditorArgsCopyWith<$Res> {
  factory _$$RecipeEditorArgsImplCopyWith(
    _$RecipeEditorArgsImpl value,
    $Res Function(_$RecipeEditorArgsImpl) then,
  ) = __$$RecipeEditorArgsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String? owner, String? slug, String? branch});
}

/// @nodoc
class __$$RecipeEditorArgsImplCopyWithImpl<$Res>
    extends _$RecipeEditorArgsCopyWithImpl<$Res, _$RecipeEditorArgsImpl>
    implements _$$RecipeEditorArgsImplCopyWith<$Res> {
  __$$RecipeEditorArgsImplCopyWithImpl(
    _$RecipeEditorArgsImpl _value,
    $Res Function(_$RecipeEditorArgsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecipeEditorArgs
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? owner = freezed,
    Object? slug = freezed,
    Object? branch = freezed,
  }) {
    return _then(
      _$RecipeEditorArgsImpl(
        owner: freezed == owner
            ? _value.owner
            : owner // ignore: cast_nullable_to_non_nullable
                  as String?,
        slug: freezed == slug
            ? _value.slug
            : slug // ignore: cast_nullable_to_non_nullable
                  as String?,
        branch: freezed == branch
            ? _value.branch
            : branch // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$RecipeEditorArgsImpl extends _RecipeEditorArgs {
  const _$RecipeEditorArgsImpl({this.owner, this.slug, this.branch})
    : super._();

  @override
  final String? owner;
  @override
  final String? slug;
  @override
  final String? branch;

  @override
  String toString() {
    return 'RecipeEditorArgs(owner: $owner, slug: $slug, branch: $branch)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecipeEditorArgsImpl &&
            (identical(other.owner, owner) || other.owner == owner) &&
            (identical(other.slug, slug) || other.slug == slug) &&
            (identical(other.branch, branch) || other.branch == branch));
  }

  @override
  int get hashCode => Object.hash(runtimeType, owner, slug, branch);

  /// Create a copy of RecipeEditorArgs
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecipeEditorArgsImplCopyWith<_$RecipeEditorArgsImpl> get copyWith =>
      __$$RecipeEditorArgsImplCopyWithImpl<_$RecipeEditorArgsImpl>(
        this,
        _$identity,
      );
}

abstract class _RecipeEditorArgs extends RecipeEditorArgs {
  const factory _RecipeEditorArgs({
    final String? owner,
    final String? slug,
    final String? branch,
  }) = _$RecipeEditorArgsImpl;
  const _RecipeEditorArgs._() : super._();

  @override
  String? get owner;
  @override
  String? get slug;
  @override
  String? get branch;

  /// Create a copy of RecipeEditorArgs
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecipeEditorArgsImplCopyWith<_$RecipeEditorArgsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
