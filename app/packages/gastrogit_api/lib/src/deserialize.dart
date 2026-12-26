import 'package:gastrogit_api/src/model/auth_response.dart';
import 'package:gastrogit_api/src/model/branch_response.dart';
import 'package:gastrogit_api/src/model/client_policy_response.dart';
import 'package:gastrogit_api/src/model/commit_detail_response.dart';
import 'package:gastrogit_api/src/model/commit_history_response.dart';
import 'package:gastrogit_api/src/model/commit_summary_response.dart';
import 'package:gastrogit_api/src/model/content_report_response.dart';
import 'package:gastrogit_api/src/model/cooking_metadata.dart';
import 'package:gastrogit_api/src/model/cooking_step.dart';
import 'package:gastrogit_api/src/model/create_branch_request.dart';
import 'package:gastrogit_api/src/model/create_commit_request.dart';
import 'package:gastrogit_api/src/model/create_content_report_request.dart';
import 'package:gastrogit_api/src/model/create_media_upload_request.dart';
import 'package:gastrogit_api/src/model/create_recipe_request.dart';
import 'package:gastrogit_api/src/model/exported_branch.dart';
import 'package:gastrogit_api/src/model/exported_commit.dart';
import 'package:gastrogit_api/src/model/exported_media_asset.dart';
import 'package:gastrogit_api/src/model/exported_recipe.dart';
import 'package:gastrogit_api/src/model/field_error.dart';
import 'package:gastrogit_api/src/model/login_request.dart';
import 'package:gastrogit_api/src/model/media_asset_response.dart';
import 'package:gastrogit_api/src/model/media_ref.dart';
import 'package:gastrogit_api/src/model/media_upload_grant_response.dart';
import 'package:gastrogit_api/src/model/problem_details.dart';
import 'package:gastrogit_api/src/model/public_user_profile_response.dart';
import 'package:gastrogit_api/src/model/quantity.dart';
import 'package:gastrogit_api/src/model/recipe_detail_response.dart';
import 'package:gastrogit_api/src/model/recipe_ingredient.dart';
import 'package:gastrogit_api/src/model/recipe_page_response.dart';
import 'package:gastrogit_api/src/model/recipe_snapshot.dart';
import 'package:gastrogit_api/src/model/recipe_summary_response.dart';
import 'package:gastrogit_api/src/model/refresh_request.dart';
import 'package:gastrogit_api/src/model/register_request.dart';
import 'package:gastrogit_api/src/model/temperature.dart';
import 'package:gastrogit_api/src/model/update_avatar_request.dart';
import 'package:gastrogit_api/src/model/update_visibility_request.dart';
import 'package:gastrogit_api/src/model/user_data_export_response.dart';
import 'package:gastrogit_api/src/model/user_profile_response.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

ReturnType deserialize<ReturnType, BaseType>(
  dynamic value,
  String targetType, {
  bool growable = true,
}) {
  switch (targetType) {
    case 'String':
      return '$value' as ReturnType;
    case 'int':
      return (value is int ? value : int.parse('$value')) as ReturnType;
    case 'bool':
      if (value is bool) {
        return value as ReturnType;
      }
      final valueString = '$value'.toLowerCase();
      return (valueString == 'true' || valueString == '1') as ReturnType;
    case 'double':
      return (value is double ? value : double.parse('$value')) as ReturnType;
    case 'AuthResponse':
      return AuthResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'BranchResponse':
      return BranchResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ClientPolicyResponse':
      return ClientPolicyResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CommitDetailResponse':
      return CommitDetailResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CommitHistoryResponse':
      return CommitHistoryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CommitSummaryResponse':
      return CommitSummaryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ContentReportResponse':
      return ContentReportResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CookingMetadata':
      return CookingMetadata.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CookingStep':
      return CookingStep.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CreateBranchRequest':
      return CreateBranchRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateCommitRequest':
      return CreateCommitRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateContentReportRequest':
      return CreateContentReportRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateMediaUploadRequest':
      return CreateMediaUploadRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateRecipeRequest':
      return CreateRecipeRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Difficulty':
    case 'ExportedBranch':
      return ExportedBranch.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExportedCommit':
      return ExportedCommit.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExportedMediaAsset':
      return ExportedMediaAsset.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExportedRecipe':
      return ExportedRecipe.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'FieldError':
      return FieldError.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LoginRequest':
      return LoginRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MediaAssetResponse':
      return MediaAssetResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MediaPurpose':
    case 'MediaRef':
      return MediaRef.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MediaStatus':
    case 'MediaUploadGrantResponse':
      return MediaUploadGrantResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ProblemDetails':
      return ProblemDetails.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PublicUserProfileResponse':
      return PublicUserProfileResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Quantity':
      return Quantity.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'RecipeDetailResponse':
      return RecipeDetailResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecipeIngredient':
      return RecipeIngredient.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecipePageResponse':
      return RecipePageResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecipeSnapshot':
      return RecipeSnapshot.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecipeSummaryResponse':
      return RecipeSummaryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecipeVisibility':
    case 'RefreshRequest':
      return RefreshRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RegisterRequest':
      return RegisterRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReportReason':
    case 'ReportStatus':
    case 'ReportTargetType':
    case 'Temperature':
      return Temperature.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TemperatureUnit':
    case 'UpdateAvatarRequest':
      return UpdateAvatarRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateVisibilityRequest':
      return UpdateVisibilityRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UserDataExportResponse':
      return UserDataExportResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UserProfileResponse':
      return UserProfileResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    default:
      RegExpMatch? match;

      if (value is List && (match = _regList.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toList(growable: growable)
            as ReturnType;
      }
      if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toSet()
            as ReturnType;
      }
      if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
        targetType = match![1]!.trim(); // ignore: parameter_assignments
        return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map(
                (dynamic v) => deserialize<BaseType, BaseType>(
                  v,
                  targetType,
                  growable: growable,
                ),
              ),
            )
            as ReturnType;
      }
      break;
  }
  throw Exception('Cannot deserialize');
}
