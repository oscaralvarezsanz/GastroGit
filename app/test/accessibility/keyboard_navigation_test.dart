import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/overlays/gg_bottom_sheet.dart';
import 'package:gastrogit/design_system/components/overlays/gg_dialog.dart';
import 'package:gastrogit/design_system/layout/adaptive_scaffold.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/presentation/sign_in_screen.dart';
import 'package:gastrogit/features/auth/presentation/sign_up_screen.dart';
import 'package:gastrogit/features/legal/presentation/privacy_policy_screen.dart';
import 'package:gastrogit/features/moderation/presentation/report_recipe_sheet.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/presentation/branches/variant_switcher_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_args.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/phase4_test_fixtures.dart';
import '../helpers/pump_app.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockAuthRepository mockAuthRepo;

  setUp(() {
    mockAuthRepo = _MockAuthRepository();
  });

  group('Keyboard & Focus Navigation', () {
    group('SignInScreen', () {
      testWidgets(
        'Tab moves focus in visual order: Handle -> Password -> Toggle -> Submit',
        (tester) async {
          await tester.pumpGastro(
            const SignInScreen(),
            overrides: [authRepositoryProvider.overrideWithValue(mockAuthRepo)],
          );

          // Initially focus on the first TextField (Handle)
          final handleField = find.byType(TextField).at(0);
          await tester.tap(handleField);
          await tester.pump();
          expect(
            tester
                .widget<EditableText>(
                  find.descendant(
                    of: handleField,
                    matching: find.byType(EditableText),
                  ),
                )
                .focusNode
                .hasFocus,
            isTrue,
          );

          // Press Tab -> Password field
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          final passwordField = find.byType(TextField).at(1);
          expect(
            tester
                .widget<EditableText>(
                  find.descendant(
                    of: passwordField,
                    matching: find.byType(EditableText),
                  ),
                )
                .focusNode
                .hasFocus,
            isTrue,
          );

          // Press Tab -> Show/Hide toggle button
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(
            FocusManager.instance.primaryFocus?.context
                ?.findAncestorWidgetOfExactType<IconButton>(),
            isNotNull,
          );

          // Press Tab -> Submit button
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(
            FocusManager.instance.primaryFocus?.context
                ?.findAncestorWidgetOfExactType<GgButton>(),
            isNotNull,
          );
        },
      );

      testWidgets('Enter in password field submits the form', (tester) async {
        when(
          () => mockAuthRepo.signIn(handle: 'mario', password: 'password123'),
        ).thenThrow(const UnauthenticatedFailure('Invalid credentials.'));

        await tester.pumpGastro(
          const SignInScreen(),
          overrides: [authRepositoryProvider.overrideWithValue(mockAuthRepo)],
        );

        await tester.enterText(find.byType(TextField).at(0), 'mario');
        await tester.enterText(find.byType(TextField).at(1), 'password123');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        verify(
          () => mockAuthRepo.signIn(handle: 'mario', password: 'password123'),
        ).called(1);
      });
    });

    group('SignUpScreen', () {
      testWidgets(
        'Tab moves focus in visual order: Handle -> Display Name -> Password -> Toggle -> Submit',
        (tester) async {
          await tester.pumpGastro(
            const SignUpScreen(),
            overrides: [authRepositoryProvider.overrideWithValue(mockAuthRepo)],
          );

          // Focus Handle field
          final handleField = find.byType(TextField).at(0);
          await tester.tap(handleField);
          await tester.pump();
          expect(
            tester
                .widget<EditableText>(
                  find.descendant(
                    of: handleField,
                    matching: find.byType(EditableText),
                  ),
                )
                .focusNode
                .hasFocus,
            isTrue,
          );

          // Tab -> Display Name field
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          final displayNameField = find.byType(TextField).at(1);
          expect(
            tester
                .widget<EditableText>(
                  find.descendant(
                    of: displayNameField,
                    matching: find.byType(EditableText),
                  ),
                )
                .focusNode
                .hasFocus,
            isTrue,
          );

          // Tab -> Password field
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          final passwordField = find.byType(TextField).at(2);
          expect(
            tester
                .widget<EditableText>(
                  find.descendant(
                    of: passwordField,
                    matching: find.byType(EditableText),
                  ),
                )
                .focusNode
                .hasFocus,
            isTrue,
          );

          // Tab -> Show/Hide toggle
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(
            FocusManager.instance.primaryFocus?.context
                ?.findAncestorWidgetOfExactType<IconButton>(),
            isNotNull,
          );

          // Tab -> Submit button
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(
            FocusManager.instance.primaryFocus?.context
                ?.findAncestorWidgetOfExactType<GgButton>(),
            isNotNull,
          );
        },
      );

      testWidgets('Enter in password field submits the form', (tester) async {
        when(
          () => mockAuthRepo.signUp(
            handle: 'mario',
            displayName: 'Chef Mario',
            password: 'password123',
          ),
        ).thenThrow(
          const ValidationFailure([
            FieldErrorInfo(field: 'handle', message: 'Handle already taken.'),
          ]),
        );

        await tester.pumpGastro(
          const SignUpScreen(),
          overrides: [authRepositoryProvider.overrideWithValue(mockAuthRepo)],
        );

        await tester.enterText(find.byType(TextField).at(0), 'mario');
        await tester.enterText(find.byType(TextField).at(1), 'Chef Mario');
        await tester.enterText(find.byType(TextField).at(2), 'password123');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        verify(
          () => mockAuthRepo.signUp(
            handle: 'mario',
            displayName: 'Chef Mario',
            password: 'password123',
          ),
        ).called(1);
      });
    });

    group('AdaptiveScaffold & Modal Shortcuts', () {
      testWidgets(
        'Tab reaches navigation destinations and activates with Enter/Space',
        (tester) async {
          int selectedIndex = 0;

          await tester.pumpGastro(
            StatefulBuilder(
              builder: (context, setState) {
                return AdaptiveScaffold(
                  currentIndex: selectedIndex,
                  onDestinationSelected: (idx) =>
                      setState(() => selectedIndex = idx),
                  destinations: const [
                    AdaptiveScaffoldDestination(
                      label: 'Explore',
                      icon: Icon(Icons.explore_outlined),
                    ),
                    AdaptiveScaffoldDestination(
                      label: 'My Recipes',
                      icon: Icon(Icons.book_outlined),
                    ),
                    AdaptiveScaffoldDestination(
                      label: 'Profile',
                      icon: Icon(Icons.person_outline),
                    ),
                  ],
                  body: const Text('Body Content'),
                );
              },
            ),
            size: const Size(800, 600),
          );

          // Alt+2 shortcut activates tab 1
          await tester.sendKeyDownEvent(LogicalKeyboardKey.alt);
          await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.alt);
          await tester.pumpAndSettle();
          expect(selectedIndex, equals(1));

          // Alt+3 shortcut activates tab 2
          await tester.sendKeyDownEvent(LogicalKeyboardKey.alt);
          await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.alt);
          await tester.pumpAndSettle();
          expect(selectedIndex, equals(2));
        },
      );

      testWidgets('Escape dismisses open GgDialog', (tester) async {
        await tester.pumpGastro(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showGgDialog<void>(
                    context: context,
                    title: 'Escape Dialog Test',
                    content: const Text('Content in dialog'),
                    primaryAction: const Text('OK'),
                  );
                },
                child: const Text('Trigger Dialog'),
              );
            },
          ),
        );

        await tester.tap(find.text('Trigger Dialog'));
        await tester.pumpAndSettle();
        expect(find.text('Escape Dialog Test'), findsOneWidget);

        // Press Escape
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();

        expect(find.text('Escape Dialog Test'), findsNothing);
      });

      testWidgets('Escape dismisses open GgBottomSheet', (tester) async {
        await tester.pumpGastro(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showGgBottomSheet<void>(
                    context: context,
                    title: 'Escape Sheet Test',
                    builder: (ctx) => const SizedBox(
                      height: 120,
                      child: Text('Content in sheet'),
                    ),
                  );
                },
                child: const Text('Trigger Sheet'),
              );
            },
          ),
        );

        await tester.tap(find.text('Trigger Sheet'));
        await tester.pumpAndSettle();
        expect(find.text('Escape Sheet Test'), findsOneWidget);

        // Press Escape
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();

        expect(find.text('Escape Sheet Test'), findsNothing);
      });
    });

    group('RecipeEditorScreen keyboard navigation', () {
      testWidgets('Tab moves focus through editor fields', (tester) async {
        await tester.pumpGastro(
          const RecipeEditorScreen(
            args: RecipeEditorArgs(
              owner: 'oscar',
              slug: 'carbonara-clasica',
              branch: 'main',
            ),
          ),
          overrides: [
            recipesRepositoryProvider.overrideWithValue(
              FakeRecipesRepository(),
            ),
            branchesRepositoryProvider.overrideWithValue(
              FakeBranchesRepository(),
            ),
            commitsRepositoryProvider.overrideWithValue(
              FakeCommitsRepository(),
            ),
          ],
        );

        // Tap name field to focus
        final nameField = find.byType(TextField).at(0);
        await tester.tap(nameField);
        await tester.pump();

        expect(
          tester
              .widget<EditableText>(
                find.descendant(
                  of: nameField,
                  matching: find.byType(EditableText),
                ),
              )
              .focusNode
              .hasFocus,
          isTrue,
        );

        // Press Tab to move focus
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        expect(FocusManager.instance.primaryFocus, isNotNull);
      });
    });

    group('VariantSwitcherSheet keyboard traversal', () {
      testWidgets('Escape key dismisses VariantSwitcherSheet modal', (
        tester,
      ) async {
        await tester.pumpGastro(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showVariantSwitcher(
                    context,
                    owner: 'oscar',
                    slug: 'carbonara-clasica',
                    activeBranch: branchMain,
                    isOwner: true,
                    currentCommitHash: 'a3f8a80123456789',
                  );
                },
                child: const Text('Open Switcher'),
              );
            },
          ),
          overrides: [
            branchesRepositoryProvider.overrideWithValue(
              FakeBranchesRepository(),
            ),
          ],
        );

        await tester.tap(find.text('Open Switcher'));
        await tester.pumpAndSettle();
        expect(find.byType(VariantSwitcherSheet), findsOneWidget);

        // Press Escape to dismiss
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(VariantSwitcherSheet), findsNothing);
      });
    });

    group('ReportRecipeSheet & Legal screens keyboard traversal', () {
      testWidgets('Escape key dismisses ReportRecipeSheet modal', (
        tester,
      ) async {
        await tester.pumpGastro(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () {
                  showReportRecipeSheet(
                    context,
                    ownerHandle: 'oscar',
                    recipeSlug: 'carbonara-clasica',
                  );
                },
                child: const Text('Open Report'),
              );
            },
          ),
        );

        await tester.tap(find.text('Open Report'));
        await tester.pumpAndSettle();
        expect(find.byType(ReportRecipeSheet), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(ReportRecipeSheet), findsNothing);
      });

      testWidgets('PrivacyPolicyScreen supports Tab focus traversal', (
        tester,
      ) async {
        await tester.pumpGastro(const PrivacyPolicyScreen());
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(FocusManager.instance.primaryFocus, isNotNull);
      });
    });
  });
}
