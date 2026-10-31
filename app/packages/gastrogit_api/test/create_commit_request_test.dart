import 'package:test/test.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

// tests for CreateCommitRequest
void main() {
  final CreateCommitRequest? instance = /* CreateCommitRequest(...) */ null;
  // TODO add properties to the entity

  group(CreateCommitRequest, () {
    // Target branch name (required if not passed in request URL path)
    // String branchName
    test('to test the property `branchName`', () async {
      // TODO
    });

    // Current head commit ID of the branch for CAS / fast-forward check
    // String expectedHeadCommitId
    test('to test the property `expectedHeadCommitId`', () async {
      // TODO
    });

    // String message
    test('to test the property `message`', () async {
      // TODO
    });

    // RecipeSnapshot snapshot
    test('to test the property `snapshot`', () async {
      // TODO
    });
  });
}
