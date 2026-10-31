// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$RecipeDetail {
  RecipeSummary get summary => throw _privateConstructorUsedError;
  String get defaultBranchName => throw _privateConstructorUsedError;
  CommitView get headCommit => throw _privateConstructorUsedError;

  /// Create a copy of RecipeDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecipeDetailCopyWith<RecipeDetail> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecipeDetailCopyWith<$Res> {
  factory $RecipeDetailCopyWith(
    RecipeDetail value,
    $Res Function(RecipeDetail) then,
  ) = _$RecipeDetailCopyWithImpl<$Res, RecipeDetail>;
  @useResult
  $Res call({
    RecipeSummary summary,
    String defaultBranchName,
    CommitView headCommit,
  });

  $RecipeSummaryCopyWith<$Res> get summary;
  $CommitViewCopyWith<$Res> get headCommit;
}

/// @nodoc
class _$RecipeDetailCopyWithImpl<$Res, $Val extends RecipeDetail>
    implements $RecipeDetailCopyWith<$Res> {
  _$RecipeDetailCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecipeDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? summary = null,
    Object? defaultBranchName = null,
    Object? headCommit = null,
  }) {
    return _then(
      _value.copyWith(
            summary: null == summary
                ? _value.summary
                : summary // ignore: cast_nullable_to_non_nullable
                      as RecipeSummary,
            defaultBranchName: null == defaultBranchName
                ? _value.defaultBranchName
                : defaultBranchName // ignore: cast_nullable_to_non_nullable
                      as String,
            headCommit: null == headCommit
                ? _value.headCommit
                : headCommit // ignore: cast_nullable_to_non_nullable
                      as CommitView,
          )
          as $Val,
    );
  }

  /// Create a copy of RecipeDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RecipeSummaryCopyWith<$Res> get summary {
    return $RecipeSummaryCopyWith<$Res>(_value.summary, (value) {
      return _then(_value.copyWith(summary: value) as $Val);
    });
  }

  /// Create a copy of RecipeDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CommitViewCopyWith<$Res> get headCommit {
    return $CommitViewCopyWith<$Res>(_value.headCommit, (value) {
      return _then(_value.copyWith(headCommit: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$RecipeDetailImplCopyWith<$Res>
    implements $RecipeDetailCopyWith<$Res> {
  factory _$$RecipeDetailImplCopyWith(
    _$RecipeDetailImpl value,
    $Res Function(_$RecipeDetailImpl) then,
  ) = __$$RecipeDetailImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    RecipeSummary summary,
    String defaultBranchName,
    CommitView headCommit,
  });

  @override
  $RecipeSummaryCopyWith<$Res> get summary;
  @override
  $CommitViewCopyWith<$Res> get headCommit;
}

/// @nodoc
class __$$RecipeDetailImplCopyWithImpl<$Res>
    extends _$RecipeDetailCopyWithImpl<$Res, _$RecipeDetailImpl>
    implements _$$RecipeDetailImplCopyWith<$Res> {
  __$$RecipeDetailImplCopyWithImpl(
    _$RecipeDetailImpl _value,
    $Res Function(_$RecipeDetailImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecipeDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? summary = null,
    Object? defaultBranchName = null,
    Object? headCommit = null,
  }) {
    return _then(
      _$RecipeDetailImpl(
        summary: null == summary
            ? _value.summary
            : summary // ignore: cast_nullable_to_non_nullable
                  as RecipeSummary,
        defaultBranchName: null == defaultBranchName
            ? _value.defaultBranchName
            : defaultBranchName // ignore: cast_nullable_to_non_nullable
                  as String,
        headCommit: null == headCommit
            ? _value.headCommit
            : headCommit // ignore: cast_nullable_to_non_nullable
                  as CommitView,
      ),
    );
  }
}

/// @nodoc

class _$RecipeDetailImpl implements _RecipeDetail {
  const _$RecipeDetailImpl({
    required this.summary,
    required this.defaultBranchName,
    required this.headCommit,
  });

  @override
  final RecipeSummary summary;
  @override
  final String defaultBranchName;
  @override
  final CommitView headCommit;

  @override
  String toString() {
    return 'RecipeDetail(summary: $summary, defaultBranchName: $defaultBranchName, headCommit: $headCommit)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecipeDetailImpl &&
            (identical(other.summary, summary) || other.summary == summary) &&
            (identical(other.defaultBranchName, defaultBranchName) ||
                other.defaultBranchName == defaultBranchName) &&
            (identical(other.headCommit, headCommit) ||
                other.headCommit == headCommit));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, summary, defaultBranchName, headCommit);

  /// Create a copy of RecipeDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecipeDetailImplCopyWith<_$RecipeDetailImpl> get copyWith =>
      __$$RecipeDetailImplCopyWithImpl<_$RecipeDetailImpl>(this, _$identity);
}

abstract class _RecipeDetail implements RecipeDetail {
  const factory _RecipeDetail({
    required final RecipeSummary summary,
    required final String defaultBranchName,
    required final CommitView headCommit,
  }) = _$RecipeDetailImpl;

  @override
  RecipeSummary get summary;
  @override
  String get defaultBranchName;
  @override
  CommitView get headCommit;

  /// Create a copy of RecipeDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecipeDetailImplCopyWith<_$RecipeDetailImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
