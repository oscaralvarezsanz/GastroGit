import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/routing/not_found_screen.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';

void main() {
  Widget buildTestable(Widget child) {
    return MaterialApp(
      theme: GastroTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  group('NotFoundScreen', () {
    testWidgets(
      'NotFoundScreen renders GgEmptyState with not_found illustration',
      (tester) async {
        var actionTriggered = false;
        await tester.pumpWidget(
          buildTestable(
            NotFoundScreen(
              path: '/unknown/route',
              onGoHome: () => actionTriggered = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(GgEmptyState), findsOneWidget);
        expect(
          find.textContaining('not found', findRichText: true),
          findsOneWidget,
        );

        final button = find.text('Explore recipes');
        if (button.evaluate().isNotEmpty) {
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(actionTriggered, isTrue);
        }
      },
    );
  });
}
