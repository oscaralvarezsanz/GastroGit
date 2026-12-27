import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/moderation/data/moderation_repository.dart';
import 'package:gastrogit/features/moderation/domain/report_reason_view.dart';
import 'package:gastrogit/features/moderation/presentation/report_recipe_sheet.dart';
import 'package:mocktail/mocktail.dart';

class MockModerationRepository extends Mock implements ModerationRepository {}

void main() {
  late MockModerationRepository mockRepo;

  setUpAll(() {
    registerFallbackValue(ReportReasonView.spam);
  });

  setUp(() {
    mockRepo = MockModerationRepository();
  });

  testWidgets('requires details when Other is selected and submits report', (
    tester,
  ) async {
    when(
      () => mockRepo.reportRecipe(
        ownerHandle: any(named: 'ownerHandle'),
        recipeSlug: any(named: 'recipeSlug'),
        reason: any(named: 'reason'),
        details: any(named: 'details'),
      ),
    ).thenAnswer((_) async => const Ok<void, AppFailure>(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [moderationRepositoryProvider.overrideWithValue(mockRepo)],
        child: MaterialApp(
          theme: GastroTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => showReportRecipeSheet(
                    context,
                    ownerHandle: 'mario',
                    recipeSlug: 'carbonara',
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // Select "Other reason"
    await tester.tap(find.text('Other reason'));
    await tester.pumpAndSettle();

    // Submit button should be disabled when details are blank
    final submitButtonFinder = find.widgetWithText(GgButton, 'Submit report');
    expect(tester.widget<GgButton>(submitButtonFinder).onPressed, isNull);

    // Type details
    await tester.enterText(find.byType(TextField), 'Misleading ingredients');
    await tester.pumpAndSettle();

    expect(tester.widget<GgButton>(submitButtonFinder).onPressed, isNotNull);

    await tester.tap(submitButtonFinder);
    await tester.pumpAndSettle();

    verify(
      () => mockRepo.reportRecipe(
        ownerHandle: 'mario',
        recipeSlug: 'carbonara',
        reason: ReportReasonView.other,
        details: 'Misleading ingredients',
      ),
    ).called(1);

    expect(
      find.text('Report submitted. Thank you for helping keep GastroGit safe.'),
      findsOneWidget,
    );
  });

  testWidgets('showReportChefSheet submits user profile report', (
    tester,
  ) async {
    when(
      () => mockRepo.reportUserProfile(
        ownerHandle: any(named: 'ownerHandle'),
        reason: any(named: 'reason'),
        details: any(named: 'details'),
      ),
    ).thenAnswer((_) async => const Ok<void, AppFailure>(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [moderationRepositoryProvider.overrideWithValue(mockRepo)],
        child: MaterialApp(
          theme: GastroTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () =>
                      showReportChefSheet(context, ownerHandle: 'mario'),
                  child: const Text('Open Chef Report'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Chef Report'));
    await tester.pumpAndSettle();

    expect(find.text('Report chef'), findsOneWidget);
    expect(find.text('@mario'), findsOneWidget);

    await tester.tap(find.text('Other reason'));
    await tester.pumpAndSettle();

    final submitButtonFinder = find.widgetWithText(GgButton, 'Submit report');
    expect(tester.widget<GgButton>(submitButtonFinder).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'Impersonation account');
    await tester.pumpAndSettle();

    expect(tester.widget<GgButton>(submitButtonFinder).onPressed, isNotNull);

    await tester.tap(submitButtonFinder);
    await tester.pumpAndSettle();

    verify(
      () => mockRepo.reportUserProfile(
        ownerHandle: 'mario',
        reason: ReportReasonView.other,
        details: 'Impersonation account',
      ),
    ).called(1);

    expect(
      find.text('Report submitted. Thank you for helping keep GastroGit safe.'),
      findsOneWidget,
    );
  });
}
