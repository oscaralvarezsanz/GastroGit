// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cursor_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CursorPage<T> {
  List<T> get items => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  bool get hasMore => throw _privateConstructorUsedError;

  /// Create a copy of CursorPage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CursorPageCopyWith<T, CursorPage<T>> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CursorPageCopyWith<T, $Res> {
  factory $CursorPageCopyWith(
    CursorPage<T> value,
    $Res Function(CursorPage<T>) then,
  ) = _$CursorPageCopyWithImpl<T, $Res, CursorPage<T>>;
  @useResult
  $Res call({List<T> items, String? nextCursor, bool hasMore});
}

/// @nodoc
class _$CursorPageCopyWithImpl<T, $Res, $Val extends CursorPage<T>>
    implements $CursorPageCopyWith<T, $Res> {
  _$CursorPageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CursorPage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
  }) {
    return _then(
      _value.copyWith(
            items: null == items
                ? _value.items
                : items // ignore: cast_nullable_to_non_nullable
                      as List<T>,
            nextCursor: freezed == nextCursor
                ? _value.nextCursor
                : nextCursor // ignore: cast_nullable_to_non_nullable
                      as String?,
            hasMore: null == hasMore
                ? _value.hasMore
                : hasMore // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CursorPageImplCopyWith<T, $Res>
    implements $CursorPageCopyWith<T, $Res> {
  factory _$$CursorPageImplCopyWith(
    _$CursorPageImpl<T> value,
    $Res Function(_$CursorPageImpl<T>) then,
  ) = __$$CursorPageImplCopyWithImpl<T, $Res>;
  @override
  @useResult
  $Res call({List<T> items, String? nextCursor, bool hasMore});
}

/// @nodoc
class __$$CursorPageImplCopyWithImpl<T, $Res>
    extends _$CursorPageCopyWithImpl<T, $Res, _$CursorPageImpl<T>>
    implements _$$CursorPageImplCopyWith<T, $Res> {
  __$$CursorPageImplCopyWithImpl(
    _$CursorPageImpl<T> _value,
    $Res Function(_$CursorPageImpl<T>) _then,
  ) : super(_value, _then);

  /// Create a copy of CursorPage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
  }) {
    return _then(
      _$CursorPageImpl<T>(
        items: null == items
            ? _value._items
            : items // ignore: cast_nullable_to_non_nullable
                  as List<T>,
        nextCursor: freezed == nextCursor
            ? _value.nextCursor
            : nextCursor // ignore: cast_nullable_to_non_nullable
                  as String?,
        hasMore: null == hasMore
            ? _value.hasMore
            : hasMore // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$CursorPageImpl<T> implements _CursorPage<T> {
  const _$CursorPageImpl({
    required final List<T> items,
    this.nextCursor,
    required this.hasMore,
  }) : _items = items;

  final List<T> _items;
  @override
  List<T> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? nextCursor;
  @override
  final bool hasMore;

  @override
  String toString() {
    return 'CursorPage<$T>(items: $items, nextCursor: $nextCursor, hasMore: $hasMore)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CursorPageImpl<T> &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_items),
    nextCursor,
    hasMore,
  );

  /// Create a copy of CursorPage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CursorPageImplCopyWith<T, _$CursorPageImpl<T>> get copyWith =>
      __$$CursorPageImplCopyWithImpl<T, _$CursorPageImpl<T>>(this, _$identity);
}

abstract class _CursorPage<T> implements CursorPage<T> {
  const factory _CursorPage({
    required final List<T> items,
    final String? nextCursor,
    required final bool hasMore,
  }) = _$CursorPageImpl<T>;

  @override
  List<T> get items;
  @override
  String? get nextCursor;
  @override
  bool get hasMore;

  /// Create a copy of CursorPage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CursorPageImplCopyWith<T, _$CursorPageImpl<T>> get copyWith =>
      throw _privateConstructorUsedError;
}
