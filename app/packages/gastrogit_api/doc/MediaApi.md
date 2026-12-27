# gastrogit_api.api.MediaApi

## Load the API package
```dart
import 'package:gastrogit_api/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**confirmMediaUpload**](MediaApi.md#confirmmediaupload) | **POST** /api/v1/media/{mediaId}/confirm | Verify and confirm a direct upload to object storage
[**requestMediaUpload**](MediaApi.md#requestmediaupload) | **POST** /api/v1/media/uploads | Request a pre-signed upload URL or reuse an existing identical READY asset


# **confirmMediaUpload**
> MediaAssetResponse confirmMediaUpload(mediaId)

Verify and confirm a direct upload to object storage

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getMediaApi();
final String mediaId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Identifier of the pending media asset

try {
    final response = api.confirmMediaUpload(mediaId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MediaApi->confirmMediaUpload: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **mediaId** | **String**| Identifier of the pending media asset | 

### Return type

[**MediaAssetResponse**](MediaAssetResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **requestMediaUpload**
> MediaUploadGrantResponse requestMediaUpload(createMediaUploadRequest)

Request a pre-signed upload URL or reuse an existing identical READY asset

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getMediaApi();
final CreateMediaUploadRequest createMediaUploadRequest = ; // CreateMediaUploadRequest | 

try {
    final response = api.requestMediaUpload(createMediaUploadRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MediaApi->requestMediaUpload: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **createMediaUploadRequest** | [**CreateMediaUploadRequest**](CreateMediaUploadRequest.md)|  | 

### Return type

[**MediaUploadGrantResponse**](MediaUploadGrantResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

