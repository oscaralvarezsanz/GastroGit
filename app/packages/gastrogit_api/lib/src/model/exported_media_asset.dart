//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/media_purpose.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'exported_media_asset.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExportedMediaAsset {
  /// Returns a new [ExportedMediaAsset] instance.
  ExportedMediaAsset({
    required this.id,

    required this.purpose,

    required this.contentType,

    required this.sizeBytes,

    required this.sha256,

    required this.createdAt,

    this.downloadUrl,

    this.downloadUrlExpiresAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'purpose', required: true, includeIfNull: false)
  final MediaPurpose purpose;

  @JsonKey(name: r'contentType', required: true, includeIfNull: false)
  final String contentType;

  // minimum: 1
  @JsonKey(name: r'sizeBytes', required: true, includeIfNull: false)
  final int sizeBytes;

  @JsonKey(name: r'sha256', required: true, includeIfNull: false)
  final String sha256;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'downloadUrl', required: false, includeIfNull: false)
  final String? downloadUrl;

  @JsonKey(name: r'downloadUrlExpiresAt', required: false, includeIfNull: false)
  final DateTime? downloadUrlExpiresAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExportedMediaAsset &&
          other.id == id &&
          other.purpose == purpose &&
          other.contentType == contentType &&
          other.sizeBytes == sizeBytes &&
          other.sha256 == sha256 &&
          other.createdAt == createdAt &&
          other.downloadUrl == downloadUrl &&
          other.downloadUrlExpiresAt == downloadUrlExpiresAt;

  @override
  int get hashCode =>
      id.hashCode +
      purpose.hashCode +
      contentType.hashCode +
      sizeBytes.hashCode +
      sha256.hashCode +
      createdAt.hashCode +
      (downloadUrl == null ? 0 : downloadUrl.hashCode) +
      (downloadUrlExpiresAt == null ? 0 : downloadUrlExpiresAt.hashCode);

  factory ExportedMediaAsset.fromJson(Map<String, dynamic> json) =>
      _$ExportedMediaAssetFromJson(json);

  Map<String, dynamic> toJson() => _$ExportedMediaAssetToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
