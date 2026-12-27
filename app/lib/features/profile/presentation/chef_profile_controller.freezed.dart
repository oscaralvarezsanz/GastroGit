// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chef_profile_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ChefProfileState {
  ChefProfile get profile => throw _privateConstructorUsedError;
  List<RecipeSummary> get recipes => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  bool get hasMore => throw _privateConstructorUsedError;
  bool get isLoadingMore => throw _privateConstructorUsedError;
  bool get isUpdatingAvatar => throw _privateConstructorUsedError;
  double? get avatarUploadProgress => throw _privateConstructorUsedError;
  AppFailure? get loadMoreFailure => throw _privateConstructorUsedError;
  RecipeVisibilityFilter get filter => throw _privateConstructorUsedError;

  /// Create a copy of ChefProfileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChefProfileStateCopyWith<ChefProfileState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChefProfileStateCopyWith<$Res> {
  factory $ChefProfileStateCopyWith(
    ChefProfileState value,
    $Res Function(ChefProfileState) then,
  ) = _$ChefProfileStateCopyWithImpl<$Res, ChefProfileState>;
  @useResult
  $Res call({
    ChefProfile profile,
    List<RecipeSummary> recipes,
    String? nextCursor,
    bool hasMore,
    bool isLoadingMore,
    bool isUpdatingAvatar,
    double? avatarUploadProgress,
    AppFailure? loadMoreFailure,
    RecipeVisibilityFilter filter,
  });

  $ChefProfileCopyWith<$Res> get profile;
}

