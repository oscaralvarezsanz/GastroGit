import 'package:test/test.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

/// tests for BranchesApi
void main() {
  final instance = GastrogitApi().getBranchesApi();

  group(BranchesApi, () {
    // Create a new branch pointing to an existing commit
    //
    //Future<BranchResponse> createBranch(String ownerHandle, String recipeSlug, CreateBranchRequest createBranchRequest) async
    test('test createBranch', () async {
      // TODO
    });

    // Delete a branch
    //
    // Branch name is passed as query parameter to safely support slashes (e.g. `exp/more-pepper`).
    //
    //Future deleteBranch(String ownerHandle, String recipeSlug, String name) async
    test('test deleteBranch', () async {
      // TODO
    });

    // List all branches of a recipe
    //
    //Future<List<BranchResponse>> listBranches(String ownerHandle, String recipeSlug) async
    test('test listBranches', () async {
      // TODO
    });
  });
}
