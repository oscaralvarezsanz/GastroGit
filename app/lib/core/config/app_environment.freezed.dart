// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_environment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$AppEnvironment {
  String get apiBaseUrl => throw _privateConstructorUsedError;
  EnvName get envName => throw _privateConstructorUsedError;
  Level get logLevel => throw _privateConstructorUsedError;
  String get appVersion => throw _privateConstructorUsedError;

  /// Create a copy of AppEnvironment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AppEnvironmentCopyWith<AppEnvironment> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AppEnvironmentCopyWith<$Res> {
  factory $AppEnvironmentCopyWith(
    AppEnvironment value,
    $Res Function(AppEnvironment) then,
  ) = _$AppEnvironmentCopyWithImpl<$Res, AppEnvironment>;
  @useResult
  $Res call({
    String apiBaseUrl,
    EnvName envName,
    Level logLevel,
    String appVersion,
  });
}

/// @nodoc
class _$AppEnvironmentCopyWithImpl<$Res, $Val extends AppEnvironment>
    implements $AppEnvironmentCopyWith<$Res> {
  _$AppEnvironmentCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AppEnvironment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? apiBaseUrl = null,
    Object? envName = null,
    Object? logLevel = null,
    Object? appVersion = null,
  }) {
    return _then(
      _value.copyWith(
            apiBaseUrl: null == apiBaseUrl
                ? _value.apiBaseUrl
                : apiBaseUrl // ignore: cast_nullable_to_non_nullable
                      as String,
            envName: null == envName
                ? _value.envName
                : envName // ignore: cast_nullable_to_non_nullable
                      as EnvName,
            logLevel: null == logLevel
                ? _value.logLevel
                : logLevel // ignore: cast_nullable_to_non_nullable
                      as Level,
            appVersion: null == appVersion
                ? _value.appVersion
                : appVersion // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AppEnvironmentImplCopyWith<$Res>
    implements $AppEnvironmentCopyWith<$Res> {
  factory _$$AppEnvironmentImplCopyWith(
    _$AppEnvironmentImpl value,
    $Res Function(_$AppEnvironmentImpl) then,
  ) = __$$AppEnvironmentImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String apiBaseUrl,
    EnvName envName,
    Level logLevel,
    String appVersion,
  });
}

/// @nodoc
class __$$AppEnvironmentImplCopyWithImpl<$Res>
    extends _$AppEnvironmentCopyWithImpl<$Res, _$AppEnvironmentImpl>
    implements _$$AppEnvironmentImplCopyWith<$Res> {
  __$$AppEnvironmentImplCopyWithImpl(
    _$AppEnvironmentImpl _value,
    $Res Function(_$AppEnvironmentImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AppEnvironment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? apiBaseUrl = null,
    Object? envName = null,
    Object? logLevel = null,
    Object? appVersion = null,
  }) {
    return _then(
      _$AppEnvironmentImpl(
        apiBaseUrl: null == apiBaseUrl
            ? _value.apiBaseUrl
            : apiBaseUrl // ignore: cast_nullable_to_non_nullable
                  as String,
        envName: null == envName
            ? _value.envName
            : envName // ignore: cast_nullable_to_non_nullable
                  as EnvName,
        logLevel: null == logLevel
            ? _value.logLevel
            : logLevel // ignore: cast_nullable_to_non_nullable
                  as Level,
        appVersion: null == appVersion
            ? _value.appVersion
            : appVersion // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$AppEnvironmentImpl
    with DiagnosticableTreeMixin
    implements _AppEnvironment {
  const _$AppEnvironmentImpl({
    required this.apiBaseUrl,
    required this.envName,
    required this.logLevel,
    this.appVersion = '1.0.0',
  });

  @override
  final String apiBaseUrl;
  @override
  final EnvName envName;
  @override
  final Level logLevel;
  @override
  @JsonKey()
  final String appVersion;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'AppEnvironment(apiBaseUrl: $apiBaseUrl, envName: $envName, logLevel: $logLevel, appVersion: $appVersion)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'AppEnvironment'))
      ..add(DiagnosticsProperty('apiBaseUrl', apiBaseUrl))
      ..add(DiagnosticsProperty('envName', envName))
      ..add(DiagnosticsProperty('logLevel', logLevel))
      ..add(DiagnosticsProperty('appVersion', appVersion));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AppEnvironmentImpl &&
            (identical(other.apiBaseUrl, apiBaseUrl) ||
                other.apiBaseUrl == apiBaseUrl) &&
            (identical(other.envName, envName) || other.envName == envName) &&
            (identical(other.logLevel, logLevel) ||
                other.logLevel == logLevel) &&
            (identical(other.appVersion, appVersion) ||
                other.appVersion == appVersion));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, apiBaseUrl, envName, logLevel, appVersion);

  /// Create a copy of AppEnvironment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AppEnvironmentImplCopyWith<_$AppEnvironmentImpl> get copyWith =>
      __$$AppEnvironmentImplCopyWithImpl<_$AppEnvironmentImpl>(
        this,
        _$identity,
      );
}

abstract class _AppEnvironment implements AppEnvironment {
  const factory _AppEnvironment({
    required final String apiBaseUrl,
    required final EnvName envName,
    required final Level logLevel,
    final String appVersion,
  }) = _$AppEnvironmentImpl;

  @override
  String get apiBaseUrl;
  @override
  EnvName get envName;
  @override
  Level get logLevel;
  @override
  String get appVersion;

  /// Create a copy of AppEnvironment
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AppEnvironmentImplCopyWith<_$AppEnvironmentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
