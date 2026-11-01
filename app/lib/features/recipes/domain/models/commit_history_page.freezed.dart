// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'commit_history_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CommitHistoryPage {
  List<CommitSummaryItem> get commits => throw _privateConstructorUsedError;
  List<BranchView> get branches => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  bool get hasMore => throw _privateConstructorUsedError;

  /// Create a copy of CommitHistoryPage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CommitHistoryPageCopyWith<CommitHistoryPage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CommitHistoryPageCopyWith<$Res> {
  factory $CommitHistoryPageCopyWith(
    CommitHistoryPage value,
    $Res Function(CommitHistoryPage) then,
  ) = _$CommitHistoryPageCopyWithImpl<$Res, CommitHistoryPage>;
  @useResult
  $Res call({
    List<CommitSummaryItem> commits,
    List<BranchView> branches,
    String? nextCursor,
    bool hasMore,
  });
}

/// @nodoc
class _$CommitHistoryPageCopyWithImpl<$Res, $Val extends CommitHistoryPage>
    implements $CommitHistoryPageCopyWith<$Res> {
  _$CommitHistoryPageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CommitHistoryPage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? commits = null,
    Object? branches = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
  }) {
    return _then(
      _value.copyWith(
            commits: null == commits
                ? _value.commits
                : commits // ignore: cast_nullable_to_non_nullable
                      as List<CommitSummaryItem>,
            branches: null == branches
                ? _value.branches
                : branches // ignore: cast_nullable_to_non_nullable
                      as List<BranchView>,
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
abstract class _$$CommitHistoryPageImplCopyWith<$Res>
    implements $CommitHistoryPageCopyWith<$Res> {
  factory _$$CommitHistoryPageImplCopyWith(
    _$CommitHistoryPageImpl value,
    $Res Function(_$CommitHistoryPageImpl) then,
  ) = __$$CommitHistoryPageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<CommitSummaryItem> commits,
    List<BranchView> branches,
    String? nextCursor,
    bool hasMore,
  });
}

/// @nodoc
class __$$CommitHistoryPageImplCopyWithImpl<$Res>
    extends _$CommitHistoryPageCopyWithImpl<$Res, _$CommitHistoryPageImpl>
    implements _$$CommitHistoryPageImplCopyWith<$Res> {
  __$$CommitHistoryPageImplCopyWithImpl(
    _$CommitHistoryPageImpl _value,
    $Res Function(_$CommitHistoryPageImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CommitHistoryPage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? commits = null,
    Object? branches = null,
    Object? nextCursor = freezed,
    Object? hasMore = null,
  }) {
    return _then(
      _$CommitHistoryPageImpl(
        commits: null == commits
            ? _value._commits
            : commits // ignore: cast_nullable_to_non_nullable
                  as List<CommitSummaryItem>,
        branches: null == branches
            ? _value._branches
            : branches // ignore: cast_nullable_to_non_nullable
                  as List<BranchView>,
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

class _$CommitHistoryPageImpl implements _CommitHistoryPage {
  const _$CommitHistoryPageImpl({
    required final List<CommitSummaryItem> commits,
    required final List<BranchView> branches,
    this.nextCursor,
    required this.hasMore,
  }) : _commits = commits,
       _branches = branches;

  final List<CommitSummaryItem> _commits;
  @override
  List<CommitSummaryItem> get commits {
    if (_commits is EqualUnmodifiableListView) return _commits;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_commits);
  }

  final List<BranchView> _branches;
  @override
  List<BranchView> get branches {
    if (_branches is EqualUnmodifiableListView) return _branches;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_branches);
  }

  @override
  final String? nextCursor;
  @override
  final bool hasMore;

  @override
  String toString() {
    return 'CommitHistoryPage(commits: $commits, branches: $branches, nextCursor: $nextCursor, hasMore: $hasMore)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CommitHistoryPageImpl &&
            const DeepCollectionEquality().equals(other._commits, _commits) &&
            const DeepCollectionEquality().equals(other._branches, _branches) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_commits),
    const DeepCollectionEquality().hash(_branches),
    nextCursor,
    hasMore,
  );

  /// Create a copy of CommitHistoryPage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CommitHistoryPageImplCopyWith<_$CommitHistoryPageImpl> get copyWith =>
      __$$CommitHistoryPageImplCopyWithImpl<_$CommitHistoryPageImpl>(
        this,
        _$identity,
      );
}

abstract class _CommitHistoryPage implements CommitHistoryPage {
  const factory _CommitHistoryPage({
    required final List<CommitSummaryItem> commits,
    required final List<BranchView> branches,
    final String? nextCursor,
    required final bool hasMore,
  }) = _$CommitHistoryPageImpl;

  @override
  List<CommitSummaryItem> get commits;
  @override
  List<BranchView> get branches;
  @override
  String? get nextCursor;
  @override
  bool get hasMore;

  /// Create a copy of CommitHistoryPage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CommitHistoryPageImplCopyWith<_$CommitHistoryPageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
