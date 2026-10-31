//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/field_error.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'problem_details.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProblemDetails {
  /// Returns a new [ProblemDetails] instance.
  ProblemDetails({
    required this.type,

    required this.title,

    required this.status,

    required this.detail,

    required this.instance,

    required this.errorCode,

    required this.timestamp,

    this.fieldErrors,
  });

  /// RFC 9457 URI reference identifying problem type
  @JsonKey(name: r'type', required: true, includeIfNull: false)
  final String type;

  /// Short, human-readable summary of problem
  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  /// HTTP status code
  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final int status;

  /// Human-readable explanation specific to this occurrence
  @JsonKey(name: r'detail', required: true, includeIfNull: false)
  final String detail;

  /// URI reference identifying specific occurrence
  @JsonKey(name: r'instance', required: true, includeIfNull: false)
  final String instance;

  /// Stable machine-readable error code
  @JsonKey(name: r'errorCode', required: true, includeIfNull: false)
  final String errorCode;

  /// Time error occurred
  @JsonKey(name: r'timestamp', required: true, includeIfNull: false)
  final DateTime timestamp;

  /// Field-level validation failures
  @JsonKey(name: r'fieldErrors', required: false, includeIfNull: false)
  final List<FieldError>? fieldErrors;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProblemDetails &&
          other.type == type &&
          other.title == title &&
          other.status == status &&
          other.detail == detail &&
          other.instance == instance &&
          other.errorCode == errorCode &&
          other.timestamp == timestamp &&
          other.fieldErrors == fieldErrors;

  @override
  int get hashCode =>
      type.hashCode +
      title.hashCode +
      status.hashCode +
      detail.hashCode +
      instance.hashCode +
      errorCode.hashCode +
      timestamp.hashCode +
      fieldErrors.hashCode;

  factory ProblemDetails.fromJson(Map<String, dynamic> json) =>
      _$ProblemDetailsFromJson(json);

  Map<String, dynamic> toJson() => _$ProblemDetailsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
