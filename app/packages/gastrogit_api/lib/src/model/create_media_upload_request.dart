//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/media_purpose.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_media_upload_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateMediaUploadRequest {
  /// Returns a new [CreateMediaUploadRequest] instance.
  CreateMediaUploadRequest({
    required this.purpose,

    required this.contentType,

    required this.sizeBytes,

    required this.sha256,

    this.width,

    this.height,
  });

  @JsonKey(name: r'purpose', required: true, includeIfNull: false)
  final MediaPurpose purpose;

  @JsonKey(name: r'contentType', required: true, includeIfNull: false)
  final String contentType;

  // minimum: 1
  // maximum: 2097152
  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @JsonKey(name: r'sha256', required: true, includeIfNull: false)
  final String sha256;

  // minimum: 1
  // maximum: 2048
  @JsonKey(name: r'width', required: false, includeIfNull: false)
  final int? width;

  // minimum: 1
  // maximum: 2048
  @JsonKey(name: r'height', required: false, includeIfNull: false)
  final int? height;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateMediaUploadRequest &&
          other.purpose == purpose &&
          other.contentType == contentType &&
          other.sizeBytes == sizeBytes &&
          other.sha256 == sha256 &&
          other.width == width &&
          other.height == height;

  @override
  int get hashCode =>
      purpose.hashCode +
      contentType.hashCode +
      sizeBytes.hashCode +
      sha256.hashCode +
      (width == null ? 0 : width.hashCode) +
      (height == null ? 0 : height.hashCode);

  factory CreateMediaUploadRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateMediaUploadRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateMediaUploadRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
