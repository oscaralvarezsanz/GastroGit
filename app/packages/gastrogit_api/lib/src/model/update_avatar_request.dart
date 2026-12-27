//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_avatar_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateAvatarRequest {
  /// Returns a new [UpdateAvatarRequest] instance.
  UpdateAvatarRequest({required this.mediaId});

  @JsonKey(name: r'mediaId', required: true, includeIfNull: false)
  final String mediaId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateAvatarRequest && other.mediaId == mediaId;

  @override
  int get hashCode => mediaId.hashCode;

  factory UpdateAvatarRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateAvatarRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateAvatarRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
