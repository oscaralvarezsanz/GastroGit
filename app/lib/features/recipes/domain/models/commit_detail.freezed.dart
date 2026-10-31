// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'commit_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CommitDetail {
  String get id => throw _privateConstructorUsedError;
  String get recipeId => throw _privateConstructorUsedError;
  String get authorId => throw _privateConstructorUsedError;
  String? get parentId => throw _privateConstructorUsedError;
  String? get mergeParentId => throw _privateConstructorUsedError;
  String get hash => throw _privateConstructorUsedError;
  String get rawMessage => throw _privateConstructorUsedError;
  String get headline => throw _privateConstructorUsedError;
  String? get tastingNote => throw _privateConstructorUsedError;
  RecipeSnapshotView get snapshot => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Create a copy of CommitDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CommitDetailCopyWith<CommitDetail> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CommitDetailCopyWith<$Res> {
  factory $CommitDetailCopyWith(
    CommitDetail value,
    $Res Function(CommitDetail) then,
  ) = _$CommitDetailCopyWithImpl<$Res, CommitDetail>;
  @useResult
  $Res call({
    String id,
    String recipeId,
    String authorId,
    String? parentId,
    String? mergeParentId,
    String hash,
    String rawMessage,
    String headline,
    String? tastingNote,
    RecipeSnapshotView snapshot,
    DateTime createdAt,
  });

  $RecipeSnapshotViewCopyWith<$Res> get snapshot;
}

