# gastrogit_api.model.MediaUploadGrantResponse

## Load the model package
```dart
import 'package:gastrogit_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**mediaId** | **String** |  | 
**status** | [**MediaStatus**](MediaStatus.md) |  | 
**alreadyExists** | **bool** | True when an identical READY asset owned by the caller was reused | 
**uploadUrl** | **String** | Pre-signed S3/R2 PUT URL (present when alreadyExists is false) | [optional] 
**requiredHeaders** | **Map&lt;String, String&gt;** | Exact HTTP headers that must be included in the direct PUT upload | [optional] 
**url** | **String** | Time-bucketed pre-signed GET URL (present when alreadyExists is true) | [optional] 
**expiresAt** | [**DateTime**](DateTime.md) | Expiration timestamp of uploadUrl or signed GET url | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


