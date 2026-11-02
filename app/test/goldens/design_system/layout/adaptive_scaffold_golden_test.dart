@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/network/connectivity/connectivity_controller.dart';
import 'package:gastrogit/design_system/brand_assets.dart';
import 'package:gastrogit/design_system/components/icons/gg_icon.dart';
import 'package:gastrogit/design_system/layout/adaptive_scaffold.dart';
import 'package:logging/logging.dart';
import '../../../helpers/golden_scenarios.dart';

void main() {
  final destinations = [
    const AdaptiveScaffoldDestination(
      label: 'Explore',
      icon: GgIcon(BrandAssets.iconNavExplore),
    ),
    const AdaptiveScaffoldDestination(
      label: 'My Recipes',
      icon: GgIcon(BrandAssets.iconNavRecipes),
    ),
    const AdaptiveScaffoldDestination(
      label: 'Profile',
      icon: GgIcon(BrandAssets.iconNavProfile),
    ),
  ];

  Widget buildSampleContent(String label) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Shell placeholder content area'),
        ],
      ),
    );
  }

  group('AdaptiveScaffold Golden Tests', () {
    gastroGoldenGroup(
      'AdaptiveScaffold Breakpoints',
      fileName: 'adaptive_scaffold_breakpoints',
      constraints: const BoxConstraints(),
      overrides: [
        environmentProvider.overrideWithValue(
          const AppEnvironment(
            apiBaseUrl: 'https://api.gastrogit.com',
            envName: EnvName.prod,
            logLevel: Level.INFO,
          ),
        ),
        isOfflineProvider.overrideWith((ref) => false),
      ],
      [
        GoldenScenario(
          name: 'Compact (390px)',
          child: SizedBox(
            width: 390,
            height: 500,
            child: AdaptiveScaffold(
              currentIndex: 0,
              onDestinationSelected: (_) {},
              destinations: destinations,
              body: buildSampleContent(
                'Compact Viewport (Bottom Navigation Bar)',
              ),
            ),
          ),
        ),
        GoldenScenario(
          name: 'Medium (768px)',
          child: SizedBox(
            width: 768,
            height: 500,
            child: AdaptiveScaffold(
              currentIndex: 1,
              onDestinationSelected: (_) {},
              destinations: destinations,
              body: buildSampleContent('Medium Viewport (Collapsed Rail)'),
            ),
          ),
        ),
        GoldenScenario(
          name: 'Expanded (1280px)',
          child: SizedBox(
            width: 1280,
            height: 500,
            child: AdaptiveScaffold(
              currentIndex: 0,
              onDestinationSelected: (_) {},
              destinations: destinations,
              body: buildSampleContent(
                'Expanded Viewport (Extended Rail with Wordmark)',
              ),
            ),
          ),
        ),
      ],
    );
  });
}
