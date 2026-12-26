//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'media_ref.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MediaRef {
  /// Returns a new [MediaRef] instance.
  MediaRef({
    required this.mediaId,

    this.sha256,

    this.width,

    this.height,

    this.altText,

    this.url,

    this.expiresAt,
  });

  @JsonKey(name: r'mediaId', required: true, includeIfNull: false)
  final String mediaId;

  /// Content SHA-256 hex digest populated authoritatively by the backend
  @JsonKey(name: r'sha256', required: false, includeIfNull: false)
  final String? sha256;

  // minimum: 1
  // maximum: 4096
  @JsonKey(name: r'width', required: false, includeIfNull: false)
  final int? width;

  // minimum: 1
  // maximum: 4096
  @JsonKey(name: r'height', required: false, includeIfNull: false)
  final int? height;

  /// Optional accessible caption/alt text (pipe character '|' disallowed)
  @JsonKey(name: r'altText', required: false, includeIfNull: false)
  final String? altText;

  /// Time-bucketed pre-signed GET URL, or null when deleted or unavailable
  @JsonKey(name: r'url', required: false, includeIfNull: false)
  final String? url;

  /// Expiration timestamp of the signed GET URL
  @JsonKey(name: r'expiresAt', required: false, includeIfNull: false)
  final DateTime? expiresAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaRef &&
          other.mediaId == mediaId &&
          other.sha256 == sha256 &&
          other.width == width &&
          other.height == height &&
          other.altText == altText &&
          other.url == url &&
          other.expiresAt == expiresAt;

  @override
  int get hashCode =>
      mediaId.hashCode +
      (sha256 == null ? 0 : sha256.hashCode) +
      (width == null ? 0 : width.hashCode) +
      (height == null ? 0 : height.hashCode) +
      (altText == null ? 0 : altText.hashCode) +
      (url == null ? 0 : url.hashCode) +
      (expiresAt == null ? 0 : expiresAt.hashCode);

  factory MediaRef.fromJson(Map<String, dynamic> json) =>
      _$MediaRefFromJson(json);

  Map<String, dynamic> toJson() => _$MediaRefToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
