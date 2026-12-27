// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chef_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ChefProfile {
  String get id => throw _privateConstructorUsedError;
  String get handle => throw _privateConstructorUsedError;
  String? get displayName => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;
  MediaRefView? get avatar => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Create a copy of ChefProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChefProfileCopyWith<ChefProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChefProfileCopyWith<$Res> {
  factory $ChefProfileCopyWith(
    ChefProfile value,
    $Res Function(ChefProfile) then,
  ) = _$ChefProfileCopyWithImpl<$Res, ChefProfile>;
  @useResult
  $Res call({
    String id,
    String handle,
    String? displayName,
    String? email,
    MediaRefView? avatar,
    DateTime createdAt,
  });

  $MediaRefViewCopyWith<$Res>? get avatar;
}

/// @nodoc
class _$ChefProfileCopyWithImpl<$Res, $Val extends ChefProfile>
    implements $ChefProfileCopyWith<$Res> {
  _$ChefProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChefProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? handle = null,
    Object? displayName = freezed,
    Object? email = freezed,
    Object? avatar = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            handle: null == handle
                ? _value.handle
                : handle // ignore: cast_nullable_to_non_nullable
                      as String,
            displayName: freezed == displayName
                ? _value.displayName
                : displayName // ignore: cast_nullable_to_non_nullable
                      as String?,
            email: freezed == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String?,
            avatar: freezed == avatar
                ? _value.avatar
                : avatar // ignore: cast_nullable_to_non_nullable
                      as MediaRefView?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of ChefProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MediaRefViewCopyWith<$Res>? get avatar {
    if (_value.avatar == null) {
      return null;
    }

    return $MediaRefViewCopyWith<$Res>(_value.avatar!, (value) {
      return _then(_value.copyWith(avatar: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ChefProfileImplCopyWith<$Res>
    implements $ChefProfileCopyWith<$Res> {
  factory _$$ChefProfileImplCopyWith(
    _$ChefProfileImpl value,
    $Res Function(_$ChefProfileImpl) then,
  ) = __$$ChefProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String handle,
    String? displayName,
    String? email,
    MediaRefView? avatar,
    DateTime createdAt,
  });

  @override
  $MediaRefViewCopyWith<$Res>? get avatar;
}

/// @nodoc
class __$$ChefProfileImplCopyWithImpl<$Res>
    extends _$ChefProfileCopyWithImpl<$Res, _$ChefProfileImpl>
    implements _$$ChefProfileImplCopyWith<$Res> {
  __$$ChefProfileImplCopyWithImpl(
    _$ChefProfileImpl _value,
    $Res Function(_$ChefProfileImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ChefProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? handle = null,
    Object? displayName = freezed,
    Object? email = freezed,
    Object? avatar = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$ChefProfileImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        handle: null == handle
            ? _value.handle
            : handle // ignore: cast_nullable_to_non_nullable
                  as String,
        displayName: freezed == displayName
            ? _value.displayName
            : displayName // ignore: cast_nullable_to_non_nullable
                  as String?,
        email: freezed == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String?,
        avatar: freezed == avatar
            ? _value.avatar
            : avatar // ignore: cast_nullable_to_non_nullable
                  as MediaRefView?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$ChefProfileImpl implements _ChefProfile {
  const _$ChefProfileImpl({
    required this.id,
    required this.handle,
    this.displayName,
    this.email,
    this.avatar,
    required this.createdAt,
  });

  @override
  final String id;
  @override
  final String handle;
  @override
  final String? displayName;
  @override
  final String? email;
  @override
  final MediaRefView? avatar;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'ChefProfile(id: $id, handle: $handle, displayName: $displayName, email: $email, avatar: $avatar, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChefProfileImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.handle, handle) || other.handle == handle) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.avatar, avatar) || other.avatar == avatar) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    handle,
    displayName,
    email,
    avatar,
    createdAt,
  );

  /// Create a copy of ChefProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChefProfileImplCopyWith<_$ChefProfileImpl> get copyWith =>
      __$$ChefProfileImplCopyWithImpl<_$ChefProfileImpl>(this, _$identity);
}

abstract class _ChefProfile implements ChefProfile {
  const factory _ChefProfile({
    required final String id,
    required final String handle,
    final String? displayName,
    final String? email,
    final MediaRefView? avatar,
    required final DateTime createdAt,
  }) = _$ChefProfileImpl;

  @override
  String get id;
  @override
  String get handle;
  @override
  String? get displayName;
  @override
  String? get email;
  @override
  MediaRefView? get avatar;
  @override
  DateTime get createdAt;

  /// Create a copy of ChefProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChefProfileImplCopyWith<_$ChefProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
