# gastrogit_api.api.IdentityApi

## Load the API package
```dart
import 'package:gastrogit_api/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**blockUser**](IdentityApi.md#blockuser) | **PUT** /api/v1/users/me/blocks/{handle} | Block a chef by handle (idempotent)
[**createContentReport**](IdentityApi.md#createcontentreport) | **POST** /api/v1/reports | Report a public recipe or chef profile for moderation review
[**deleteCurrentUser**](IdentityApi.md#deletecurrentuser) | **DELETE** /api/v1/users/me | Delete authenticated user account and all personal data
[**deleteCurrentUserAvatar**](IdentityApi.md#deletecurrentuseravatar) | **DELETE** /api/v1/users/me/avatar | Remove the authenticated user profile picture
[**exportMyData**](IdentityApi.md#exportmydata) | **GET** /api/v1/users/me/export | Export all personal data for the authenticated user (GDPR)
[**getClientPolicy**](IdentityApi.md#getclientpolicy) | **GET** /api/v1/meta/client-policy | Get client compatibility version policy
[**getCurrentUser**](IdentityApi.md#getcurrentuser) | **GET** /api/v1/users/me | Get current authenticated user profile
[**getUserByHandle**](IdentityApi.md#getuserbyhandle) | **GET** /api/v1/users/{handle} | Get public user profile by handle
[**listBlockedUsers**](IdentityApi.md#listblockedusers) | **GET** /api/v1/users/me/blocks | List chefs blocked by the authenticated user
[**login**](IdentityApi.md#login) | **POST** /api/v1/auth/login | Sign in with credentials
[**logout**](IdentityApi.md#logout) | **POST** /api/v1/auth/logout | Revoke refresh token and log out
[**refreshAccessToken**](IdentityApi.md#refreshaccesstoken) | **POST** /api/v1/auth/refresh | Refresh access token using rotating refresh token
[**register**](IdentityApi.md#register) | **POST** /api/v1/auth/register | Register a new user
[**unblockUser**](IdentityApi.md#unblockuser) | **DELETE** /api/v1/users/me/blocks/{handle} | Unblock a chef by handle (idempotent)
[**updateCurrentUserAvatar**](IdentityApi.md#updatecurrentuseravatar) | **PUT** /api/v1/users/me/avatar | Set or replace the authenticated user profile picture


# **blockUser**
> blockUser(handle)

Block a chef by handle (idempotent)

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();
final String handle = handle_example; // String | Handle of the chef to block

try {
    api.blockUser(handle);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->blockUser: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **handle** | **String**| Handle of the chef to block | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createContentReport**
> ContentReportResponse createContentReport(createContentReportRequest)

Report a public recipe or chef profile for moderation review

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();
final CreateContentReportRequest createContentReportRequest = ; // CreateContentReportRequest | 

try {
    final response = api.createContentReport(createContentReportRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->createContentReport: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **createContentReportRequest** | [**CreateContentReportRequest**](CreateContentReportRequest.md)|  | 

### Return type

[**ContentReportResponse**](ContentReportResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteCurrentUser**
> deleteCurrentUser()

Delete authenticated user account and all personal data

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();

try {
    api.deleteCurrentUser();
} on DioException catch (e) {
    print('Exception when calling IdentityApi->deleteCurrentUser: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteCurrentUserAvatar**
> deleteCurrentUserAvatar()

Remove the authenticated user profile picture

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();

try {
    api.deleteCurrentUserAvatar();
} on DioException catch (e) {
    print('Exception when calling IdentityApi->deleteCurrentUserAvatar: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **exportMyData**
> UserDataExportResponse exportMyData()

Export all personal data for the authenticated user (GDPR)

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();

try {
    final response = api.exportMyData();
    print(response);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->exportMyData: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**UserDataExportResponse**](UserDataExportResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getClientPolicy**
> ClientPolicyResponse getClientPolicy()

Get client compatibility version policy

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();

try {
    final response = api.getClientPolicy();
    print(response);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->getClientPolicy: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ClientPolicyResponse**](ClientPolicyResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getCurrentUser**
> UserProfileResponse getCurrentUser()

Get current authenticated user profile

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();

try {
    final response = api.getCurrentUser();
    print(response);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->getCurrentUser: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**UserProfileResponse**](UserProfileResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getUserByHandle**
> PublicUserProfileResponse getUserByHandle(handle)

Get public user profile by handle

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();
final String handle = handle_example; // String | Chef handle

try {
    final response = api.getUserByHandle(handle);
    print(response);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->getUserByHandle: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **handle** | **String**| Chef handle | 

### Return type

[**PublicUserProfileResponse**](PublicUserProfileResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listBlockedUsers**
> List<PublicUserProfileResponse> listBlockedUsers()

List chefs blocked by the authenticated user

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();

try {
    final response = api.listBlockedUsers();
    print(response);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->listBlockedUsers: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List&lt;PublicUserProfileResponse&gt;**](PublicUserProfileResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **login**
> AuthResponse login(loginRequest)

Sign in with credentials

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();
final LoginRequest loginRequest = ; // LoginRequest | 

try {
    final response = api.login(loginRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->login: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **loginRequest** | [**LoginRequest**](LoginRequest.md)|  | 

### Return type

[**AuthResponse**](AuthResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **logout**
> logout(gastrogitRefreshToken, refreshRequest)

Revoke refresh token and log out

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();
final String gastrogitRefreshToken = gastrogitRefreshToken_example; // String | Optional refresh token provided as an HTTP-only cookie
final RefreshRequest refreshRequest = ; // RefreshRequest | 

try {
    api.logout(gastrogitRefreshToken, refreshRequest);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->logout: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **gastrogitRefreshToken** | **String**| Optional refresh token provided as an HTTP-only cookie | [optional] 
 **refreshRequest** | [**RefreshRequest**](RefreshRequest.md)|  | [optional] 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **refreshAccessToken**
> AuthResponse refreshAccessToken(gastrogitRefreshToken, refreshRequest)

Refresh access token using rotating refresh token

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();
final String gastrogitRefreshToken = gastrogitRefreshToken_example; // String | Optional refresh token provided as an HTTP-only cookie
final RefreshRequest refreshRequest = ; // RefreshRequest | 

try {
    final response = api.refreshAccessToken(gastrogitRefreshToken, refreshRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->refreshAccessToken: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **gastrogitRefreshToken** | **String**| Optional refresh token provided as an HTTP-only cookie | [optional] 
 **refreshRequest** | [**RefreshRequest**](RefreshRequest.md)|  | [optional] 

### Return type

[**AuthResponse**](AuthResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **register**
> AuthResponse register(registerRequest)

Register a new user

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();
final RegisterRequest registerRequest = ; // RegisterRequest | 

try {
    final response = api.register(registerRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->register: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **registerRequest** | [**RegisterRequest**](RegisterRequest.md)|  | 

### Return type

[**AuthResponse**](AuthResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unblockUser**
> unblockUser(handle)

Unblock a chef by handle (idempotent)

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();
final String handle = handle_example; // String | Handle of the chef to unblock

try {
    api.unblockUser(handle);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->unblockUser: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **handle** | **String**| Handle of the chef to unblock | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateCurrentUserAvatar**
> UserProfileResponse updateCurrentUserAvatar(updateAvatarRequest)

Set or replace the authenticated user profile picture

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getIdentityApi();
final UpdateAvatarRequest updateAvatarRequest = ; // UpdateAvatarRequest | 

try {
    final response = api.updateCurrentUserAvatar(updateAvatarRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling IdentityApi->updateCurrentUserAvatar: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **updateAvatarRequest** | [**UpdateAvatarRequest**](UpdateAvatarRequest.md)|  | 

### Return type

[**UserProfileResponse**](UserProfileResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

