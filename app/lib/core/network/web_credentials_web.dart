import 'package:dio/browser.dart';
import 'package:dio/dio.dart';

/// Creates the platform [HttpClientAdapter] for Web platform with credentials enabled.
HttpClientAdapter createPlatformHttpClientAdapter({
  bool withCredentials = true,
}) {
  final adapter = BrowserHttpClientAdapter(withCredentials: withCredentials);
  return adapter;
}
