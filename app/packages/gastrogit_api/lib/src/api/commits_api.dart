//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:gastrogit_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:gastrogit_api/src/model/commit_detail_response.dart';
import 'package:gastrogit_api/src/model/commit_history_response.dart';
import 'package:gastrogit_api/src/model/create_commit_request.dart';

class CommitsApi {
  final Dio _dio;

  const CommitsApi(this._dio);

  /// Create a new commit on a branch
  /// Accepts the target branch name in the request body to avoid URL path encoding ambiguities with hierarchical branch names (e.g. &#x60;exp/more-pepper&#x60;).
  ///
  /// Parameters:
  /// * [ownerHandle] - Handle of the chef
  /// * [recipeSlug] - Recipe URL slug
  /// * [createCommitRequest]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [CommitDetailResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<CommitDetailResponse>> createCommit({
    required String ownerHandle,
    required String recipeSlug,
    required CreateCommitRequest createCommitRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/recipes/{ownerHandle}/{recipeSlug}/commits'
        .replaceAll(
          '{'
          r'ownerHandle'
          '}',
          ownerHandle.toString(),
        )
        .replaceAll(
          '{'
          r'recipeSlug'
          '}',
          recipeSlug.toString(),
        );
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{...?headers},
      extra: <String, dynamic>{'secure': <Map<String, String>>[], ...?extra},
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(createCommitRequest);
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _options.compose(_dio.options, _path),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    CommitDetailResponse? _responseData;

    try {
      final rawData = _response.data;
      _responseData = rawData == null
          ? null
          : deserialize<CommitDetailResponse, CommitDetailResponse>(
              rawData,
              'CommitDetailResponse',
              growable: true,
            );
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<CommitDetailResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Create a new commit on the named branch
  ///
  ///
  /// Parameters:
  /// * [ownerHandle] - Handle of the chef
  /// * [recipeSlug] - Recipe URL slug
  /// * [branchName] - Target branch name
  /// * [createCommitRequest]
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [CommitDetailResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<CommitDetailResponse>> createCommitOnBranch({
    required String ownerHandle,
    required String recipeSlug,
    required String branchName,
    required CreateCommitRequest createCommitRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path =
        r'/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches/{branchName}/commits'
            .replaceAll(
              '{'
              r'ownerHandle'
              '}',
              ownerHandle.toString(),
            )
            .replaceAll(
              '{'
              r'recipeSlug'
              '}',
              recipeSlug.toString(),
            )
            .replaceAll(
              '{'
              r'branchName'
              '}',
              branchName.toString(),
            );
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{...?headers},
      extra: <String, dynamic>{'secure': <Map<String, String>>[], ...?extra},
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      _bodyData = jsonEncode(createCommitRequest);
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _options.compose(_dio.options, _path),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    CommitDetailResponse? _responseData;

    try {
      final rawData = _response.data;
      _responseData = rawData == null
          ? null
          : deserialize<CommitDetailResponse, CommitDetailResponse>(
              rawData,
              'CommitDetailResponse',
              growable: true,
            );
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<CommitDetailResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Get commit details by 64-char hash or UUID
  ///
  ///
  /// Parameters:
  /// * [ownerHandle] - Handle of the chef
  /// * [recipeSlug] - Recipe URL slug
  /// * [commitRef] - Commit hash (64 hex characters) or UUID
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [CommitDetailResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<CommitDetailResponse>> getCommit({
    required String ownerHandle,
    required String recipeSlug,
    required String commitRef,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path =
        r'/api/v1/recipes/{ownerHandle}/{recipeSlug}/commits/{commitRef}'
            .replaceAll(
              '{'
              r'ownerHandle'
              '}',
              ownerHandle.toString(),
            )
            .replaceAll(
              '{'
              r'recipeSlug'
              '}',
              recipeSlug.toString(),
            )
            .replaceAll(
              '{'
              r'commitRef'
              '}',
              commitRef.toString(),
            );
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{...?headers},
      extra: <String, dynamic>{'secure': <Map<String, String>>[], ...?extra},
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    CommitDetailResponse? _responseData;

    try {
      final rawData = _response.data;
      _responseData = rawData == null
          ? null
          : deserialize<CommitDetailResponse, CommitDetailResponse>(
              rawData,
              'CommitDetailResponse',
              growable: true,
            );
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<CommitDetailResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Get recipe commit history and branches
  ///
  ///
  /// Parameters:
  /// * [ownerHandle] - Handle of the chef
  /// * [recipeSlug] - Recipe URL slug
  /// * [branch] - Branch to traverse (defaults to recipe default branch)
  /// * [firstParentOnly] - Whether to restrict traversal to first parents
  /// * [cursor] - Opaque pagination cursor
  /// * [limit] - Page size
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [CommitHistoryResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<CommitHistoryResponse>> getRecipeHistory({
    required String ownerHandle,
    required String recipeSlug,
    String? branch,
    bool? firstParentOnly = false,
    String? cursor,
    int? limit = 20,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/api/v1/recipes/{ownerHandle}/{recipeSlug}/history'
        .replaceAll(
          '{'
          r'ownerHandle'
          '}',
          ownerHandle.toString(),
        )
        .replaceAll(
          '{'
          r'recipeSlug'
          '}',
          recipeSlug.toString(),
        );
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{...?headers},
      extra: <String, dynamic>{'secure': <Map<String, String>>[], ...?extra},
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (branch != null) r'branch': branch,
      if (firstParentOnly != null) r'firstParentOnly': firstParentOnly,
      if (cursor != null) r'cursor': cursor,
      if (limit != null) r'limit': limit,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    CommitHistoryResponse? _responseData;

    try {
      final rawData = _response.data;
      _responseData = rawData == null
          ? null
          : deserialize<CommitHistoryResponse, CommitHistoryResponse>(
              rawData,
              'CommitHistoryResponse',
              growable: true,
            );
    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<CommitHistoryResponse>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }
}
