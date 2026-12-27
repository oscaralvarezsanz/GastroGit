//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_policy_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ClientPolicyResponse {
  /// Returns a new [ClientPolicyResponse] instance.
  ClientPolicyResponse({
    required this.apiVersion,

    required this.minSupportedAppVersion,

    required this.latestAppVersion,

    this.mediaEnabled = false,
  });

  @JsonKey(name: r'apiVersion', required: true, includeIfNull: false)
  final String apiVersion;

  @JsonKey(
    name: r'minSupportedAppVersion',
    required: true,
    includeIfNull: false,
  )
  final String minSupportedAppVersion;

  @JsonKey(name: r'latestAppVersion', required: true, includeIfNull: false)
  final String latestAppVersion;

  /// Whether direct media upload and rendering via object storage is enabled
  @JsonKey(
    defaultValue: false,
    name: r'mediaEnabled',
    required: false,
    includeIfNull: false,
  )
  final bool? mediaEnabled;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClientPolicyResponse &&
          other.apiVersion == apiVersion &&
          other.minSupportedAppVersion == minSupportedAppVersion &&
          other.latestAppVersion == latestAppVersion &&
          other.mediaEnabled == mediaEnabled;

  @override
  int get hashCode =>
      apiVersion.hashCode +
      minSupportedAppVersion.hashCode +
      latestAppVersion.hashCode +
      mediaEnabled.hashCode;

  factory ClientPolicyResponse.fromJson(Map<String, dynamic> json) =>
      _$ClientPolicyResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ClientPolicyResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
