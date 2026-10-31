import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/components/states/gg_skeleton.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('GgLoadingIndicator', () {
    testWidgets('exposes liveRegion semantics with label', (tester) async {
      await tester.pumpGastro(
        const GgLoadingIndicator(label: 'Fetching recipes...'),
        settle: false,
      );

      expect(
        tester.getSemantics(find.byType(GgLoadingIndicator)),
        matchesSemantics(label: 'Fetching recipes...', isLiveRegion: true),
      );
    });
  });

  group('GgSkeleton', () {
    testWidgets('when disableAnimations is true, no ticker is active', (
      tester,
    ) async {
      await tester.pumpGastro(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Column(
            children: [
              GgSkeleton.box(width: 100, height: 100),
              GgSkeleton.line(),
              GgSkeleton.circle(size: 40),
            ],
          ),
        ),
      );

      // Animation ticker should not be running
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('GgSkeletonList wraps items with single Loading semantics', (
      tester,
    ) async {
      await tester.pumpGastro(
        GgSkeletonList(
          count: 3,
          itemBuilder: (context, index) => const GgSkeleton.line(),
        ),
        settle: false,
      );

      final semantics = tester.getSemantics(find.byType(GgSkeletonList));
      expect(semantics.label, contains('Loading'));
    });
  });

  group('GgEmptyState', () {
    testWidgets('action callback fires on tap', (tester) async {
      var actionFired = false;
      await tester.pumpGastro(
        GgEmptyState(
          illustration: GgIllustrationType.emptyRecipes,
          title: 'No Recipes Yet',
          message: 'Create your first recipe to get started.',
          actionLabel: 'Create Recipe',
          onAction: () => actionFired = true,
        ),
      );

      expect(find.text('No Recipes Yet'), findsOneWidget);
      expect(
        find.text('Create your first recipe to get started.'),
        findsOneWidget,
      );
      expect(find.text('Create Recipe'), findsOneWidget);

      await tester.tap(find.text('Create Recipe'));
      expect(actionFired, isTrue);
    });

    testWidgets('illustration hides when available height < 360 px', (
      tester,
    ) async {
      await tester.pumpGastro(
        const Center(
          child: SizedBox(
            width: 400,
            height: 300, // < 360 px
            child: GgEmptyState(
              illustration: GgIllustrationType.emptySearch,
              title: 'No Results',
            ),
          ),
        ),
      );

      expect(find.byType(GgIllustration), findsNothing);
      expect(find.text('No Results'), findsOneWidget);
    });
  });

  group('GgErrorState', () {
    testWidgets('retry callback fires in full variant', (tester) async {
      var retried = false;
      await tester.pumpGastro(
        GgErrorState(
          title: 'Failed to Load',
          message: 'Network error occurred.',
          onRetry: () => retried = true,
        ),
      );

      expect(find.text('Failed to Load'), findsOneWidget);
      expect(find.text('Network error occurred.'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);
    });

    testWidgets('compact variant renders inline row with retry button', (
      tester,
    ) async {
      var retried = false;
      await tester.pumpGastro(
        GgErrorState(
          title: 'Failed to save',
          message: 'Conflict detected.',
          compact: true,
          onRetry: () => retried = true,
        ),
      );

      expect(find.text('Failed to save'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);

      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);
    });
  });
}
