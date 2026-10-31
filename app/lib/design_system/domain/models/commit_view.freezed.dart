// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'commit_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CommitView {
  String get hash => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  String? get authorHandle => throw _privateConstructorUsedError;
  String? get authorName => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  bool get isMerge => throw _privateConstructorUsedError;

  /// Create a copy of CommitView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CommitViewCopyWith<CommitView> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CommitViewCopyWith<$Res> {
  factory $CommitViewCopyWith(
    CommitView value,
    $Res Function(CommitView) then,
  ) = _$CommitViewCopyWithImpl<$Res, CommitView>;
  @useResult
  $Res call({
    String hash,
    String message,
    String? authorHandle,
    String? authorName,
    DateTime createdAt,
    bool isMerge,
  });
}

/// @nodoc
class _$CommitViewCopyWithImpl<$Res, $Val extends CommitView>
    implements $CommitViewCopyWith<$Res> {
  _$CommitViewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CommitView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? hash = null,
    Object? message = null,
    Object? authorHandle = freezed,
    Object? authorName = freezed,
    Object? createdAt = null,
    Object? isMerge = null,
  }) {
    return _then(
      _value.copyWith(
            hash: null == hash
                ? _value.hash
                : hash // ignore: cast_nullable_to_non_nullable
                      as String,
            message: null == message
                ? _value.message
                : message // ignore: cast_nullable_to_non_nullable
                      as String,
            authorHandle: freezed == authorHandle
                ? _value.authorHandle
                : authorHandle // ignore: cast_nullable_to_non_nullable
                      as String?,
            authorName: freezed == authorName
                ? _value.authorName
                : authorName // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            isMerge: null == isMerge
                ? _value.isMerge
                : isMerge // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CommitViewImplCopyWith<$Res>
    implements $CommitViewCopyWith<$Res> {
  factory _$$CommitViewImplCopyWith(
    _$CommitViewImpl value,
    $Res Function(_$CommitViewImpl) then,
  ) = __$$CommitViewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String hash,
    String message,
    String? authorHandle,
    String? authorName,
    DateTime createdAt,
    bool isMerge,
  });
}

/// @nodoc
class __$$CommitViewImplCopyWithImpl<$Res>
    extends _$CommitViewCopyWithImpl<$Res, _$CommitViewImpl>
    implements _$$CommitViewImplCopyWith<$Res> {
  __$$CommitViewImplCopyWithImpl(
    _$CommitViewImpl _value,
    $Res Function(_$CommitViewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CommitView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? hash = null,
    Object? message = null,
    Object? authorHandle = freezed,
    Object? authorName = freezed,
    Object? createdAt = null,
    Object? isMerge = null,
  }) {
    return _then(
      _$CommitViewImpl(
        hash: null == hash
            ? _value.hash
            : hash // ignore: cast_nullable_to_non_nullable
                  as String,
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
        authorHandle: freezed == authorHandle
            ? _value.authorHandle
            : authorHandle // ignore: cast_nullable_to_non_nullable
                  as String?,
        authorName: freezed == authorName
            ? _value.authorName
            : authorName // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        isMerge: null == isMerge
            ? _value.isMerge
            : isMerge // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$CommitViewImpl implements _CommitView {
  const _$CommitViewImpl({
    required this.hash,
    required this.message,
    this.authorHandle,
    this.authorName,
    required this.createdAt,
    this.isMerge = false,
  });

  @override
  final String hash;
  @override
  final String message;
  @override
  final String? authorHandle;
  @override
  final String? authorName;
  @override
  final DateTime createdAt;
  @override
  @JsonKey()
  final bool isMerge;

  @override
  String toString() {
    return 'CommitView(hash: $hash, message: $message, authorHandle: $authorHandle, authorName: $authorName, createdAt: $createdAt, isMerge: $isMerge)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CommitViewImpl &&
            (identical(other.hash, hash) || other.hash == hash) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.authorHandle, authorHandle) ||
                other.authorHandle == authorHandle) &&
            (identical(other.authorName, authorName) ||
                other.authorName == authorName) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.isMerge, isMerge) || other.isMerge == isMerge));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    hash,
    message,
    authorHandle,
    authorName,
    createdAt,
    isMerge,
  );

  /// Create a copy of CommitView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CommitViewImplCopyWith<_$CommitViewImpl> get copyWith =>
      __$$CommitViewImplCopyWithImpl<_$CommitViewImpl>(this, _$identity);
}

abstract class _CommitView implements CommitView {
  const factory _CommitView({
    required final String hash,
    required final String message,
    final String? authorHandle,
    final String? authorName,
    required final DateTime createdAt,
    final bool isMerge,
  }) = _$CommitViewImpl;

  @override
  String get hash;
  @override
  String get message;
  @override
  String? get authorHandle;
  @override
  String? get authorName;
  @override
  DateTime get createdAt;
  @override
  bool get isMerge;

  /// Create a copy of CommitView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CommitViewImplCopyWith<_$CommitViewImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
