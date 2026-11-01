// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_detail_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$RecipeDetailState {
  RecipeDetail get recipe => throw _privateConstructorUsedError;
  List<BranchView> get branches => throw _privateConstructorUsedError;
  BranchView get activeBranch => throw _privateConstructorUsedError;
  CommitDetail get headCommit => throw _privateConstructorUsedError;
  double get multiplier => throw _privateConstructorUsedError;
  int get servings => throw _privateConstructorUsedError;
  bool get isBakersPercentageActive => throw _privateConstructorUsedError;
  bool get isMutating => throw _privateConstructorUsedError;

  /// Create a copy of RecipeDetailState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecipeDetailStateCopyWith<RecipeDetailState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecipeDetailStateCopyWith<$Res> {
  factory $RecipeDetailStateCopyWith(
    RecipeDetailState value,
    $Res Function(RecipeDetailState) then,
  ) = _$RecipeDetailStateCopyWithImpl<$Res, RecipeDetailState>;
  @useResult
  $Res call({
    RecipeDetail recipe,
    List<BranchView> branches,
    BranchView activeBranch,
    CommitDetail headCommit,
    double multiplier,
    int servings,
    bool isBakersPercentageActive,
    bool isMutating,
  });

  $RecipeDetailCopyWith<$Res> get recipe;
  $BranchViewCopyWith<$Res> get activeBranch;
  $CommitDetailCopyWith<$Res> get headCommit;
}