/// @nodoc
class _$CommitDetailCopyWithImpl<$Res, $Val extends CommitDetail>
    implements $CommitDetailCopyWith<$Res> {
  _$CommitDetailCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CommitDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? recipeId = null,
    Object? authorId = null,
    Object? parentId = freezed,
    Object? mergeParentId = freezed,
    Object? hash = null,
    Object? rawMessage = null,
    Object? headline = null,
    Object? tastingNote = freezed,
    Object? snapshot = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            recipeId: null == recipeId
                ? _value.recipeId
                : recipeId // ignore: cast_nullable_to_non_nullable
                      as String,
            authorId: null == authorId
                ? _value.authorId
                : authorId // ignore: cast_nullable_to_non_nullable
                      as String,
            parentId: freezed == parentId
                ? _value.parentId
                : parentId // ignore: cast_nullable_to_non_nullable
                      as String?,
            mergeParentId: freezed == mergeParentId
                ? _value.mergeParentId
                : mergeParentId // ignore: cast_nullable_to_non_nullable
                      as String?,
            hash: null == hash
                ? _value.hash
                : hash // ignore: cast_nullable_to_non_nullable
                      as String,
            rawMessage: null == rawMessage
                ? _value.rawMessage
                : rawMessage // ignore: cast_nullable_to_non_nullable
                      as String,
            headline: null == headline
                ? _value.headline
                : headline // ignore: cast_nullable_to_non_nullable
                      as String,
            tastingNote: freezed == tastingNote
                ? _value.tastingNote
                : tastingNote // ignore: cast_nullable_to_non_nullable
                      as String?,
            snapshot: null == snapshot
                ? _value.snapshot
                : snapshot // ignore: cast_nullable_to_non_nullable
                      as RecipeSnapshotView,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of CommitDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RecipeSnapshotViewCopyWith<$Res> get snapshot {
    return $RecipeSnapshotViewCopyWith<$Res>(_value.snapshot, (value) {
      return _then(_value.copyWith(snapshot: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$CommitDetailImplCopyWith<$Res>
    implements $CommitDetailCopyWith<$Res> {
  factory _$$CommitDetailImplCopyWith(
    _$CommitDetailImpl value,
    $Res Function(_$CommitDetailImpl) then,
  ) = __$$CommitDetailImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String recipeId,
    String authorId,
    String? parentId,
    String? mergeParentId,
    String hash,
    String rawMessage,
    String headline,
    String? tastingNote,
    RecipeSnapshotView snapshot,
    DateTime createdAt,
  });

  @override
  $RecipeSnapshotViewCopyWith<$Res> get snapshot;
}

/// @nodoc
class __$$CommitDetailImplCopyWithImpl<$Res>
    extends _$CommitDetailCopyWithImpl<$Res, _$CommitDetailImpl>
    implements _$$CommitDetailImplCopyWith<$Res> {
  __$$CommitDetailImplCopyWithImpl(
    _$CommitDetailImpl _value,
    $Res Function(_$CommitDetailImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CommitDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? recipeId = null,
    Object? authorId = null,
    Object? parentId = freezed,
    Object? mergeParentId = freezed,
    Object? hash = null,
    Object? rawMessage = null,
    Object? headline = null,
    Object? tastingNote = freezed,
    Object? snapshot = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$CommitDetailImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        recipeId: null == recipeId
            ? _value.recipeId
            : recipeId // ignore: cast_nullable_to_non_nullable
                  as String,
        authorId: null == authorId
            ? _value.authorId
            : authorId // ignore: cast_nullable_to_non_nullable
                  as String,
        parentId: freezed == parentId
            ? _value.parentId
            : parentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        mergeParentId: freezed == mergeParentId
            ? _value.mergeParentId
            : mergeParentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        hash: null == hash
            ? _value.hash
            : hash // ignore: cast_nullable_to_non_nullable
                  as String,
        rawMessage: null == rawMessage
            ? _value.rawMessage
            : rawMessage // ignore: cast_nullable_to_non_nullable
                  as String,
        headline: null == headline
            ? _value.headline
            : headline // ignore: cast_nullable_to_non_nullable
                  as String,
        tastingNote: freezed == tastingNote
            ? _value.tastingNote
            : tastingNote // ignore: cast_nullable_to_non_nullable
                  as String?,
        snapshot: null == snapshot
            ? _value.snapshot
            : snapshot // ignore: cast_nullable_to_non_nullable
                  as RecipeSnapshotView,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$CommitDetailImpl implements _CommitDetail {
  const _$CommitDetailImpl({
    required this.id,
    required this.recipeId,
    required this.authorId,
    this.parentId,
    this.mergeParentId,
    required this.hash,
    required this.rawMessage,
    required this.headline,
    this.tastingNote,
    required this.snapshot,
    required this.createdAt,
  });

  @override
  final String id;
  @override
  final String recipeId;
  @override
  final String authorId;
  @override
  final String? parentId;
  @override
  final String? mergeParentId;
  @override
  final String hash;
  @override
  final String rawMessage;
  @override
  final String headline;
  @override
  final String? tastingNote;
  @override
  final RecipeSnapshotView snapshot;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'CommitDetail(id: $id, recipeId: $recipeId, authorId: $authorId, parentId: $parentId, mergeParentId: $mergeParentId, hash: $hash, rawMessage: $rawMessage, headline: $headline, tastingNote: $tastingNote, snapshot: $snapshot, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CommitDetailImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.recipeId, recipeId) ||
                other.recipeId == recipeId) &&
            (identical(other.authorId, authorId) ||
                other.authorId == authorId) &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId) &&
            (identical(other.mergeParentId, mergeParentId) ||
                other.mergeParentId == mergeParentId) &&
            (identical(other.hash, hash) || other.hash == hash) &&
            (identical(other.rawMessage, rawMessage) ||
                other.rawMessage == rawMessage) &&
            (identical(other.headline, headline) ||
                other.headline == headline) &&
            (identical(other.tastingNote, tastingNote) ||
                other.tastingNote == tastingNote) &&
            (identical(other.snapshot, snapshot) ||
                other.snapshot == snapshot) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    recipeId,
    authorId,
    parentId,
    mergeParentId,
    hash,
    rawMessage,
    headline,
    tastingNote,
    snapshot,
    createdAt,
  );

  /// Create a copy of CommitDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CommitDetailImplCopyWith<_$CommitDetailImpl> get copyWith =>
      __$$CommitDetailImplCopyWithImpl<_$CommitDetailImpl>(this, _$identity);
}

abstract class _CommitDetail implements CommitDetail {
  const factory _CommitDetail({
    required final String id,
    required final String recipeId,
    required final String authorId,
    final String? parentId,
    final String? mergeParentId,
    required final String hash,
    required final String rawMessage,
    required final String headline,
    final String? tastingNote,
    required final RecipeSnapshotView snapshot,
    required final DateTime createdAt,
  }) = _$CommitDetailImpl;

  @override
  String get id;
  @override
  String get recipeId;
  @override
  String get authorId;
  @override
  String? get parentId;
  @override
  String? get mergeParentId;
  @override
  String get hash;
  @override
  String get rawMessage;
  @override
  String get headline;
  @override
  String? get tastingNote;
  @override
  RecipeSnapshotView get snapshot;
  @override
  DateTime get createdAt;

  /// Create a copy of CommitDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CommitDetailImplCopyWith<_$CommitDetailImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
