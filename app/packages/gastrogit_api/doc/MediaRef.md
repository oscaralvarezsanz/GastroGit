# gastrogit_api.model.MediaRef

## Load the model package
```dart
import 'package:gastrogit_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**mediaId** | **String** |  | 
**sha256** | **String** | Content SHA-256 hex digest populated authoritatively by the backend | [optional] 
**width** | **int** |  | [optional] 
**height** | **int** |  | [optional] 
**altText** | **String** | Optional accessible caption/alt text (pipe character '|' disallowed) | [optional] 
**url** | **String** | Time-bucketed pre-signed GET URL, or null when deleted or unavailable | [optional] 
**expiresAt** | [**DateTime**](DateTime.md) | Expiration timestamp of the signed GET URL | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