/// @nodoc
class _$RecipeDetailStateCopyWithImpl<$Res, $Val extends RecipeDetailState>
    implements $RecipeDetailStateCopyWith<$Res> {
  _$RecipeDetailStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecipeDetailState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? recipe = null,
    Object? branches = null,
    Object? activeBranch = null,
    Object? headCommit = null,
    Object? multiplier = null,
    Object? servings = null,
    Object? isBakersPercentageActive = null,
    Object? isMutating = null,
  }) {
    return _then(
      _value.copyWith(
            recipe: null == recipe
                ? _value.recipe
                : recipe // ignore: cast_nullable_to_non_nullable
                      as RecipeDetail,
            branches: null == branches
                ? _value.branches
                : branches // ignore: cast_nullable_to_non_nullable
                      as List<BranchView>,
            activeBranch: null == activeBranch
                ? _value.activeBranch
                : activeBranch // ignore: cast_nullable_to_non_nullable
                      as BranchView,
            headCommit: null == headCommit
                ? _value.headCommit
                : headCommit // ignore: cast_nullable_to_non_nullable
                      as CommitDetail,
            multiplier: null == multiplier
                ? _value.multiplier
                : multiplier // ignore: cast_nullable_to_non_nullable
                      as double,
            servings: null == servings
                ? _value.servings
                : servings // ignore: cast_nullable_to_non_nullable
                      as int,
            isBakersPercentageActive: null == isBakersPercentageActive
                ? _value.isBakersPercentageActive
                : isBakersPercentageActive // ignore: cast_nullable_to_non_nullable
                      as bool,
            isMutating: null == isMutating
                ? _value.isMutating
                : isMutating // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }

  /// Create a copy of RecipeDetailState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RecipeDetailCopyWith<$Res> get recipe {
    return $RecipeDetailCopyWith<$Res>(_value.recipe, (value) {
      return _then(_value.copyWith(recipe: value) as $Val);
    });
  }

  /// Create a copy of RecipeDetailState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BranchViewCopyWith<$Res> get activeBranch {
    return $BranchViewCopyWith<$Res>(_value.activeBranch, (value) {
      return _then(_value.copyWith(activeBranch: value) as $Val);
    });
  }

  /// Create a copy of RecipeDetailState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CommitDetailCopyWith<$Res> get headCommit {
    return $CommitDetailCopyWith<$Res>(_value.headCommit, (value) {
      return _then(_value.copyWith(headCommit: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$RecipeDetailStateImplCopyWith<$Res>
    implements $RecipeDetailStateCopyWith<$Res> {
  factory _$$RecipeDetailStateImplCopyWith(
    _$RecipeDetailStateImpl value,
    $Res Function(_$RecipeDetailStateImpl) then,
  ) = __$$RecipeDetailStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    RecipeDetail recipe,
    List<BranchView> branches,
    BranchView activeBranch,
    CommitDetail headCommit,
    double multiplier,
    int servings,
    bool isBakersPercentageActive,
    bool isMutating,
  });

  @override
  $RecipeDetailCopyWith<$Res> get recipe;
  @override
  $BranchViewCopyWith<$Res> get activeBranch;
  @override
  $CommitDetailCopyWith<$Res> get headCommit;
}

/// @nodoc
class __$$RecipeDetailStateImplCopyWithImpl<$Res>
    extends _$RecipeDetailStateCopyWithImpl<$Res, _$RecipeDetailStateImpl>
    implements _$$RecipeDetailStateImplCopyWith<$Res> {
  __$$RecipeDetailStateImplCopyWithImpl(
    _$RecipeDetailStateImpl _value,
    $Res Function(_$RecipeDetailStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecipeDetailState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? recipe = null,
    Object? branches = null,
    Object? activeBranch = null,
    Object? headCommit = null,
    Object? multiplier = null,
    Object? servings = null,
    Object? isBakersPercentageActive = null,
    Object? isMutating = null,
  }) {
    return _then(
      _$RecipeDetailStateImpl(
        recipe: null == recipe
            ? _value.recipe
            : recipe // ignore: cast_nullable_to_non_nullable
                  as RecipeDetail,
        branches: null == branches
            ? _value._branches
            : branches // ignore: cast_nullable_to_non_nullable
                  as List<BranchView>,
        activeBranch: null == activeBranch
            ? _value.activeBranch
            : activeBranch // ignore: cast_nullable_to_non_nullable
                  as BranchView,
        headCommit: null == headCommit
            ? _value.headCommit
            : headCommit // ignore: cast_nullable_to_non_nullable
                  as CommitDetail,
        multiplier: null == multiplier
            ? _value.multiplier
            : multiplier // ignore: cast_nullable_to_non_nullable
                  as double,
        servings: null == servings
            ? _value.servings
            : servings // ignore: cast_nullable_to_non_nullable
                  as int,
        isBakersPercentageActive: null == isBakersPercentageActive
            ? _value.isBakersPercentageActive
            : isBakersPercentageActive // ignore: cast_nullable_to_non_nullable
                  as bool,
        isMutating: null == isMutating
            ? _value.isMutating
            : isMutating // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$RecipeDetailStateImpl extends _RecipeDetailState {
  const _$RecipeDetailStateImpl({
    required this.recipe,
    required final List<BranchView> branches,
    required this.activeBranch,
    required this.headCommit,
    this.multiplier = 1.0,
    required this.servings,
    this.isBakersPercentageActive = false,
    this.isMutating = false,
  }) : _branches = branches,
       super._();

  @override
  final RecipeDetail recipe;
  final List<BranchView> _branches;
  @override
  List<BranchView> get branches {
    if (_branches is EqualUnmodifiableListView) return _branches;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_branches);
  }

  @override
  final BranchView activeBranch;
  @override
  final CommitDetail headCommit;
  @override
  @JsonKey()
  final double multiplier;
  @override
  final int servings;
  @override
  @JsonKey()
  final bool isBakersPercentageActive;
  @override
  @JsonKey()
  final bool isMutating;

  @override
  String toString() {
    return 'RecipeDetailState(recipe: $recipe, branches: $branches, activeBranch: $activeBranch, headCommit: $headCommit, multiplier: $multiplier, servings: $servings, isBakersPercentageActive: $isBakersPercentageActive, isMutating: $isMutating)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecipeDetailStateImpl &&
            (identical(other.recipe, recipe) || other.recipe == recipe) &&
            const DeepCollectionEquality().equals(other._branches, _branches) &&
            (identical(other.activeBranch, activeBranch) ||
                other.activeBranch == activeBranch) &&
            (identical(other.headCommit, headCommit) ||
                other.headCommit == headCommit) &&
            (identical(other.multiplier, multiplier) ||
                other.multiplier == multiplier) &&
            (identical(other.servings, servings) ||
                other.servings == servings) &&
            (identical(
                  other.isBakersPercentageActive,
                  isBakersPercentageActive,
                ) ||
                other.isBakersPercentageActive == isBakersPercentageActive) &&
            (identical(other.isMutating, isMutating) ||
                other.isMutating == isMutating));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    recipe,
    const DeepCollectionEquality().hash(_branches),
    activeBranch,
    headCommit,
    multiplier,
    servings,
    isBakersPercentageActive,
    isMutating,
  );

  /// Create a copy of RecipeDetailState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecipeDetailStateImplCopyWith<_$RecipeDetailStateImpl> get copyWith =>
      __$$RecipeDetailStateImplCopyWithImpl<_$RecipeDetailStateImpl>(
        this,
        _$identity,
      );
}

abstract class _RecipeDetailState extends RecipeDetailState {
  const factory _RecipeDetailState({
    required final RecipeDetail recipe,
    required final List<BranchView> branches,
    required final BranchView activeBranch,
    required final CommitDetail headCommit,
    final double multiplier,
    required final int servings,
    final bool isBakersPercentageActive,
    final bool isMutating,
  }) = _$RecipeDetailStateImpl;
  const _RecipeDetailState._() : super._();

  @override
  RecipeDetail get recipe;
  @override
  List<BranchView> get branches;
  @override
  BranchView get activeBranch;
  @override
  CommitDetail get headCommit;
  @override
  double get multiplier;
  @override
  int get servings;
  @override
  bool get isBakersPercentageActive;
  @override
  bool get isMutating;

  /// Create a copy of RecipeDetailState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecipeDetailStateImplCopyWith<_$RecipeDetailStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
