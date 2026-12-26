import 'package:test/test.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

// tests for MediaUploadGrantResponse
void main() {
  final MediaUploadGrantResponse? instance = /* MediaUploadGrantResponse(...) */
      null;
  // TODO add properties to the entity

  group(MediaUploadGrantResponse, () {
    // String mediaId
    test('to test the property `mediaId`', () async {
      // TODO
    });

    // MediaStatus status
    test('to test the property `status`', () async {
      // TODO
    });

    // True when an identical READY asset owned by the caller was reused
    // bool alreadyExists
    test('to test the property `alreadyExists`', () async {
      // TODO
    });

    // Pre-signed S3/R2 PUT URL (present when alreadyExists is false)
    // String uploadUrl
    test('to test the property `uploadUrl`', () async {
      // TODO
    });

    // Exact HTTP headers that must be included in the direct PUT upload
    // Map<String, String> requiredHeaders
    test('to test the property `requiredHeaders`', () async {
      // TODO
    });

    // Time-bucketed pre-signed GET URL (present when alreadyExists is true)
    // String url
    test('to test the property `url`', () async {
      // TODO
    });

    // Expiration timestamp of uploadUrl or signed GET url
    // DateTime expiresAt
    test('to test the property `expiresAt`', () async {
      // TODO
    });
  });
}
