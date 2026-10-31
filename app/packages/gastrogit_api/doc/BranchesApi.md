# gastrogit_api.api.BranchesApi

## Load the API package
```dart
import 'package:gastrogit_api/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createBranch**](BranchesApi.md#createbranch) | **POST** /api/v1/recipes/{ownerHandle}/{recipeSlug}/branches | Create a new branch pointing to an existing commit
[**deleteBranch**](BranchesApi.md#deletebranch) | **DELETE** /api/v1/recipes/{ownerHandle}/{recipeSlug}/branches | Delete a branch
[**listBranches**](BranchesApi.md#listbranches) | **GET** /api/v1/recipes/{ownerHandle}/{recipeSlug}/branches | List all branches of a recipe


# **createBranch**
> BranchResponse createBranch(ownerHandle, recipeSlug, createBranchRequest)

Create a new branch pointing to an existing commit

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getBranchesApi();
final String ownerHandle = ownerHandle_example; // String | Handle of the chef
final String recipeSlug = recipeSlug_example; // String | Recipe URL slug
final CreateBranchRequest createBranchRequest = ; // CreateBranchRequest | 

try {
    final response = api.createBranch(ownerHandle, recipeSlug, createBranchRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BranchesApi->createBranch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ownerHandle** | **String**| Handle of the chef | 
 **recipeSlug** | **String**| Recipe URL slug | 
 **createBranchRequest** | [**CreateBranchRequest**](CreateBranchRequest.md)|  | 

### Return type

[**BranchResponse**](BranchResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteBranch**
> deleteBranch(ownerHandle, recipeSlug, name)

Delete a branch

Branch name is passed as query parameter to safely support slashes (e.g. `exp/more-pepper`).

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getBranchesApi();
final String ownerHandle = ownerHandle_example; // String | Handle of the chef
final String recipeSlug = recipeSlug_example; // String | Recipe URL slug
final String name = name_example; // String | Name of the branch to delete

try {
    api.deleteBranch(ownerHandle, recipeSlug, name);
} on DioException catch (e) {
    print('Exception when calling BranchesApi->deleteBranch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ownerHandle** | **String**| Handle of the chef | 
 **recipeSlug** | **String**| Recipe URL slug | 
 **name** | **String**| Name of the branch to delete | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listBranches**
> List<BranchResponse> listBranches(ownerHandle, recipeSlug)

List all branches of a recipe

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getBranchesApi();
final String ownerHandle = ownerHandle_example; // String | Handle of the chef
final String recipeSlug = recipeSlug_example; // String | Recipe URL slug

try {
    final response = api.listBranches(ownerHandle, recipeSlug);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BranchesApi->listBranches: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ownerHandle** | **String**| Handle of the chef | 
 **recipeSlug** | **String**| Recipe URL slug | 

### Return type

[**List&lt;BranchResponse&gt;**](BranchResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

