//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/media_purpose.dart';
import 'package:gastrogit_api/src/model/media_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'media_asset_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MediaAssetResponse {
  /// Returns a new [MediaAssetResponse] instance.
  MediaAssetResponse({
    required this.mediaId,

    required this.purpose,

    required this.status,

    required this.contentType,

    required this.sizeBytes,

    required this.sha256,

    this.width,

    this.height,

    this.url,

    this.expiresAt,
  });

  @JsonKey(name: r'mediaId', required: true, includeIfNull: false)
  final String mediaId;

  @JsonKey(name: r'purpose', required: true, includeIfNull: false)
  final MediaPurpose purpose;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final MediaStatus status;

  @JsonKey(name: r'contentType', required: true, includeIfNull: false)
  final String contentType;

  // minimum: 1
  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @JsonKey(name: r'sha256', required: true, includeIfNull: false)
  final String sha256;

  // minimum: 1
  // maximum: 4096
  @JsonKey(name: r'width', required: false, includeIfNull: false)
  final int? width;

  // minimum: 1
  // maximum: 4096
  @JsonKey(name: r'height', required: false, includeIfNull: false)
  final int? height;

  @JsonKey(name: r'url', required: false, includeIfNull: false)
  final String? url;

  @JsonKey(name: r'expiresAt', required: false, includeIfNull: false)
  final DateTime? expiresAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaAssetResponse &&
          other.mediaId == mediaId &&
          other.purpose == purpose &&
          other.status == status &&
          other.contentType == contentType &&
          other.sizeBytes == sizeBytes &&
          other.sha256 == sha256 &&
          other.width == width &&
          other.height == height &&
          other.url == url &&
          other.expiresAt == expiresAt;

  @override
  int get hashCode =>
      mediaId.hashCode +
      purpose.hashCode +
      status.hashCode +
      contentType.hashCode +
      sizeBytes.hashCode +
      sha256.hashCode +
      (width == null ? 0 : width.hashCode) +
      (height == null ? 0 : height.hashCode) +
      (url == null ? 0 : url.hashCode) +
      (expiresAt == null ? 0 : expiresAt.hashCode);

  factory MediaAssetResponse.fromJson(Map<String, dynamic> json) =>
      _$MediaAssetResponseFromJson(json);

  Map<String, dynamic> toJson() => _$MediaAssetResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
