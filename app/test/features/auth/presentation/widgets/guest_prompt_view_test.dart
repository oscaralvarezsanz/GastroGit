import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/auth/presentation/widgets/guest_prompt_view.dart';

void main() {
  Widget buildTestable({
    String redirectUri = '/me/recipes',
    VoidCallback? onSignIn,
    VoidCallback? onSignUp,
    String? title,
    String? description,
  }) {
    return MaterialApp(
      theme: GastroTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: GuestPromptView(
          redirectUri: redirectUri,
          title: title,
          description: description,
          onSignIn: onSignIn,
          onSignUp: onSignUp,
        ),
      ),
    );
  }

  group('GuestPromptView', () {
    testWidgets('renders illustration, title, description and action buttons', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestable(
          title: 'Your Culinary Hub',
          description: 'Sign in to manage and version your favorite recipes.',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GgIllustration), findsOneWidget);
      expect(find.text('Your Culinary Hub'), findsOneWidget);
      expect(
        find.text('Sign in to manage and version your favorite recipes.'),
        findsOneWidget,
      );
      expect(find.byType(GgButton), findsNWidgets(2));
    });

    testWidgets('triggers onSignIn and onSignUp callbacks when tapped', (
      tester,
    ) async {
      var signInTapped = false;
      var signUpTapped = false;

      await tester.pumpWidget(
        buildTestable(
          onSignIn: () => signInTapped = true,
          onSignUp: () => signUpTapped = true,
        ),
      );
      await tester.pumpAndSettle();

      final signInFinder = find.widgetWithText(GgButton, 'Sign in');
      final signUpFinder = find.widgetWithText(GgButton, 'Sign up');

      expect(signInFinder, findsOneWidget);
      expect(signUpFinder, findsOneWidget);

      await tester.tap(signInFinder);
      await tester.pumpAndSettle();
      expect(signInTapped, isTrue);

      await tester.tap(signUpFinder);
      await tester.pumpAndSettle();
      expect(signUpTapped, isTrue);
    });
  });
}
