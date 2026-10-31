# gastrogit_api.model.AuthResponse

## Load the model package
```dart
import 'package:gastrogit_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**user** | [**UserProfileResponse**](UserProfileResponse.md) |  | 
**accessToken** | **String** | Short-lived JWT bearer token | 
**expiresIn** | **int** | Token lifespan in seconds | 
**refreshToken** | **String** | Rotating refresh token (when not set in HTTP-only cookie) | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


