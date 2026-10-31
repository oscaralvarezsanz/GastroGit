# gastrogit_api.api.RecipesApi

## Load the API package
```dart
import 'package:gastrogit_api/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createRecipe**](RecipesApi.md#createrecipe) | **POST** /api/v1/recipes | Create a recipe atomically with initial root commit and main branch
[**deleteRecipe**](RecipesApi.md#deleterecipe) | **DELETE** /api/v1/recipes/{ownerHandle}/{recipeSlug} | Delete a recipe (owner only)
[**getRecipe**](RecipesApi.md#getrecipe) | **GET** /api/v1/recipes/{ownerHandle}/{recipeSlug} | Get recipe details by chef handle and slug
[**listMyRecipes**](RecipesApi.md#listmyrecipes) | **GET** /api/v1/recipes | List authenticated user recipes (public and private)
[**listUserRecipes**](RecipesApi.md#listuserrecipes) | **GET** /api/v1/users/{ownerHandle}/recipes | List recipes of a given user
[**updateRecipeVisibility**](RecipesApi.md#updaterecipevisibility) | **PATCH** /api/v1/recipes/{ownerHandle}/{recipeSlug}/visibility | Update recipe visibility (PUBLIC / PRIVATE)


# **createRecipe**
> RecipeDetailResponse createRecipe(createRecipeRequest)

Create a recipe atomically with initial root commit and main branch

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getRecipesApi();
final CreateRecipeRequest createRecipeRequest = ; // CreateRecipeRequest | 

try {
    final response = api.createRecipe(createRecipeRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RecipesApi->createRecipe: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **createRecipeRequest** | [**CreateRecipeRequest**](CreateRecipeRequest.md)|  | 

### Return type

[**RecipeDetailResponse**](RecipeDetailResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteRecipe**
> deleteRecipe(ownerHandle, recipeSlug)

Delete a recipe (owner only)

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getRecipesApi();
final String ownerHandle = ownerHandle_example; // String | Handle of the chef
final String recipeSlug = recipeSlug_example; // String | Recipe URL slug

try {
    api.deleteRecipe(ownerHandle, recipeSlug);
} on DioException catch (e) {
    print('Exception when calling RecipesApi->deleteRecipe: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ownerHandle** | **String**| Handle of the chef | 
 **recipeSlug** | **String**| Recipe URL slug | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getRecipe**
> RecipeDetailResponse getRecipe(ownerHandle, recipeSlug)

Get recipe details by chef handle and slug

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getRecipesApi();
final String ownerHandle = ownerHandle_example; // String | Handle of the chef
final String recipeSlug = recipeSlug_example; // String | Recipe URL slug

try {
    final response = api.getRecipe(ownerHandle, recipeSlug);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RecipesApi->getRecipe: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ownerHandle** | **String**| Handle of the chef | 
 **recipeSlug** | **String**| Recipe URL slug | 

### Return type

[**RecipeDetailResponse**](RecipeDetailResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMyRecipes**
> RecipePageResponse listMyRecipes(cursor, limit)

List authenticated user recipes (public and private)

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getRecipesApi();
final String cursor = cursor_example; // String | Opaque pagination cursor
final int limit = 56; // int | Page size

try {
    final response = api.listMyRecipes(cursor, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RecipesApi->listMyRecipes: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cursor** | **String**| Opaque pagination cursor | [optional] 
 **limit** | **int**| Page size | [optional] [default to 20]

### Return type

[**RecipePageResponse**](RecipePageResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listUserRecipes**
> RecipePageResponse listUserRecipes(ownerHandle, cursor, limit)

List recipes of a given user

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getRecipesApi();
final String ownerHandle = ownerHandle_example; // String | Handle of the chef
final String cursor = cursor_example; // String | Opaque pagination cursor
final int limit = 56; // int | Page size

try {
    final response = api.listUserRecipes(ownerHandle, cursor, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RecipesApi->listUserRecipes: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ownerHandle** | **String**| Handle of the chef | 
 **cursor** | **String**| Opaque pagination cursor | [optional] 
 **limit** | **int**| Page size | [optional] [default to 20]

### Return type

[**RecipePageResponse**](RecipePageResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateRecipeVisibility**
> RecipeDetailResponse updateRecipeVisibility(ownerHandle, recipeSlug, updateVisibilityRequest)

Update recipe visibility (PUBLIC / PRIVATE)

### Example
```dart
import 'package:gastrogit_api/api.dart';

final api = GastrogitApi().getRecipesApi();
final String ownerHandle = ownerHandle_example; // String | Handle of the chef
final String recipeSlug = recipeSlug_example; // String | Recipe URL slug
final UpdateVisibilityRequest updateVisibilityRequest = ; // UpdateVisibilityRequest | 

try {
    final response = api.updateRecipeVisibility(ownerHandle, recipeSlug, updateVisibilityRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RecipesApi->updateRecipeVisibility: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ownerHandle** | **String**| Handle of the chef | 
 **recipeSlug** | **String**| Recipe URL slug | 
 **updateVisibilityRequest** | [**UpdateVisibilityRequest**](UpdateVisibilityRequest.md)|  | 

### Return type

[**RecipeDetailResponse**](RecipeDetailResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json, application/problem+json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

