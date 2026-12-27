//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/report_reason.dart';
import 'package:gastrogit_api/src/model/report_target_type.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_content_report_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateContentReportRequest {
  /// Returns a new [CreateContentReportRequest] instance.
  CreateContentReportRequest({
    this.targetType = ReportTargetType.RECIPE,

    required this.ownerHandle,

    this.recipeSlug,

    required this.reason,

    this.details,
  });

  /// Target type being reported (defaults to RECIPE when omitted)
  @JsonKey(
    defaultValue: ReportTargetType.RECIPE,
    name: r'targetType',
    required: false,
    includeIfNull: false,
  )
  final ReportTargetType? targetType;

  @JsonKey(name: r'ownerHandle', required: true, includeIfNull: false)
  final String ownerHandle;

  /// Recipe slug (required when targetType is RECIPE)
  @JsonKey(name: r'recipeSlug', required: false, includeIfNull: false)
  final String? recipeSlug;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final ReportReason reason;

  @JsonKey(name: r'details', required: false, includeIfNull: false)
  final String? details;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateContentReportRequest &&
          other.targetType == targetType &&
          other.ownerHandle == ownerHandle &&
          other.recipeSlug == recipeSlug &&
          other.reason == reason &&
          other.details == details;

  @override
  int get hashCode =>
      targetType.hashCode +
      ownerHandle.hashCode +
      (recipeSlug == null ? 0 : recipeSlug.hashCode) +
      reason.hashCode +
      (details == null ? 0 : details.hashCode);

  factory CreateContentReportRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateContentReportRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateContentReportRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
