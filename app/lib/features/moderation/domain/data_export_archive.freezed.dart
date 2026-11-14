// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'data_export_archive.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$DataExportArchive {
  DateTime get exportedAt => throw _privateConstructorUsedError;
  int get recipeCount => throw _privateConstructorUsedError;
  int get commitCount => throw _privateConstructorUsedError;
  String get formattedJson => throw _privateConstructorUsedError;

  /// Create a copy of DataExportArchive
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DataExportArchiveCopyWith<DataExportArchive> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DataExportArchiveCopyWith<$Res> {
  factory $DataExportArchiveCopyWith(
    DataExportArchive value,
    $Res Function(DataExportArchive) then,
  ) = _$DataExportArchiveCopyWithImpl<$Res, DataExportArchive>;
  @useResult
  $Res call({
    DateTime exportedAt,
    int recipeCount,
    int commitCount,
    String formattedJson,
  });
}

/// @nodoc
class _$DataExportArchiveCopyWithImpl<$Res, $Val extends DataExportArchive>
    implements $DataExportArchiveCopyWith<$Res> {
  _$DataExportArchiveCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DataExportArchive
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? exportedAt = null,
    Object? recipeCount = null,
    Object? commitCount = null,
    Object? formattedJson = null,
  }) {
    return _then(
      _value.copyWith(
            exportedAt: null == exportedAt
                ? _value.exportedAt
                : exportedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            recipeCount: null == recipeCount
                ? _value.recipeCount
                : recipeCount // ignore: cast_nullable_to_non_nullable
                      as int,
            commitCount: null == commitCount
                ? _value.commitCount
                : commitCount // ignore: cast_nullable_to_non_nullable
                      as int,
            formattedJson: null == formattedJson
                ? _value.formattedJson
                : formattedJson // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DataExportArchiveImplCopyWith<$Res>
    implements $DataExportArchiveCopyWith<$Res> {
  factory _$$DataExportArchiveImplCopyWith(
    _$DataExportArchiveImpl value,
    $Res Function(_$DataExportArchiveImpl) then,
  ) = __$$DataExportArchiveImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    DateTime exportedAt,
    int recipeCount,
    int commitCount,
    String formattedJson,
  });
}

/// @nodoc
class __$$DataExportArchiveImplCopyWithImpl<$Res>
    extends _$DataExportArchiveCopyWithImpl<$Res, _$DataExportArchiveImpl>
    implements _$$DataExportArchiveImplCopyWith<$Res> {
  __$$DataExportArchiveImplCopyWithImpl(
    _$DataExportArchiveImpl _value,
    $Res Function(_$DataExportArchiveImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DataExportArchive
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? exportedAt = null,
    Object? recipeCount = null,
    Object? commitCount = null,
    Object? formattedJson = null,
  }) {
    return _then(
      _$DataExportArchiveImpl(
        exportedAt: null == exportedAt
            ? _value.exportedAt
            : exportedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        recipeCount: null == recipeCount
            ? _value.recipeCount
            : recipeCount // ignore: cast_nullable_to_non_nullable
                  as int,
        commitCount: null == commitCount
            ? _value.commitCount
            : commitCount // ignore: cast_nullable_to_non_nullable
                  as int,
        formattedJson: null == formattedJson
            ? _value.formattedJson
            : formattedJson // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$DataExportArchiveImpl implements _DataExportArchive {
  const _$DataExportArchiveImpl({
    required this.exportedAt,
    required this.recipeCount,
    required this.commitCount,
    required this.formattedJson,
  });

  @override
  final DateTime exportedAt;
  @override
  final int recipeCount;
  @override
  final int commitCount;
  @override
  final String formattedJson;

  @override
  String toString() {
    return 'DataExportArchive(exportedAt: $exportedAt, recipeCount: $recipeCount, commitCount: $commitCount, formattedJson: $formattedJson)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DataExportArchiveImpl &&
            (identical(other.exportedAt, exportedAt) ||
                other.exportedAt == exportedAt) &&
            (identical(other.recipeCount, recipeCount) ||
                other.recipeCount == recipeCount) &&
            (identical(other.commitCount, commitCount) ||
                other.commitCount == commitCount) &&
            (identical(other.formattedJson, formattedJson) ||
                other.formattedJson == formattedJson));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    exportedAt,
    recipeCount,
    commitCount,
    formattedJson,
  );

  /// Create a copy of DataExportArchive
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DataExportArchiveImplCopyWith<_$DataExportArchiveImpl> get copyWith =>
      __$$DataExportArchiveImplCopyWithImpl<_$DataExportArchiveImpl>(
        this,
        _$identity,
      );
}

abstract class _DataExportArchive implements DataExportArchive {
  const factory _DataExportArchive({
    required final DateTime exportedAt,
    required final int recipeCount,
    required final int commitCount,
    required final String formattedJson,
  }) = _$DataExportArchiveImpl;

  @override
  DateTime get exportedAt;
  @override
  int get recipeCount;
  @override
  int get commitCount;
  @override
  String get formattedJson;

  /// Create a copy of DataExportArchive
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DataExportArchiveImplCopyWith<_$DataExportArchiveImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
