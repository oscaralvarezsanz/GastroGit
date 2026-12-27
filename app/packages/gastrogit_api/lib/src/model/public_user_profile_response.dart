//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/media_ref.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'public_user_profile_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicUserProfileResponse {
  /// Returns a new [PublicUserProfileResponse] instance.
  PublicUserProfileResponse({
    required this.id,

    required this.handle,

    required this.displayName,

    this.avatar,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'handle', required: true, includeIfNull: false)
  final String handle;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(name: r'avatar', required: false, includeIfNull: false)
  final MediaRef? avatar;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PublicUserProfileResponse &&
          other.id == id &&
          other.handle == handle &&
          other.displayName == displayName &&
          other.avatar == avatar &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      handle.hashCode +
      displayName.hashCode +
      avatar.hashCode +
      createdAt.hashCode;

  factory PublicUserProfileResponse.fromJson(Map<String, dynamic> json) =>
      _$PublicUserProfileResponseFromJson(json);

  Map<String, dynamic> toJson() => _$PublicUserProfileResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
