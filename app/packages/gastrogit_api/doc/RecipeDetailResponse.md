# gastrogit_api.model.RecipeDetailResponse

## Load the model package
```dart
import 'package:gastrogit_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**ownerId** | **String** |  | 
**ownerHandle** | **String** |  | 
**ownerAvatar** | [**MediaRef**](MediaRef.md) |  | [optional] 
**name** | **String** |  | 
**slug** | **String** |  | 
**description** | **String** |  | [optional] 
**visibility** | [**RecipeVisibility**](RecipeVisibility.md) |  | 
**defaultBranchId** | **String** |  | 
**defaultBranchName** | **String** |  | 
**headCommit** | [**CommitSummaryResponse**](CommitSummaryResponse.md) |  | 
**coverPhoto** | [**MediaRef**](MediaRef.md) |  | [optional] 
**createdAt** | [**DateTime**](DateTime.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


