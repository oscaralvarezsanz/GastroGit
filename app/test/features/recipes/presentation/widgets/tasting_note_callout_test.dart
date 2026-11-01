import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/tasting_note_callout.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  group('TastingNoteCallout', () {
    testWidgets('renders tasting note title and content with editorial styling', (
      tester,
    ) async {
      const note =
          'Increased pecorino ratio for a sharper bite and reduced black pepper by 20%.';

      await tester.pumpGastro(
        const Scaffold(body: TastingNoteCallout(tastingNote: note)),
      );
      await tester.pumpAndSettle();

      expect(find.text("Chef's Tasting Note"), findsOneWidget);
      expect(find.text(note), findsOneWidget);
      expect(find.byIcon(Icons.format_quote_rounded), findsOneWidget);
    });
  });
}
