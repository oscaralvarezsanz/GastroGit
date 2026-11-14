import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  group('RecipeCard', () {
    testWidgets('renders friendly dish title above RecipeAddress', (
      tester,
    ) async {
      final recipe = RecipeSummary(
        id: 'rec-1',
        ownerId: 'u1',
        ownerHandle: 'oscar',
        name: 'Tortilla de patatas',
        slug: 'tortilla-de-patatas',
        description: 'Jugosa con cebolla pochada.',
        isPublic: true,
        createdAt: DateTime.utc(2026, 10, 20),
      );

      await tester.pumpGastro(RecipeCard(recipe: recipe));

      final titleDy = tester.getTopLeft(find.text('Tortilla de patatas')).dy;
      final addressDy = tester.getTopLeft(find.byType(RecipeAddress)).dy;
      expect(titleDy, lessThan(addressDy));
    });
  });
}
