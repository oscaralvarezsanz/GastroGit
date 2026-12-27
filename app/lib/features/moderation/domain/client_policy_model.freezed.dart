// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_policy_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ClientPolicyModel {
  String get apiVersion => throw _privateConstructorUsedError;
  String get minSupportedAppVersion => throw _privateConstructorUsedError;
  String get latestAppVersion => throw _privateConstructorUsedError;
  bool get mediaEnabled => throw _privateConstructorUsedError;

  /// Create a copy of ClientPolicyModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ClientPolicyModelCopyWith<ClientPolicyModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClientPolicyModelCopyWith<$Res> {
  factory $ClientPolicyModelCopyWith(
    ClientPolicyModel value,
    $Res Function(ClientPolicyModel) then,
  ) = _$ClientPolicyModelCopyWithImpl<$Res, ClientPolicyModel>;
  @useResult
  $Res call({
    String apiVersion,
    String minSupportedAppVersion,
    String latestAppVersion,
    bool mediaEnabled,
  });
}

/// @nodoc
class _$ClientPolicyModelCopyWithImpl<$Res, $Val extends ClientPolicyModel>
    implements $ClientPolicyModelCopyWith<$Res> {
  _$ClientPolicyModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ClientPolicyModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? apiVersion = null,
    Object? minSupportedAppVersion = null,
    Object? latestAppVersion = null,
    Object? mediaEnabled = null,
  }) {
    return _then(
      _value.copyWith(
            apiVersion: null == apiVersion
                ? _value.apiVersion
                : apiVersion // ignore: cast_nullable_to_non_nullable
                      as String,
            minSupportedAppVersion: null == minSupportedAppVersion
                ? _value.minSupportedAppVersion
                : minSupportedAppVersion // ignore: cast_nullable_to_non_nullable
                      as String,
            latestAppVersion: null == latestAppVersion
                ? _value.latestAppVersion
                : latestAppVersion // ignore: cast_nullable_to_non_nullable
                      as String,
            mediaEnabled: null == mediaEnabled
                ? _value.mediaEnabled
                : mediaEnabled // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ClientPolicyModelImplCopyWith<$Res>
    implements $ClientPolicyModelCopyWith<$Res> {
  factory _$$ClientPolicyModelImplCopyWith(
    _$ClientPolicyModelImpl value,
    $Res Function(_$ClientPolicyModelImpl) then,
  ) = __$$ClientPolicyModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String apiVersion,
    String minSupportedAppVersion,
    String latestAppVersion,
    bool mediaEnabled,
  });
}

/// @nodoc
class __$$ClientPolicyModelImplCopyWithImpl<$Res>
    extends _$ClientPolicyModelCopyWithImpl<$Res, _$ClientPolicyModelImpl>
    implements _$$ClientPolicyModelImplCopyWith<$Res> {
  __$$ClientPolicyModelImplCopyWithImpl(
    _$ClientPolicyModelImpl _value,
    $Res Function(_$ClientPolicyModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ClientPolicyModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? apiVersion = null,
    Object? minSupportedAppVersion = null,
    Object? latestAppVersion = null,
    Object? mediaEnabled = null,
  }) {
    return _then(
      _$ClientPolicyModelImpl(
        apiVersion: null == apiVersion
            ? _value.apiVersion
            : apiVersion // ignore: cast_nullable_to_non_nullable
                  as String,
        minSupportedAppVersion: null == minSupportedAppVersion
            ? _value.minSupportedAppVersion
            : minSupportedAppVersion // ignore: cast_nullable_to_non_nullable
                  as String,
        latestAppVersion: null == latestAppVersion
            ? _value.latestAppVersion
            : latestAppVersion // ignore: cast_nullable_to_non_nullable
                  as String,
        mediaEnabled: null == mediaEnabled
            ? _value.mediaEnabled
            : mediaEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$ClientPolicyModelImpl implements _ClientPolicyModel {
  const _$ClientPolicyModelImpl({
    required this.apiVersion,
    required this.minSupportedAppVersion,
    required this.latestAppVersion,
    this.mediaEnabled = false,
  });

  @override
  final String apiVersion;
  @override
  final String minSupportedAppVersion;
  @override
  final String latestAppVersion;
  @override
  @JsonKey()
  final bool mediaEnabled;

  @override
  String toString() {
    return 'ClientPolicyModel(apiVersion: $apiVersion, minSupportedAppVersion: $minSupportedAppVersion, latestAppVersion: $latestAppVersion, mediaEnabled: $mediaEnabled)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClientPolicyModelImpl &&
            (identical(other.apiVersion, apiVersion) ||
                other.apiVersion == apiVersion) &&
            (identical(other.minSupportedAppVersion, minSupportedAppVersion) ||
                other.minSupportedAppVersion == minSupportedAppVersion) &&
            (identical(other.latestAppVersion, latestAppVersion) ||
                other.latestAppVersion == latestAppVersion) &&
            (identical(other.mediaEnabled, mediaEnabled) ||
                other.mediaEnabled == mediaEnabled));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    apiVersion,
    minSupportedAppVersion,
    latestAppVersion,
    mediaEnabled,
  );

  /// Create a copy of ClientPolicyModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ClientPolicyModelImplCopyWith<_$ClientPolicyModelImpl> get copyWith =>
      __$$ClientPolicyModelImplCopyWithImpl<_$ClientPolicyModelImpl>(
        this,
        _$identity,
      );
}

abstract class _ClientPolicyModel implements ClientPolicyModel {
  const factory _ClientPolicyModel({
    required final String apiVersion,
    required final String minSupportedAppVersion,
    required final String latestAppVersion,
    final bool mediaEnabled,
  }) = _$ClientPolicyModelImpl;

  @override
  String get apiVersion;
  @override
  String get minSupportedAppVersion;
  @override
  String get latestAppVersion;
  @override
  bool get mediaEnabled;

  /// Create a copy of ClientPolicyModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ClientPolicyModelImplCopyWith<_$ClientPolicyModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$ClientCompatibilityState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() compatible,
    required TResult Function(
      String currentVersion,
      String minVersion,
      String latestVersion,
    )
    updateRequired,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? compatible,
    TResult? Function(
      String currentVersion,
      String minVersion,
      String latestVersion,
    )?
    updateRequired,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? compatible,
    TResult Function(
      String currentVersion,
      String minVersion,
      String latestVersion,
    )?
    updateRequired,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ClientCompatible value) compatible,
    required TResult Function(ClientUpdateRequired value) updateRequired,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ClientCompatible value)? compatible,
    TResult? Function(ClientUpdateRequired value)? updateRequired,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ClientCompatible value)? compatible,
    TResult Function(ClientUpdateRequired value)? updateRequired,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClientCompatibilityStateCopyWith<$Res> {
  factory $ClientCompatibilityStateCopyWith(
    ClientCompatibilityState value,
    $Res Function(ClientCompatibilityState) then,
  ) = _$ClientCompatibilityStateCopyWithImpl<$Res, ClientCompatibilityState>;
}

/// @nodoc
class _$ClientCompatibilityStateCopyWithImpl<
  $Res,
  $Val extends ClientCompatibilityState
>
    implements $ClientCompatibilityStateCopyWith<$Res> {
  _$ClientCompatibilityStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ClientCompatibilityState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$ClientCompatibleImplCopyWith<$Res> {
  factory _$$ClientCompatibleImplCopyWith(
    _$ClientCompatibleImpl value,
    $Res Function(_$ClientCompatibleImpl) then,
  ) = __$$ClientCompatibleImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$ClientCompatibleImplCopyWithImpl<$Res>
    extends _$ClientCompatibilityStateCopyWithImpl<$Res, _$ClientCompatibleImpl>
    implements _$$ClientCompatibleImplCopyWith<$Res> {
  __$$ClientCompatibleImplCopyWithImpl(
    _$ClientCompatibleImpl _value,
    $Res Function(_$ClientCompatibleImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ClientCompatibilityState
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$ClientCompatibleImpl implements ClientCompatible {
  const _$ClientCompatibleImpl();

  @override
  String toString() {
    return 'ClientCompatibilityState.compatible()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$ClientCompatibleImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() compatible,
    required TResult Function(
      String currentVersion,
      String minVersion,
      String latestVersion,
    )
    updateRequired,
  }) {
    return compatible();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? compatible,
    TResult? Function(
      String currentVersion,
      String minVersion,
      String latestVersion,
    )?
    updateRequired,
  }) {
    return compatible?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? compatible,
    TResult Function(
      String currentVersion,
      String minVersion,
      String latestVersion,
    )?
    updateRequired,
    required TResult orElse(),
  }) {
    if (compatible != null) {
      return compatible();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ClientCompatible value) compatible,
    required TResult Function(ClientUpdateRequired value) updateRequired,
  }) {
    return compatible(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ClientCompatible value)? compatible,
    TResult? Function(ClientUpdateRequired value)? updateRequired,
  }) {
    return compatible?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ClientCompatible value)? compatible,
    TResult Function(ClientUpdateRequired value)? updateRequired,
    required TResult orElse(),
  }) {
    if (compatible != null) {
      return compatible(this);
    }
    return orElse();
  }
}

