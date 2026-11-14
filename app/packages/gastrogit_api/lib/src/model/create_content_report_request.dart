//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/report_reason.dart';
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
    required this.ownerHandle,

    required this.recipeSlug,

    required this.reason,

    this.details,
  });

  @JsonKey(name: r'ownerHandle', required: true, includeIfNull: false)
  final String ownerHandle;

  @JsonKey(name: r'recipeSlug', required: true, includeIfNull: false)
  final String recipeSlug;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final ReportReason reason;

  @JsonKey(name: r'details', required: false, includeIfNull: false)
  final String? details;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateContentReportRequest &&
          other.ownerHandle == ownerHandle &&
          other.recipeSlug == recipeSlug &&
          other.reason == reason &&
          other.details == details;

  @override
  int get hashCode =>
      ownerHandle.hashCode +
      recipeSlug.hashCode +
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
