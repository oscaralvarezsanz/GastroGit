// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_history_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$RecipeHistoryState {
  List<CommitSummaryItem> get commits => throw _privateConstructorUsedError;
  List<CommitSummaryItem> get allCommits => throw _privateConstructorUsedError;
  List<BranchView> get branches => throw _privateConstructorUsedError;
  List<GraphRowLayout> get layouts => throw _privateConstructorUsedError;
  String? get activeBranch => throw _privateConstructorUsedError;
  bool get firstParentOnly => throw _privateConstructorUsedError;
  String? get selectedCommitHash => throw _privateConstructorUsedError;
  String? get nextCursor => throw _privateConstructorUsedError;
  bool get hasMore => throw _privateConstructorUsedError;
  bool get isLoadingMore => throw _privateConstructorUsedError;

  /// Create a copy of RecipeHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecipeHistoryStateCopyWith<RecipeHistoryState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecipeHistoryStateCopyWith<$Res> {
  factory $RecipeHistoryStateCopyWith(
    RecipeHistoryState value,
    $Res Function(RecipeHistoryState) then,
  ) = _$RecipeHistoryStateCopyWithImpl<$Res, RecipeHistoryState>;
  @useResult
  $Res call({
    List<CommitSummaryItem> commits,
    List<CommitSummaryItem> allCommits,
    List<BranchView> branches,
    List<GraphRowLayout> layouts,
    String? activeBranch,
    bool firstParentOnly,
    String? selectedCommitHash,
    String? nextCursor,
    bool hasMore,
    bool isLoadingMore,
  });
}

