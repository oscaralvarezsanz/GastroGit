//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/media_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'media_upload_grant_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MediaUploadGrantResponse {
  /// Returns a new [MediaUploadGrantResponse] instance.
  MediaUploadGrantResponse({
    required this.mediaId,

    required this.status,

    required this.alreadyExists,

    this.uploadUrl,

    this.requiredHeaders,

    this.url,

    this.expiresAt,
  });

  @JsonKey(name: r'mediaId', required: true, includeIfNull: false)
  final String mediaId;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final MediaStatus status;

  /// True when an identical READY asset owned by the caller was reused
  @JsonKey(name: r'alreadyExists', required: true, includeIfNull: false)
  final bool alreadyExists;

  /// Pre-signed S3/R2 PUT URL (present when alreadyExists is false)
  @JsonKey(name: r'uploadUrl', required: false, includeIfNull: false)
  final String? uploadUrl;

  /// Exact HTTP headers that must be included in the direct PUT upload
  @JsonKey(name: r'requiredHeaders', required: false, includeIfNull: false)
  final Map<String, String>? requiredHeaders;

  /// Time-bucketed pre-signed GET URL (present when alreadyExists is true)
  @JsonKey(name: r'url', required: false, includeIfNull: false)
  final String? url;

  /// Expiration timestamp of uploadUrl or signed GET url
  @JsonKey(name: r'expiresAt', required: false, includeIfNull: false)
  final DateTime? expiresAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaUploadGrantResponse &&
          other.mediaId == mediaId &&
          other.status == status &&
          other.alreadyExists == alreadyExists &&
          other.uploadUrl == uploadUrl &&
          other.requiredHeaders == requiredHeaders &&
          other.url == url &&
          other.expiresAt == expiresAt;

  @override
  int get hashCode =>
      mediaId.hashCode +
      status.hashCode +
      alreadyExists.hashCode +
      (uploadUrl == null ? 0 : uploadUrl.hashCode) +
      (requiredHeaders == null ? 0 : requiredHeaders.hashCode) +
      (url == null ? 0 : url.hashCode) +
      (expiresAt == null ? 0 : expiresAt.hashCode);

  factory MediaUploadGrantResponse.fromJson(Map<String, dynamic> json) =>
      _$MediaUploadGrantResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MediaUploadGrantResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
