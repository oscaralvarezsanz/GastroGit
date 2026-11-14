import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/overlays/gg_bottom_sheet.dart';
import 'package:gastrogit/design_system/components/overlays/gg_dialog.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('showGgDialog', () {
    testWidgets('displays title, content, and primaryAction', (tester) async {
      await tester.pumpGastro(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showGgDialog<void>(
                  context: context,
                  title: 'Delete branch?',
                  content: const Text('This action cannot be undone.'),
                  primaryAction: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Confirm'),
                  ),
                );
              },
              child: const Text('Open Dialog'),
            );
          },
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Delete branch?'), findsOneWidget);
      expect(find.text('This action cannot be undone.'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(find.text('Delete branch?'), findsNothing);
    });
  });

  group('showGgBottomSheet', () {
    testWidgets('opens sheet with drag handle and content', (tester) async {
      await tester.pumpGastro(
        Builder(
          builder: (context) {
            return ElevatedButton(
              onPressed: () {
                showGgBottomSheet<void>(
                  context: context,
                  title: 'Filter Recipes',
                  builder: (ctx) => const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Sheet Content'),
                  ),
                );
              },
              child: const Text('Open Sheet'),
            );
          },
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Filter Recipes'), findsOneWidget);
      expect(find.text('Sheet Content'), findsOneWidget);
      final sheet = tester.widget<BottomSheet>(find.byType(BottomSheet));
      expect(sheet.showDragHandle, isFalse);
      expect(
        find.byKey(const Key('gg_bottom_sheet_drag_handle')),
        findsOneWidget,
      );
    });
  });
}
