import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/cooking_metadata_bar.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  group('CookingMetadataBar', () {
    testWidgets('renders servings, times, difficulty, and notes', (tester) async {
      const metadata = CookingMetadataView(
        servings: 4,
        prepTimeMinutes: 15,
        cookTimeMinutes: 20,
        difficulty: 'medium',
        notes: 'A Roman classic made without cream.',
      );

      await tester.pumpGastro(
        const Scaffold(
          body: CookingMetadataBar(metadata: metadata),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('4 servings'), findsOneWidget);
      expect(find.text('Prep: 15m'), findsOneWidget);
      expect(find.text('Cook: 20m'), findsOneWidget);
      expect(find.text('Total: 35m'), findsOneWidget);
      expect(find.text('Difficulty: medium'), findsOneWidget);
      expect(find.text("Chef's Notes"), findsOneWidget);
      expect(find.text('A Roman classic made without cream.'), findsOneWidget);
    });

    testWidgets('omits optional times and notes when null', (tester) async {
      const metadata = CookingMetadataView(
        servings: 2,
        difficulty: 'easy',
      );

      await tester.pumpGastro(
        const Scaffold(
          body: CookingMetadataBar(metadata: metadata),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 servings'), findsOneWidget);
      expect(find.text('Difficulty: easy'), findsOneWidget);
      expect(find.textContaining('Prep:'), findsNothing);
      expect(find.textContaining('Cook:'), findsNothing);
      expect(find.textContaining('Total:'), findsNothing);
      expect(find.text("Chef's Notes"), findsNothing);
    });
  });
}