/// @nodoc
class _$ChefProfileStateCopyWithImpl<$Res, $Val extends ChefProfileState>
    implements $ChefProfileStateCopyWith<$Res> {
  _$ChefProfileStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChefProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? profile = null,
    Object? recipes = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
    Object? isLoadingMore = null,
    Object? isUpdatingAvatar = null,
    Object? avatarUploadProgress = freezed,
    Object? loadMoreFailure = freezed,
    Object? filter = null,
  }) {
    return _then(
      _value.copyWith(
            profile: null == profile
                ? _value.profile
                : profile // ignore: cast_nullable_to_non_nullable
                      as ChefProfile,
            recipes: null == recipes
                ? _value.recipes
                : recipes // ignore: cast_nullable_to_non_nullable
                      as List<RecipeSummary>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor // ignore: cast_nullable_to_non_nullable
                      as String?,
            hasMore: null == hasMore
                ? _value.hasMore
                : hasMore // ignore: cast_nullable_to_non_nullable
                      as bool,
            isLoadingMore: null == isLoadingMore
                ? _value.isLoadingMore
                : isLoadingMore // ignore: cast_nullable_to_non_nullable
                      as bool,
            isUpdatingAvatar: null == isUpdatingAvatar
                ? _value.isUpdatingAvatar
                : isUpdatingAvatar // ignore: cast_nullable_to_non_nullable
                      as bool,
            avatarUploadProgress: freezed == avatarUploadProgress
                ? _value.avatarUploadProgress
                : avatarUploadProgress // ignore: cast_nullable_to_non_nullable
                      as double?,
            loadMoreFailure: freezed == loadMoreFailure
                ? _value.loadMoreFailure
                : loadMoreFailure // ignore: cast_nullable_to_non_nullable
                      as AppFailure?,
            filter: null == filter
                ? _value.filter
                : filter // ignore: cast_nullable_to_non_nullable
                      as RecipeVisibilityFilter,
          )
          as $Val,
    );
  }

  /// Create a copy of ChefProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ChefProfileCopyWith<$Res> get profile {
    return $ChefProfileCopyWith<$Res>(_value.profile, (value) {
      return _then(_value.copyWith(profile: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ChefProfileStateImplCopyWith<$Res>
    implements $ChefProfileStateCopyWith<$Res> {
  factory _$$ChefProfileStateImplCopyWith(
    _$ChefProfileStateImpl value,
    $Res Function(_$ChefProfileStateImpl) then,
  ) = __$$ChefProfileStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    ChefProfile profile,
    List<RecipeSummary> recipes,
    String? nextCursor,
    bool hasMore,
    bool isLoadingMore,
    bool isUpdatingAvatar,
    double? avatarUploadProgress,
    AppFailure? loadMoreFailure,
    RecipeVisibilityFilter filter,
  });

  @override
  $ChefProfileCopyWith<$Res> get profile;
}

/// @nodoc
class __$$ChefProfileStateImplCopyWithImpl<$Res>
    extends _$ChefProfileStateCopyWithImpl<$Res, _$ChefProfileStateImpl>
    implements _$$ChefProfileStateImplCopyWith<$Res> {
  __$$ChefProfileStateImplCopyWithImpl(
    _$ChefProfileStateImpl _value,
    $Res Function(_$ChefProfileStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ChefProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? profile = null,
    Object? recipes = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
    Object? isLoadingMore = null,
    Object? isUpdatingAvatar = null,
    Object? avatarUploadProgress = freezed,
    Object? loadMoreFailure = freezed,
    Object? filter = null,
  }) {
    return _then(
      _$ChefProfileStateImpl(
        profile: null == profile
            ? _value.profile
            : profile // ignore: cast_nullable_to_non_nullable
                  as ChefProfile,
        recipes: null == recipes
            ? _value._recipes
            : recipes // ignore: cast_nullable_to_non_nullable
                  as List<RecipeSummary>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor // ignore: cast_nullable_to_non_nullable
                  as String?,
        hasMore: null == hasMore
            ? _value.hasMore
            : hasMore // ignore: cast_nullable_to_non_nullable
                  as bool,
        isLoadingMore: null == isLoadingMore
            ? _value.isLoadingMore
            : isLoadingMore // ignore: cast_nullable_to_non_nullable
                  as bool,
        isUpdatingAvatar: null == isUpdatingAvatar
            ? _value.isUpdatingAvatar
            : isUpdatingAvatar // ignore: cast_nullable_to_non_nullable
                  as bool,
        avatarUploadProgress: freezed == avatarUploadProgress
            ? _value.avatarUploadProgress
            : avatarUploadProgress // ignore: cast_nullable_to_non_nullable
                  as double?,
        loadMoreFailure: freezed == loadMoreFailure
            ? _value.loadMoreFailure
            : loadMoreFailure // ignore: cast_nullable_to_non_nullable
                  as AppFailure?,
        filter: null == filter
            ? _value.filter
            : filter // ignore: cast_nullable_to_non_nullable
                  as RecipeVisibilityFilter,
      ),
    );
  }
}

/// @nodoc

class _$ChefProfileStateImpl extends _ChefProfileState {
  const _$ChefProfileStateImpl({
    required this.profile,
    final List<RecipeSummary> recipes = const <RecipeSummary>[],
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isUpdatingAvatar = false,
    this.avatarUploadProgress,
    this.loadMoreFailure,
    this.filter = RecipeVisibilityFilter.all,
  }) : _recipes = recipes,
       super._();

  @override
  final ChefProfile profile;
  final List<RecipeSummary> _recipes;
  @override
  @JsonKey()
  List<RecipeSummary> get recipes {
    if (_recipes is EqualUnmodifiableListView) return _recipes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recipes);
  }

  @override
  final String? nextCursor;
  @override
  @JsonKey()
  final bool hasMore;
  @override
  @JsonKey()
  final bool isLoadingMore;
  @override
  @JsonKey()
  final bool isUpdatingAvatar;
  @override
  final double? avatarUploadProgress;
  @override
  final AppFailure? loadMoreFailure;
  @override
  @JsonKey()
  final RecipeVisibilityFilter filter;

  @override
  String toString() {
    return 'ChefProfileState(profile: $profile, recipes: $recipes, nextCursor: $nextCursor, hasMore: $hasMore, isLoadingMore: $isLoadingMore, isUpdatingAvatar: $isUpdatingAvatar, avatarUploadProgress: $avatarUploadProgress, loadMoreFailure: $loadMoreFailure, filter: $filter)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChefProfileStateImpl &&
            (identical(other.profile, profile) || other.profile == profile) &&
            const DeepCollectionEquality().equals(other._recipes, _recipes) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore) &&
            (identical(other.isLoadingMore, isLoadingMore) ||
                other.isLoadingMore == isLoadingMore) &&
            (identical(other.isUpdatingAvatar, isUpdatingAvatar) ||
                other.isUpdatingAvatar == isUpdatingAvatar) &&
            (identical(other.avatarUploadProgress, avatarUploadProgress) ||
                other.avatarUploadProgress == avatarUploadProgress) &&
            (identical(other.loadMoreFailure, loadMoreFailure) ||
                other.loadMoreFailure == loadMoreFailure) &&
            (identical(other.filter, filter) || other.filter == filter));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    profile,
    const DeepCollectionEquality().hash(_recipes),
    nextCursor,
    hasMore,
    isLoadingMore,
    isUpdatingAvatar,
    avatarUploadProgress,
    loadMoreFailure,
    filter,
  );

  /// Create a copy of ChefProfileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChefProfileStateImplCopyWith<_$ChefProfileStateImpl> get copyWith =>
      __$$ChefProfileStateImplCopyWithImpl<_$ChefProfileStateImpl>(
        this,
        _$identity,
      );
}

abstract class _ChefProfileState extends ChefProfileState {
  const factory _ChefProfileState({
    required final ChefProfile profile,
    final List<RecipeSummary> recipes,
    final String? nextCursor,
    final bool hasMore,
    final bool isLoadingMore,
    final bool isUpdatingAvatar,
    final double? avatarUploadProgress,
    final AppFailure? loadMoreFailure,
    final RecipeVisibilityFilter filter,
  }) = _$ChefProfileStateImpl;
  const _ChefProfileState._() : super._();

  @override
  ChefProfile get profile;
  @override
  List<RecipeSummary> get recipes;
  @override
  String? get nextCursor;
  @override
  bool get hasMore;
  @override
  bool get isLoadingMore;
  @override
  bool get isUpdatingAvatar;
  @override
  double? get avatarUploadProgress;
  @override
  AppFailure? get loadMoreFailure;
  @override
  RecipeVisibilityFilter get filter;

  /// Create a copy of ChefProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChefProfileStateImplCopyWith<_$ChefProfileStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
