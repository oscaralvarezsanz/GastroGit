# gastrogit_api.model.ProblemDetails

## Load the model package
```dart
import 'package:gastrogit_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**type** | **String** | RFC 9457 URI reference identifying problem type | 
**title** | **String** | Short, human-readable summary of problem | 
**status** | **int** | HTTP status code | 
**detail** | **String** | Human-readable explanation specific to this occurrence | 
**instance** | **String** | URI reference identifying specific occurrence | 
**errorCode** | **String** | Stable machine-readable error code | 
**timestamp** | [**DateTime**](DateTime.md) | Time error occurred | 
**fieldErrors** | [**List&lt;FieldError&gt;**](FieldError.md) | Field-level validation failures | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


