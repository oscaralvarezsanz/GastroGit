# gastrogit_api.api.CommitsApi

## Load the API package
```dart
import 'package:gastrogit_api/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createCommit**](CommitsApi.md#createcommit) | **POST** /api/v1/recipes/{ownerHandle}/{recipeSlug}/commits | Create a new commit on a branch
[**createCommitOnBranch**](CommitsApi.md#createcommitonbranch) | **POST** /api/v1/recipes/{ownerHandle}/{recipeSlug}/branches/{branchName}/commits | Create a new commit on the named branch
[**getCommit**](CommitsApi.md#getcommit) | **GET** /api/v1/recipes/{ownerHandle}/{recipeSlug}/commits/{commitRef} | Get commit details by 64-char hash or UUID
[**getRecipeHistory**](CommitsApi.md#getrecipehistory) | **GET** /api/v1/recipes/{ownerHandle}/{recipeSlug}/history | Get recipe commit history and branches


# **createCommit**
> CommitDetailResponse createCommit(ownerHandle, recipeSlug, createCommitRequest)

Create a new commit on a branch

Accepts the target branch name in the request body to avoid URL path encoding ambiguities with hierarchical branch names (e.g. `exp/more-pepper`). 

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getCommitsApi();
final String ownerHandle = ownerHandle_example; // String | Handle of the chef
final String recipeSlug = recipeSlug_example; // String | Recipe URL slug
final CreateCommitRequest createCommitRequest = ; // CreateCommitRequest | 

try {
    final response = api.createCommit(ownerHandle, recipeSlug, createCommitRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CommitsApi->createCommit: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ownerHandle** | **String**| Handle of the chef | 
 **recipeSlug** | **String**| Recipe URL slug | 
 **createCommitRequest** | [**CreateCommitRequest**](CreateCommitRequest.md)|  | 

### Return type

[**CommitDetailResponse**](CommitDetailResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createCommitOnBranch**
> CommitDetailResponse createCommitOnBranch(ownerHandle, recipeSlug, branchName, createCommitRequest)

Create a new commit on the named branch

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getCommitsApi();
final String ownerHandle = ownerHandle_example; // String | Handle of the chef
final String recipeSlug = recipeSlug_example; // String | Recipe URL slug
final String branchName = branchName_example; // String | Target branch name
final CreateCommitRequest createCommitRequest = ; // CreateCommitRequest | 

try {
    final response = api.createCommitOnBranch(ownerHandle, recipeSlug, branchName, createCommitRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CommitsApi->createCommitOnBranch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ownerHandle** | **String**| Handle of the chef | 
 **recipeSlug** | **String**| Recipe URL slug | 
 **branchName** | **String**| Target branch name | 
 **createCommitRequest** | [**CreateCommitRequest**](CreateCommitRequest.md)|  | 

### Return type

[**CommitDetailResponse**](CommitDetailResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getCommit**
> CommitDetailResponse getCommit(ownerHandle, recipeSlug, commitRef)

Get commit details by 64-char hash or UUID

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getCommitsApi();
final String ownerHandle = ownerHandle_example; // String | Handle of the chef
final String recipeSlug = recipeSlug_example; // String | Recipe URL slug
final String commitRef = commitRef_example; // String | Commit hash (64 hex characters) or UUID

try {
    final response = api.getCommit(ownerHandle, recipeSlug, commitRef);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CommitsApi->getCommit: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ownerHandle** | **String**| Handle of the chef | 
 **recipeSlug** | **String**| Recipe URL slug | 
 **commitRef** | **String**| Commit hash (64 hex characters) or UUID | 

### Return type

[**CommitDetailResponse**](CommitDetailResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getRecipeHistory**
> CommitHistoryResponse getRecipeHistory(ownerHandle, recipeSlug, branch, firstParentOnly, cursor, limit)

Get recipe commit history and branches

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getCommitsApi();
final String ownerHandle = ownerHandle_example; // String | Handle of the chef
final String recipeSlug = recipeSlug_example; // String | Recipe URL slug
final String branch = branch_example; // String | Branch to traverse (defaults to recipe default branch)
final bool firstParentOnly = true; // bool | Whether to restrict traversal to first parents
final String cursor = cursor_example; // String | Opaque pagination cursor
final int limit = 56; // int | Page size

try {
    final response = api.getRecipeHistory(ownerHandle, recipeSlug, branch, firstParentOnly, cursor, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CommitsApi->getRecipeHistory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ownerHandle** | **String**| Handle of the chef | 
 **recipeSlug** | **String**| Recipe URL slug | 
 **branch** | **String**| Branch to traverse (defaults to recipe default branch) | [optional] 
 **firstParentOnly** | **bool**| Whether to restrict traversal to first parents | [optional] [default to false]
 **cursor** | **String**| Opaque pagination cursor | [optional] 
 **limit** | **int**| Page size | [optional] [default to 20]

### Return type

[**CommitHistoryResponse**](CommitHistoryResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

