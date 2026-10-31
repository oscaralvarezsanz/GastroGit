// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'my_recipes_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$MyRecipesState {
  List<RecipeSummary> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  bool get hasMore => throw _privateConstructorUsedError;
  bool get isLoadingMore => throw _privateConstructorUsedError;
  AppFailure? get loadMoreFailure => throw _privateConstructorUsedError;
  RecipeVisibilityFilter get filter => throw _privateConstructorUsedError;

  /// Create a copy of MyRecipesState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MyRecipesStateCopyWith<MyRecipesState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MyRecipesStateCopyWith<$Res> {
  factory $MyRecipesStateCopyWith(
    MyRecipesState value,
    $Res Function(MyRecipesState) then,
  ) = _$MyRecipesStateCopyWithImpl<$Res, MyRecipesState>;
  @useResult
  $Res call({
    List<RecipeSummary> items,
    String? nextCursor,
    bool hasMore,
    bool isLoadingMore,
    AppFailure? loadMoreFailure,
    RecipeVisibilityFilter filter,
  });
}

/// @nodoc
class _$MyRecipesStateCopyWithImpl<$Res, $Val extends MyRecipesState>
    implements $MyRecipesStateCopyWith<$Res> {
  _$MyRecipesStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MyRecipesState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
    Object? isLoadingMore = null,
    Object? loadMoreFailure = freezed,
    Object? filter = null,
  }) {
    return _then(
      _value.copyWith(
            items: null == items
                ? _value.items
                : items // ignore: cast_nullable_to_non_nullable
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
}

/// @nodoc
abstract class _$$MyRecipesStateImplCopyWith<$Res>
    implements $MyRecipesStateCopyWith<$Res> {
  factory _$$MyRecipesStateImplCopyWith(
    _$MyRecipesStateImpl value,
    $Res Function(_$MyRecipesStateImpl) then,
  ) = __$$MyRecipesStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<RecipeSummary> items,
    String? nextCursor,
    bool hasMore,
    bool isLoadingMore,
    AppFailure? loadMoreFailure,
    RecipeVisibilityFilter filter,
  });
}

/// @nodoc
class __$$MyRecipesStateImplCopyWithImpl<$Res>
    extends _$MyRecipesStateCopyWithImpl<$Res, _$MyRecipesStateImpl>
    implements _$$MyRecipesStateImplCopyWith<$Res> {
  __$$MyRecipesStateImplCopyWithImpl(
    _$MyRecipesStateImpl _value,
    $Res Function(_$MyRecipesStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MyRecipesState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
    Object? isLoadingMore = null,
    Object? loadMoreFailure = freezed,
    Object? filter = null,
  }) {
    return _then(
      _$MyRecipesStateImpl(
        items: null == items
            ? _value._items
            : items // ignore: cast_nullable_to_non_nullable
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

class _$MyRecipesStateImpl extends _MyRecipesState {
  const _$MyRecipesStateImpl({
    final List<RecipeSummary> items = const <RecipeSummary>[],
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreFailure,
    this.filter = RecipeVisibilityFilter.all,
  }) : _items = items,
       super._();

  final List<RecipeSummary> _items;
  @override
  @JsonKey()
  List<RecipeSummary> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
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
  final AppFailure? loadMoreFailure;
  @override
  @JsonKey()
  final RecipeVisibilityFilter filter;

  @override
  String toString() {
    return 'MyRecipesState(items: $items, nextCursor: $nextCursor, hasMore: $hasMore, isLoadingMore: $isLoadingMore, loadMoreFailure: $loadMoreFailure, filter: $filter)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MyRecipesStateImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore) &&
            (identical(other.isLoadingMore, isLoadingMore) ||
                other.isLoadingMore == isLoadingMore) &&
            (identical(other.loadMoreFailure, loadMoreFailure) ||
                other.loadMoreFailure == loadMoreFailure) &&
            (identical(other.filter, filter) || other.filter == filter));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
    hasMore,
    isLoadingMore,
    loadMoreFailure,
    filter,
  );

  /// Create a copy of MyRecipesState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MyRecipesStateImplCopyWith<_$MyRecipesStateImpl> get copyWith =>
      __$$MyRecipesStateImplCopyWithImpl<_$MyRecipesStateImpl>(
        this,
        _$identity,
      );
}

abstract class _MyRecipesState extends MyRecipesState {
  const factory _MyRecipesState({
    final List<RecipeSummary> items,
    final String? nextCursor,
    final bool hasMore,
    final bool isLoadingMore,
    final AppFailure? loadMoreFailure,
    final RecipeVisibilityFilter filter,
  }) = _$MyRecipesStateImpl;
  const _MyRecipesState._() : super._();

  @override
  List<RecipeSummary> get items;
  @override
  String? get nextCursor;
  @override
  bool get hasMore;
  @override
  bool get isLoadingMore;
  @override
  AppFailure? get loadMoreFailure;
  @override
  RecipeVisibilityFilter get filter;

  /// Create a copy of MyRecipesState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MyRecipesStateImplCopyWith<_$MyRecipesStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
