@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/components/states/gg_skeleton.dart';
import '../../../helpers/golden_scenarios.dart';

void main() {
  group('States Golden Tests', () {
    gastroGoldenGroup(
      'Loading and Skeleton States',
      [
        GoldenScenario(
          name: 'Loading Indicators',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                GgLoadingIndicator(),
                GgLoadingIndicator(label: 'Syncing recipes...'),
              ],
            ),
          ),
        ),
        GoldenScenario(
          name: 'Skeletons',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: 320,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: const [
                      GgSkeleton.circle(size: 48),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GgSkeleton.line(width: 140, height: 16),
                            SizedBox(height: 6),
                            GgSkeleton.line(width: 80, height: 12),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const GgSkeleton.box(width: double.infinity, height: 80),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    gastroGoldenGroup(
      'Empty and Error States',
      [
        GoldenScenario(
          name: 'Empty State Full',
          child: SizedBox(
            height: 480,
            width: 360,
            child: GgEmptyState(
              illustration: GgIllustrationType.emptyRecipes,
              title: 'No Recipes Found',
              message: 'Your search did not match any recipes in your collection.',
              actionLabel: 'Create Recipe',
              onAction: () {},
            ),
          ),
        ),
        GoldenScenario(
          name: 'Error State Full',
          child: SizedBox(
            height: 480,
            width: 360,
            child: GgErrorState(
              title: 'Failed to Load',
              message: 'Could not connect to the recipe server. Please check your network connection.',
              onRetry: () {},
              onBack: () {},
            ),
          ),
        ),
        GoldenScenario(
          name: 'Error State Compact',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: 360,
              child: GgErrorState.compact(
                message: 'Failed to refresh latest changes.',
                onRetry: () {},
              ),
            ),
          ),
        ),
      ],
    );
  });
}
