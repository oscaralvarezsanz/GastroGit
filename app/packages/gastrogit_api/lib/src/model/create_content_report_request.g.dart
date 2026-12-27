// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_content_report_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateContentReportRequestCWProxy {
  CreateContentReportRequest targetType(ReportTargetType? targetType);

  CreateContentReportRequest ownerHandle(String ownerHandle);

  CreateContentReportRequest recipeSlug(String? recipeSlug);

  CreateContentReportRequest reason(ReportReason reason);

  CreateContentReportRequest details(String? details);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateContentReportRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateContentReportRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateContentReportRequest call({
    ReportTargetType? targetType,
    String ownerHandle,
    String? recipeSlug,
    ReportReason reason,
    String? details,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateContentReportRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateContentReportRequest.copyWith.fieldName(...)`
class _$CreateContentReportRequestCWProxyImpl
    implements _$CreateContentReportRequestCWProxy {
  const _$CreateContentReportRequestCWProxyImpl(this._value);

  final CreateContentReportRequest _value;

  @override
  CreateContentReportRequest targetType(ReportTargetType? targetType) =>
      this(targetType: targetType);

  @override
  CreateContentReportRequest ownerHandle(String ownerHandle) =>
      this(ownerHandle: ownerHandle);

  @override
  CreateContentReportRequest recipeSlug(String? recipeSlug) =>
      this(recipeSlug: recipeSlug);

  @override
  CreateContentReportRequest reason(ReportReason reason) =>
      this(reason: reason);

  @override
  CreateContentReportRequest details(String? details) => this(details: details);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateContentReportRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateContentReportRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateContentReportRequest call({
    Object? targetType = const $CopyWithPlaceholder(),
    Object? ownerHandle = const $CopyWithPlaceholder(),
    Object? recipeSlug = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? details = const $CopyWithPlaceholder(),
  }) {
    return CreateContentReportRequest(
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
    );
  }
}

extension $CreateContentReportRequestCopyWith on CreateContentReportRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateContentReportRequest.copyWith(...)` or like so:`instanceOfCreateContentReportRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateContentReportRequestCWProxy get copyWith =>
      _$CreateContentReportRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateContentReportRequest _$CreateContentReportRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateContentReportRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['ownerHandle', 'reason']);
  final val = CreateContentReportRequest(
    targetType: $checkedConvert(
      'targetType',
      (v) =>
          $enumDecodeNullable(_$ReportTargetTypeEnumMap, v) ??
          ReportTargetType.RECIPE,
    ),
    ownerHandle: $checkedConvert('ownerHandle', (v) => v as String),
    recipeSlug: $checkedConvert('recipeSlug', (v) => v as String?),
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecode(_$ReportReasonEnumMap, v),
    ),
    details: $checkedConvert('details', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CreateContentReportRequestToJson(
  CreateContentReportRequest instance,
) => <String, dynamic>{
  'targetType': ?_$ReportTargetTypeEnumMap[instance.targetType],
  'ownerHandle': instance.ownerHandle,
  'recipeSlug': ?instance.recipeSlug,
  'reason': _$ReportReasonEnumMap[instance.reason]!,
  'details': ?instance.details,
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
