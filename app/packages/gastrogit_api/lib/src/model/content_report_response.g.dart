// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_report_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ContentReportResponseCWProxy {
  ContentReportResponse id(String id);

  ContentReportResponse targetType(ReportTargetType? targetType);

  ContentReportResponse ownerHandle(String ownerHandle);

  ContentReportResponse recipeSlug(String? recipeSlug);

  ContentReportResponse reason(ReportReason reason);

  ContentReportResponse details(String? details);

  ContentReportResponse status(ReportStatus status);

  ContentReportResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContentReportResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContentReportResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ContentReportResponse call({
    String id,
    ReportTargetType? targetType,
    String ownerHandle,
    String? recipeSlug,
    ReportReason reason,
    String? details,
    ReportStatus status,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfContentReportResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfContentReportResponse.copyWith.fieldName(...)`
class _$ContentReportResponseCWProxyImpl
    implements _$ContentReportResponseCWProxy {
  const _$ContentReportResponseCWProxyImpl(this._value);

  final ContentReportResponse _value;

  @override
  ContentReportResponse id(String id) => this(id: id);

  @override
  ContentReportResponse targetType(ReportTargetType? targetType) =>
      this(targetType: targetType);

  @override
  ContentReportResponse ownerHandle(String ownerHandle) =>
      this(ownerHandle: ownerHandle);

  @override
  ContentReportResponse recipeSlug(String? recipeSlug) =>
      this(recipeSlug: recipeSlug);

  @override
  ContentReportResponse reason(ReportReason reason) => this(reason: reason);

  @override
  ContentReportResponse details(String? details) => this(details: details);

  @override
  ContentReportResponse status(ReportStatus status) => this(status: status);

  @override
  ContentReportResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ContentReportResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ContentReportResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ContentReportResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? targetType = const $CopyWithPlaceholder(),
    Object? ownerHandle = const $CopyWithPlaceholder(),
    Object? recipeSlug = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? details = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return ContentReportResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      targetType: targetType == const $CopyWithPlaceholder()
          ? _value.targetType
          // ignore: cast_nullable_to_non_nullable
          : targetType as ReportTargetType?,
      ownerHandle: ownerHandle == const $CopyWithPlaceholder()
          ? _value.ownerHandle
          // ignore: cast_nullable_to_non_nullable
          : ownerHandle as String,
      recipeSlug: recipeSlug == const $CopyWithPlaceholder()
          ? _value.recipeSlug
          // ignore: cast_nullable_to_non_nullable
          : recipeSlug as String?,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as ReportReason,
      details: details == const $CopyWithPlaceholder()
          ? _value.details
          // ignore: cast_nullable_to_non_nullable
          : details as String?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as ReportStatus,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $ContentReportResponseCopyWith on ContentReportResponse {
  /// Returns a callable class that can be used as follows: `instanceOfContentReportResponse.copyWith(...)` or like so:`instanceOfContentReportResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ContentReportResponseCWProxy get copyWith =>
      _$ContentReportResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContentReportResponse _$ContentReportResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ContentReportResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'ownerHandle', 'reason', 'status', 'createdAt'],
  );
  final val = ContentReportResponse(
    id: $checkedConvert('id', (v) => v as String),
    targetType: $checkedConvert(
      'targetType',
      (v) => $enumDecodeNullable(_$ReportTargetTypeEnumMap, v),
    ),
    ownerHandle: $checkedConvert('ownerHandle', (v) => v as String),
    recipeSlug: $checkedConvert('recipeSlug', (v) => v as String?),
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecode(_$ReportReasonEnumMap, v),
    ),
    details: $checkedConvert('details', (v) => v as String?),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$ReportStatusEnumMap, v),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$ContentReportResponseToJson(
  ContentReportResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'targetType': ?_$ReportTargetTypeEnumMap[instance.targetType],
  'ownerHandle': instance.ownerHandle,
  'recipeSlug': ?instance.recipeSlug,
  'reason': _$ReportReasonEnumMap[instance.reason]!,
  'details': ?instance.details,
  'status': _$ReportStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$ReportTargetTypeEnumMap = {
  ReportTargetType.RECIPE: 'RECIPE',
  ReportTargetType.USER_PROFILE: 'USER_PROFILE',
};

const _$ReportReasonEnumMap = {
  ReportReason.SPAM: 'SPAM',
  ReportReason.INAPPROPRIATE: 'INAPPROPRIATE',
  ReportReason.COPYRIGHT: 'COPYRIGHT',
  ReportReason.OTHER: 'OTHER',
};

const _$ReportStatusEnumMap = {
  ReportStatus.OPEN: 'OPEN',
  ReportStatus.RESOLVED: 'RESOLVED',
  ReportStatus.DISMISSED: 'DISMISSED',
};
