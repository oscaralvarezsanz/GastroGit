import 'package:test/test.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

/// tests for ExploreApi
void main() {
  final instance = GastrogitApi().getExploreApi();

  group(ExploreApi, () {
    // Explore public recipes
    //
    //Future<RecipePageResponse> exploreRecipes({ String q, String cursor, int limit }) async
    test('test exploreRecipes', () async {
      // TODO
    });
  });
}
