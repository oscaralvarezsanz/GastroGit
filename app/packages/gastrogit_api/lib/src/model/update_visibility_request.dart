//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/recipe_visibility.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'update_visibility_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UpdateVisibilityRequest {
  /// Returns a new [UpdateVisibilityRequest] instance.
  UpdateVisibilityRequest({required this.visibility});

  @JsonKey(name: r'visibility', required: true, includeIfNull: false)
  final RecipeVisibility visibility;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateVisibilityRequest && other.visibility == visibility;

  @override
  int get hashCode => visibility.hashCode;

  factory UpdateVisibilityRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateVisibilityRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateVisibilityRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
