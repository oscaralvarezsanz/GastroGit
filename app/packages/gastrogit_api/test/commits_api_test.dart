import 'package:test/test.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

/// tests for CommitsApi
void main() {
  final instance = GastrogitApi().getCommitsApi();

  group(CommitsApi, () {
    // Create a new commit on a branch
    //
    // Accepts the target branch name in the request body to avoid URL path encoding ambiguities with hierarchical branch names (e.g. `exp/more-pepper`).
    //
    //Future<CommitDetailResponse> createCommit(String ownerHandle, String recipeSlug, CreateCommitRequest createCommitRequest) async
    test('test createCommit', () async {
      // TODO
    });

    // Create a new commit on the named branch
    //
    //Future<CommitDetailResponse> createCommitOnBranch(String ownerHandle, String recipeSlug, String branchName, CreateCommitRequest createCommitRequest) async
    test('test createCommitOnBranch', () async {
      // TODO
    });

    // Get commit details by 64-char hash or UUID
    //
    //Future<CommitDetailResponse> getCommit(String ownerHandle, String recipeSlug, String commitRef) async
    test('test getCommit', () async {
      // TODO
    });

    // Get recipe commit history and branches
    //
    //Future<CommitHistoryResponse> getRecipeHistory(String ownerHandle, String recipeSlug, { String branch, bool firstParentOnly, String cursor, int limit }) async
    test('test getRecipeHistory', () async {
      // TODO
    });
  });
}
