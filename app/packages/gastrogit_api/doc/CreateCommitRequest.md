# gastrogit_api.model.CreateCommitRequest

## Load the model package
```dart
import 'package:gastrogit_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**branchName** | **String** | Target branch name (required if not passed in request URL path) | [optional] 
**expectedHeadCommitId** | **String** | Current head commit ID of the branch for CAS / fast-forward check | 
**message** | **String** |  | 
**snapshot** | [**RecipeSnapshot**](RecipeSnapshot.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