/// @nodoc
class _$RecipeHistoryStateCopyWithImpl<$Res, $Val extends RecipeHistoryState>
    implements $RecipeHistoryStateCopyWith<$Res> {
  _$RecipeHistoryStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecipeHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? commits = null,
    Object? allCommits = null,
    Object? branches = null,
    Object? layouts = null,
    Object? activeBranch = freezed,
    Object? firstParentOnly = null,
    Object? selectedCommitHash = freezed,
    Object? nextCursor = freezed,
    Object? hasMore = null,
    Object? isLoadingMore = null,
  }) {
    return _then(
      _value.copyWith(
            commits: null == commits
                ? _value.commits
                : commits // ignore: cast_nullable_to_non_nullable
                      as List<CommitSummaryItem>,
            allCommits: null == allCommits
                ? _value.allCommits
                : allCommits // ignore: cast_nullable_to_non_nullable
                      as List<CommitSummaryItem>,
            branches: null == branches
                ? _value.branches
                : branches // ignore: cast_nullable_to_non_nullable
                      as List<BranchView>,
            layouts: null == layouts
                ? _value.layouts
                : layouts // ignore: cast_nullable_to_non_nullable
                      as List<GraphRowLayout>,
            activeBranch: freezed == activeBranch
                ? _value.activeBranch
                : activeBranch // ignore: cast_nullable_to_non_nullable
                      as String?,
            firstParentOnly: null == firstParentOnly
                ? _value.firstParentOnly
                : firstParentOnly // ignore: cast_nullable_to_non_nullable
                      as bool,
            selectedCommitHash: freezed == selectedCommitHash
                ? _value.selectedCommitHash
                : selectedCommitHash // ignore: cast_nullable_to_non_nullable
                      as String?,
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
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$RecipeHistoryStateImplCopyWith<$Res>
    implements $RecipeHistoryStateCopyWith<$Res> {
  factory _$$RecipeHistoryStateImplCopyWith(
    _$RecipeHistoryStateImpl value,
    $Res Function(_$RecipeHistoryStateImpl) then,
  ) = __$$RecipeHistoryStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<CommitSummaryItem> commits,
    List<CommitSummaryItem> allCommits,
    List<BranchView> branches,
    List<GraphRowLayout> layouts,
    String? activeBranch,
    bool firstParentOnly,
    String? selectedCommitHash,
    String? nextCursor,
    bool hasMore,
    bool isLoadingMore,
  });
}

/// @nodoc
class __$$RecipeHistoryStateImplCopyWithImpl<$Res>
    extends _$RecipeHistoryStateCopyWithImpl<$Res, _$RecipeHistoryStateImpl>
    implements _$$RecipeHistoryStateImplCopyWith<$Res> {
  __$$RecipeHistoryStateImplCopyWithImpl(
    _$RecipeHistoryStateImpl _value,
    $Res Function(_$RecipeHistoryStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecipeHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? commits = null,
    Object? allCommits = null,
    Object? branches = null,
    Object? layouts = null,
    Object? activeBranch = freezed,
    Object? firstParentOnly = null,
    Object? selectedCommitHash = freezed,
    Object? nextCursor = freezed,
    Object? hasMore = null,
    Object? isLoadingMore = null,
  }) {
    return _then(
      _$RecipeHistoryStateImpl(
        commits: null == commits
            ? _value._commits
            : commits // ignore: cast_nullable_to_non_nullable
                  as List<CommitSummaryItem>,
        allCommits: null == allCommits
            ? _value._allCommits
            : allCommits // ignore: cast_nullable_to_non_nullable
                  as List<CommitSummaryItem>,
        branches: null == branches
            ? _value._branches
            : branches // ignore: cast_nullable_to_non_nullable
                  as List<BranchView>,
        layouts: null == layouts
            ? _value._layouts
            : layouts // ignore: cast_nullable_to_non_nullable
                  as List<GraphRowLayout>,
        activeBranch: freezed == activeBranch
            ? _value.activeBranch
            : activeBranch // ignore: cast_nullable_to_non_nullable
                  as String?,
        firstParentOnly: null == firstParentOnly
            ? _value.firstParentOnly
            : firstParentOnly // ignore: cast_nullable_to_non_nullable
                  as bool,
        selectedCommitHash: freezed == selectedCommitHash
            ? _value.selectedCommitHash
            : selectedCommitHash // ignore: cast_nullable_to_non_nullable
                  as String?,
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
      ),
    );
  }
}

/// @nodoc

class _$RecipeHistoryStateImpl implements _RecipeHistoryState {
  const _$RecipeHistoryStateImpl({
    required final List<CommitSummaryItem> commits,
    required final List<CommitSummaryItem> allCommits,
    required final List<BranchView> branches,
    required final List<GraphRowLayout> layouts,
    this.activeBranch,
    this.firstParentOnly = false,
    this.selectedCommitHash,
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingMore = false,
  }) : _commits = commits,
       _allCommits = allCommits,
       _branches = branches,
       _layouts = layouts;

  final List<CommitSummaryItem> _commits;
  @override
  List<CommitSummaryItem> get commits {
    if (_commits is EqualUnmodifiableListView) return _commits;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_commits);
  }

  final List<CommitSummaryItem> _allCommits;
  @override
  List<CommitSummaryItem> get allCommits {
    if (_allCommits is EqualUnmodifiableListView) return _allCommits;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allCommits);
  }

  final List<BranchView> _branches;
  @override
  List<BranchView> get branches {
    if (_branches is EqualUnmodifiableListView) return _branches;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_branches);
  }

  final List<GraphRowLayout> _layouts;
  @override
  List<GraphRowLayout> get layouts {
    if (_layouts is EqualUnmodifiableListView) return _layouts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_layouts);
  }

  @override
  final String? activeBranch;
  @override
  @JsonKey()
  final bool firstParentOnly;
  @override
  final String? selectedCommitHash;
  @override
  final String? nextCursor;
  @override
  @JsonKey()
  final bool hasMore;
  @override
  @JsonKey()
  final bool isLoadingMore;

  @override
  String toString() {
    return 'RecipeHistoryState(commits: $commits, allCommits: $allCommits, branches: $branches, layouts: $layouts, activeBranch: $activeBranch, firstParentOnly: $firstParentOnly, selectedCommitHash: $selectedCommitHash, nextCursor: $nextCursor, hasMore: $hasMore, isLoadingMore: $isLoadingMore)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecipeHistoryStateImpl &&
            const DeepCollectionEquality().equals(other._commits, _commits) &&
            const DeepCollectionEquality().equals(
              other._allCommits,
              _allCommits,
            ) &&
            const DeepCollectionEquality().equals(other._branches, _branches) &&
            const DeepCollectionEquality().equals(other._layouts, _layouts) &&
            (identical(other.activeBranch, activeBranch) ||
                other.activeBranch == activeBranch) &&
            (identical(other.firstParentOnly, firstParentOnly) ||
                other.firstParentOnly == firstParentOnly) &&
            (identical(other.selectedCommitHash, selectedCommitHash) ||
                other.selectedCommitHash == selectedCommitHash) &&
            (identical(other.nextCursor, nextCursor) ||
                other.nextCursor == nextCursor) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore) &&
            (identical(other.isLoadingMore, isLoadingMore) ||
                other.isLoadingMore == isLoadingMore));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    const DeepCollectionEquality().hash(_commits),
    const DeepCollectionEquality().hash(_allCommits),
    const DeepCollectionEquality().hash(_branches),
    const DeepCollectionEquality().hash(_layouts),
    activeBranch,
    firstParentOnly,
    selectedCommitHash,
    nextCursor,
    hasMore,
    isLoadingMore,
  );

  /// Create a copy of RecipeHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecipeHistoryStateImplCopyWith<_$RecipeHistoryStateImpl> get copyWith =>
      __$$RecipeHistoryStateImplCopyWithImpl<_$RecipeHistoryStateImpl>(
        this,
        _$identity,
      );
}

abstract class _RecipeHistoryState implements RecipeHistoryState {
  const factory _RecipeHistoryState({
    required final List<CommitSummaryItem> commits,
    required final List<CommitSummaryItem> allCommits,
    required final List<BranchView> branches,
    required final List<GraphRowLayout> layouts,
    final String? activeBranch,
    final bool firstParentOnly,
    final String? selectedCommitHash,
    final String? nextCursor,
    final bool hasMore,
    final bool isLoadingMore,
  }) = _$RecipeHistoryStateImpl;

  @override
  List<CommitSummaryItem> get commits;
  @override
  List<CommitSummaryItem> get allCommits;
  @override
  List<BranchView> get branches;
  @override
  List<GraphRowLayout> get layouts;
  @override
  String? get activeBranch;
  @override
  bool get firstParentOnly;
  @override
  String? get selectedCommitHash;
  @override
  String? get nextCursor;
  @override
  bool get hasMore;
  @override
  bool get isLoadingMore;

  /// Create a copy of RecipeHistoryState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecipeHistoryStateImplCopyWith<_$RecipeHistoryStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
