import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/tasting_note_commit_card.dart';

void main() {
  Widget buildTestWidget({
    bool isCreateMode = false,
    String whatChanged = '',
    String tastingNote = '',
    bool hasChanges = true,
    bool canSubmit = true,
    bool isSubmitting = false,
    ValueChanged<String>? onWhatChangedChanged,
    ValueChanged<String>? onTastingNoteChanged,
    VoidCallback? onSubmit,
  }) {
    return MaterialApp(
      theme: GastroTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: TastingNoteCommitCard(
            isCreateMode: isCreateMode,
            whatChanged: whatChanged,
            tastingNote: tastingNote,
            hasChanges: hasChanges,
            canSubmit: canSubmit,
            isSubmitting: isSubmitting,
            onWhatChangedChanged: onWhatChangedChanged ?? (_) {},
            onTastingNoteChanged: onTastingNoteChanged ?? (_) {},
            onSubmit: onSubmit ?? () {},
          ),
        ),
      ),
    );
  }

  group('TastingNoteCommitCard', () {
    testWidgets(
      'renders prompt 1 and prompt 2 fields with remaining char counter',
      (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            whatChanged: 'Dialed back black pepper',
            tastingNote: 'Was too spicy',
          ),
        );

        expect(find.text('What changed?'), findsOneWidget);
        expect(find.text('Why? / Tasting Note (optional)'), findsOneWidget);
        expect(find.textContaining('characters left'), findsOneWidget);
        expect(find.text('Record Iteration'), findsOneWidget);
      },
    );

    testWidgets('shows no-changes helper when hasChanges is false in edit mode', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          isCreateMode: false,
          hasChanges: false,
          canSubmit: false,
        ),
      );

      expect(
        find.text(
          'Make at least one change to the ingredients, steps, or metadata to record a new iteration.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows Create Recipe button label in create mode', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(isCreateMode: true));

      expect(find.text('Create Recipe'), findsOneWidget);
    });

    testWidgets(
      'typing invokes callbacks and tapping submit invokes onSubmit',
      (tester) async {
        var submitted = false;
        String? changedText;

        await tester.pumpWidget(
          buildTestWidget(
            whatChanged: 'Dialed back pepper',
            canSubmit: true,
            onWhatChangedChanged: (val) => changedText = val,
            onSubmit: () => submitted = true,
          ),
        );

        await tester.tap(find.text('Record Iteration'));
        await tester.pump();

        expect(submitted, isTrue);

        final textFields = find.byType(TextField);
        await tester.enterText(textFields.first, 'New headline');
        await tester.pump();

        expect(changedText, 'New headline');
      },
    );
  });
}
