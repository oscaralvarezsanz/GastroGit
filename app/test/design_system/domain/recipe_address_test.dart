import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('RecipeAddress', () {
    testWidgets('renders owner and slug in monospace', (tester) async {
      await tester.pumpGastro(
        const RecipeAddress(
          ownerHandle: 'oscar',
          slug: 'carbonara-clasica',
        ),
      );

      expect(find.text('oscar/carbonara-clasica'), findsOneWidget);
    });

    testWidgets('fires onOwnerTap when owner is clicked', (tester) async {
      bool ownerTapped = false;

      await tester.pumpGastro(
        RecipeAddress(
          ownerHandle: 'oscar',
          slug: 'carbonara-clasica',
          onOwnerTap: () => ownerTapped = true,
        ),
      );

      expect(find.text('oscar'), findsOneWidget);
      expect(find.text('/carbonara-clasica'), findsOneWidget);

      await tester.tap(find.text('oscar'));
      await tester.pump();
      expect(ownerTapped, isTrue);
    });

    testWidgets('handles long slug without overflowing', (tester) async {
      await tester.pumpGastro(
        const SizedBox(
          width: 200,
          child: RecipeAddress(
            ownerHandle: 'oscar',
            slug: 'super-long-traditional-italian-carbonara-recipe-with-pecorino',
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