abstract class ClientCompatible implements ClientCompatibilityState {
  const factory ClientCompatible() = _$ClientCompatibleImpl;
}

/// @nodoc
abstract class _$$ClientUpdateRequiredImplCopyWith<$Res> {
  factory _$$ClientUpdateRequiredImplCopyWith(
    _$ClientUpdateRequiredImpl value,
    $Res Function(_$ClientUpdateRequiredImpl) then,
  ) = __$$ClientUpdateRequiredImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String currentVersion, String minVersion, String latestVersion});
}

/// @nodoc
class __$$ClientUpdateRequiredImplCopyWithImpl<$Res>
    extends
        _$ClientCompatibilityStateCopyWithImpl<$Res, _$ClientUpdateRequiredImpl>
    implements _$$ClientUpdateRequiredImplCopyWith<$Res> {
  __$$ClientUpdateRequiredImplCopyWithImpl(
    _$ClientUpdateRequiredImpl _value,
    $Res Function(_$ClientUpdateRequiredImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ClientCompatibilityState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? currentVersion = null,
    Object? minVersion = null,
    Object? latestVersion = null,
  }) {
    return _then(
      _$ClientUpdateRequiredImpl(
        currentVersion: null == currentVersion
            ? _value.currentVersion
            : currentVersion // ignore: cast_nullable_to_non_nullable
                  as String,
        minVersion: null == minVersion
            ? _value.minVersion
            : minVersion // ignore: cast_nullable_to_non_nullable
                  as String,
        latestVersion: null == latestVersion
            ? _value.latestVersion
            : latestVersion // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$ClientUpdateRequiredImpl implements ClientUpdateRequired {
  const _$ClientUpdateRequiredImpl({
    required this.currentVersion,
    required this.minVersion,
    required this.latestVersion,
  });

  @override
  final String currentVersion;
  @override
  final String minVersion;
  @override
  final String latestVersion;

  @override
  String toString() {
    return 'ClientCompatibilityState.updateRequired(currentVersion: $currentVersion, minVersion: $minVersion, latestVersion: $latestVersion)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClientUpdateRequiredImpl &&
            (identical(other.currentVersion, currentVersion) ||
                other.currentVersion == currentVersion) &&
            (identical(other.minVersion, minVersion) ||
                other.minVersion == minVersion) &&
            (identical(other.latestVersion, latestVersion) ||
                other.latestVersion == latestVersion));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, currentVersion, minVersion, latestVersion);

  /// Create a copy of ClientCompatibilityState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ClientUpdateRequiredImplCopyWith<_$ClientUpdateRequiredImpl>
  get copyWith =>
      __$$ClientUpdateRequiredImplCopyWithImpl<_$ClientUpdateRequiredImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() compatible,
    required TResult Function(
      String currentVersion,
      String minVersion,
      String latestVersion,
    )
    updateRequired,
  }) {
    return updateRequired(currentVersion, minVersion, latestVersion);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? compatible,
    TResult? Function(
      String currentVersion,
      String minVersion,
      String latestVersion,
    )?
    updateRequired,
  }) {
    return updateRequired?.call(currentVersion, minVersion, latestVersion);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? compatible,
    TResult Function(
      String currentVersion,
      String minVersion,
      String latestVersion,
    )?
    updateRequired,
    required TResult orElse(),
  }) {
    if (updateRequired != null) {
      return updateRequired(currentVersion, minVersion, latestVersion);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(ClientCompatible value) compatible,
    required TResult Function(ClientUpdateRequired value) updateRequired,
  }) {
    return updateRequired(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ClientCompatible value)? compatible,
    TResult? Function(ClientUpdateRequired value)? updateRequired,
  }) {
    return updateRequired?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ClientCompatible value)? compatible,
    TResult Function(ClientUpdateRequired value)? updateRequired,
    required TResult orElse(),
  }) {
    if (updateRequired != null) {
      return updateRequired(this);
    }
    return orElse();
  }
}

abstract class ClientUpdateRequired implements ClientCompatibilityState {
  const factory ClientUpdateRequired({
    required final String currentVersion,
    required final String minVersion,
    required final String latestVersion,
  }) = _$ClientUpdateRequiredImpl;

  String get currentVersion;
  String get minVersion;
  String get latestVersion;

  /// Create a copy of ClientCompatibilityState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ClientUpdateRequiredImplCopyWith<_$ClientUpdateRequiredImpl>
  get copyWith => throw _privateConstructorUsedError;
}
