# gastrogit_api.model.CreateContentReportRequest

## Load the model package
```dart
import 'package:gastrogit_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**targetType** | [**ReportTargetType**](ReportTargetType.md) | Target type being reported (defaults to RECIPE when omitted) | [optional] [default to ReportTargetType.RECIPE]
**ownerHandle** | **String** |  | 
**recipeSlug** | **String** | Recipe slug (required when targetType is RECIPE) | [optional] 
**reason** | [**ReportReason**](ReportReason.md) |  | 
**details** | **String** |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


