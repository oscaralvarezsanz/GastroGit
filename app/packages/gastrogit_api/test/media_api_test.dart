import 'package:test/test.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

/// tests for MediaApi
void main() {
  final instance = GastrogitApi().getMediaApi();

  group(MediaApi, () {
    // Verify and confirm a direct upload to object storage
    //
    //Future<MediaAssetResponse> confirmMediaUpload(String mediaId) async
    test('test confirmMediaUpload', () async {
      // TODO
    });

    // Request a pre-signed upload URL or reuse an existing identical READY asset
    //
    //Future<MediaUploadGrantResponse> requestMediaUpload(CreateMediaUploadRequest createMediaUploadRequest) async
    test('test requestMediaUpload', () async {
      // TODO
    });
  });
}
