//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/exported_media_asset.dart';
import 'package:gastrogit_api/src/model/user_profile_response.dart';
import 'package:gastrogit_api/src/model/exported_recipe.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_data_export_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserDataExportResponse {
  /// Returns a new [UserDataExportResponse] instance.
  UserDataExportResponse({
    required this.exportedAt,

    required this.user,

    required this.blockedHandles,

    required this.recipes,

    this.media,
  });

  @JsonKey(name: r'exportedAt', required: true, includeIfNull: false)
  final DateTime exportedAt;

  @JsonKey(name: r'user', required: true, includeIfNull: false)
  final UserProfileResponse user;

  @JsonKey(name: r'blockedHandles', required: true, includeIfNull: false)
  final List<String> blockedHandles;

  @JsonKey(name: r'recipes', required: true, includeIfNull: false)
  final List<ExportedRecipe> recipes;

  @JsonKey(name: r'media', required: false, includeIfNull: false)
  final List<ExportedMediaAsset>? media;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataExportResponse &&
          other.exportedAt == exportedAt &&
          other.user == user &&
          other.blockedHandles == blockedHandles &&
          other.recipes == recipes &&
          other.media == media;

  @override
  int get hashCode =>
      exportedAt.hashCode +
      user.hashCode +
      blockedHandles.hashCode +
      recipes.hashCode +
      media.hashCode;

  factory UserDataExportResponse.fromJson(Map<String, dynamic> json) =>
      _$UserDataExportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UserDataExportResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
