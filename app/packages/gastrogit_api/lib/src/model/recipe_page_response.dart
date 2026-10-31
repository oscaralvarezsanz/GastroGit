//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/recipe_summary_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'recipe_page_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RecipePageResponse {
  /// Returns a new [RecipePageResponse] instance.
  RecipePageResponse({
    required this.items,

    this.nextCursor,

    required this.hasMore,
  });

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<RecipeSummaryResponse> items;

  /// Base64URL encoded cursor for fetching next page
  @JsonKey(name: r'nextCursor', required: false, includeIfNull: false)
  final String? nextCursor;

  /// Whether more items exist after this page
  @JsonKey(name: r'hasMore', required: true, includeIfNull: false)
  final bool hasMore;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipePageResponse &&
          other.items == items &&
          other.nextCursor == nextCursor &&
          other.hasMore == hasMore;

  @override
  int get hashCode =>
      items.hashCode +
      (nextCursor == null ? 0 : nextCursor.hashCode) +
      hasMore.hashCode;

  factory RecipePageResponse.fromJson(Map<String, dynamic> json) =>
      _$RecipePageResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RecipePageResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
