//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/report_reason.dart';
import 'package:gastrogit_api/src/model/report_status.dart';
import 'package:gastrogit_api/src/model/report_target_type.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'content_report_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContentReportResponse {
  /// Returns a new [ContentReportResponse] instance.
  ContentReportResponse({
    required this.id,

    this.targetType,

    required this.ownerHandle,

    this.recipeSlug,

    required this.reason,

    this.details,

    required this.status,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'targetType', required: false, includeIfNull: false)
  final ReportTargetType? targetType;

  @JsonKey(name: r'ownerHandle', required: true, includeIfNull: false)
  final String ownerHandle;

  @JsonKey(name: r'recipeSlug', required: false, includeIfNull: false)
  final String? recipeSlug;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final ReportReason reason;

  @JsonKey(name: r'details', required: false, includeIfNull: false)
  final String? details;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final ReportStatus status;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentReportResponse &&
          other.id == id &&
          other.targetType == targetType &&
          other.ownerHandle == ownerHandle &&
          other.recipeSlug == recipeSlug &&
          other.reason == reason &&
          other.details == details &&
          other.status == status &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      targetType.hashCode +
      ownerHandle.hashCode +
      (recipeSlug == null ? 0 : recipeSlug.hashCode) +
      reason.hashCode +
      (details == null ? 0 : details.hashCode) +
      status.hashCode +
      createdAt.hashCode;

  factory ContentReportResponse.fromJson(Map<String, dynamic> json) =>
      _$ContentReportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ContentReportResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
