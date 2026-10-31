import 'package:dio/dio.dart';

/// Creates the platform [HttpClientAdapter] for IO/native platforms.
HttpClientAdapter createPlatformHttpClientAdapter({
  bool withCredentials = true,
}) {
  return HttpClientAdapter();
}
