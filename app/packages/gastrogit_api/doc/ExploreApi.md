# gastrogit_api.api.ExploreApi

## Load the API package
```dart
import 'package:gastrogit_api/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**exploreRecipes**](ExploreApi.md#explorerecipes) | **GET** /api/v1/explore/recipes | Explore public recipes


# **exploreRecipes**
> RecipePageResponse exploreRecipes(q, cursor, limit)

Explore public recipes

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getExploreApi();
final String q = q_example; // String | Optional search query matching recipe name, slug, or chef handle
final String cursor = cursor_example; // String | Opaque pagination cursor
final int limit = 56; // int | Page size

try {
    final response = api.exploreRecipes(q, cursor, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ExploreApi->exploreRecipes: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **q** | **String**| Optional search query matching recipe name, slug, or chef handle | [optional] 
 **cursor** | **String**| Opaque pagination cursor | [optional] 
 **limit** | **int**| Page size | [optional] [default to 20]

### Return type

[**RecipePageResponse**](RecipePageResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

