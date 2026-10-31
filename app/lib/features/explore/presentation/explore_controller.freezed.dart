// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'explore_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ExploreFeedState {
  String get query => throw _privateConstructorUsedError;
  List<RecipeSummary> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  bool get hasMore => throw _privateConstructorUsedError;
  bool get isLoadingMore => throw _privateConstructorUsedError;
  AppFailure? get loadMoreFailure => throw _privateConstructorUsedError;

  /// Create a copy of ExploreFeedState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ExploreFeedStateCopyWith<ExploreFeedState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ExploreFeedStateCopyWith<$Res> {
  factory $ExploreFeedStateCopyWith(
    ExploreFeedState value,
    $Res Function(ExploreFeedState) then,
  ) = _$ExploreFeedStateCopyWithImpl<$Res, ExploreFeedState>;
  @useResult
  $Res call({
    String query,
    List<RecipeSummary> items,
    String? nextCursor,
    bool hasMore,
    bool isLoadingMore,
    AppFailure? loadMoreFailure,
  });
}

/// @nodoc
class _$ExploreFeedStateCopyWithImpl<$Res, $Val extends ExploreFeedState>
    implements $ExploreFeedStateCopyWith<$Res> {
  _$ExploreFeedStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ExploreFeedState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? query = null,
    Object? items = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
    Object? isLoadingMore = null,
    Object? loadMoreFailure = freezed,
  }) {
    return _then(
      _value.copyWith(
            query: null == query
                ? _value.query
                : query // ignore: cast_nullable_to_non_nullable
                      as String,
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
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ExploreFeedStateImplCopyWith<$Res>
    implements $ExploreFeedStateCopyWith<$Res> {
  factory _$$ExploreFeedStateImplCopyWith(
    _$ExploreFeedStateImpl value,
    $Res Function(_$ExploreFeedStateImpl) then,
  ) = __$$ExploreFeedStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String query,
    List<RecipeSummary> items,
    String? nextCursor,
    bool hasMore,
    bool isLoadingMore,
    AppFailure? loadMoreFailure,
  });
}

/// @nodoc
class __$$ExploreFeedStateImplCopyWithImpl<$Res>
    extends _$ExploreFeedStateCopyWithImpl<$Res, _$ExploreFeedStateImpl>
    implements _$$ExploreFeedStateImplCopyWith<$Res> {
  __$$ExploreFeedStateImplCopyWithImpl(
    _$ExploreFeedStateImpl _value,
    $Res Function(_$ExploreFeedStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ExploreFeedState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? query = null,
    Object? items = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
    Object? isLoadingMore = null,
    Object? loadMoreFailure = freezed,
  }) {
    return _then(
      _$ExploreFeedStateImpl(
        query: null == query
            ? _value.query
            : query // ignore: cast_nullable_to_non_nullable
                  as String,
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
      ),
    );
  }
}

/// @nodoc

class _$ExploreFeedStateImpl implements _ExploreFeedState {
  const _$ExploreFeedStateImpl({
    this.query = '',
    final List<RecipeSummary> items = const <RecipeSummary>[],
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreFailure,
  }) : _items = items;

  @override
  @JsonKey()
  final String query;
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
  String toString() {
    return 'ExploreFeedState(query: $query, items: $items, nextCursor: $nextCursor, hasMore: $hasMore, isLoadingMore: $isLoadingMore, loadMoreFailure: $loadMoreFailure)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ExploreFeedStateImpl &&
            (identical(other.query, query) || other.query == query) &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore) &&
            (identical(other.isLoadingMore, isLoadingMore) ||
                other.isLoadingMore == isLoadingMore) &&
            (identical(other.loadMoreFailure, loadMoreFailure) ||
                other.loadMoreFailure == loadMoreFailure));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    query,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
    hasMore,
    isLoadingMore,
    loadMoreFailure,
  );

  /// Create a copy of ExploreFeedState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ExploreFeedStateImplCopyWith<_$ExploreFeedStateImpl> get copyWith =>
      __$$ExploreFeedStateImplCopyWithImpl<_$ExploreFeedStateImpl>(
        this,
        _$identity,
      );
}

abstract class _ExploreFeedState implements ExploreFeedState {
  const factory _ExploreFeedState({
    final String query,
    final List<RecipeSummary> items,
    final String? nextCursor,
    final bool hasMore,
    final bool isLoadingMore,
    final AppFailure? loadMoreFailure,
  }) = _$ExploreFeedStateImpl;

  @override
  String get query;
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

  /// Create a copy of ExploreFeedState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ExploreFeedStateImplCopyWith<_$ExploreFeedStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
