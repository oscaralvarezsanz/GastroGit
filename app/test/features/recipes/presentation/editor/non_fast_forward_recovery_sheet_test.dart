import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/non_fast_forward_recovery_sheet.dart';

void main() {
  Widget buildTestWidget({
    required String whatChanged,
    required ValueChanged<String> onSaveAsVariant,
    required VoidCallback onReviewLatest,
  }) {
    return MaterialApp(
      theme: GastroTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: NonFastForwardRecoverySheet(
          whatChanged: whatChanged,
          onSaveAsVariant: onSaveAsVariant,
          onReviewLatest: onReviewLatest,
        ),
      ),
    );
  }

  group('NonFastForwardRecoverySheet', () {
    testWidgets('pre-fills suggested branch slug from whatChanged', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          whatChanged: 'Dialed back black pepper',
          onSaveAsVariant: (_) {},
          onReviewLatest: () {},
        ),
      );

      expect(find.text('Iteration Conflict'), findsOneWidget);
      expect(find.byType(GgButton), findsNWidgets(2));
      expect(find.text('exp/dialed-back-black-pepper'), findsOneWidget);
    });

    testWidgets(
      'tapping Save as a new Variant calls onSaveAsVariant with branch name',
      (tester) async {
        String? savedBranch;
        await tester.pumpWidget(
          buildTestWidget(
            whatChanged: 'Dialed back black pepper',
            onSaveAsVariant: (name) => savedBranch = name,
            onReviewLatest: () {},
          ),
        );

        await tester.tap(
          find.widgetWithText(GgButton, 'Save as a new Variant (Recommended)'),
        );
        await tester.pump();

        expect(savedBranch, 'exp/dialed-back-black-pepper');
      },
    );

    testWidgets('tapping Review against latest version calls onReviewLatest', (
      tester,
    ) async {
      var reviewCalled = false;
      await tester.pumpWidget(
        buildTestWidget(
          whatChanged: 'Dialed back black pepper',
          onSaveAsVariant: (_) {},
          onReviewLatest: () => reviewCalled = true,
        ),
      );

      await tester.tap(
        find.widgetWithText(GgButton, 'Review against latest version'),
      );
      await tester.pump();

      expect(reviewCalled, isTrue);
    });
  });
}
