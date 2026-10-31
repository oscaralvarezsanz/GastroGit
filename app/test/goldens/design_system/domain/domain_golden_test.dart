@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/design_system.dart';
import '../../../helpers/golden_scenarios.dart';

void main() {
  group('Domain Components Golden Tests', () {
    gastroGoldenGroup(
      'Domain Components',
      [
        const GoldenScenario(
          name: 'QuantityChips',
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                QuantityChip(
                  quantity: QuantityView(amount: 320, unitCode: 'g'),
                ),
                QuantityChip(
                  quantity: QuantityView(amount: 0.15, unitCode: 'kg'),
                ),
                QuantityChip(
                  quantity: QuantityView(amount: 4, unitCode: 'unit'),
                ),
                QuantityChip(
                  quantity: QuantityView(amount: 1, unitCode: 'tsp'),
                ),
                QuantityChip(
                  quantity: QuantityView(amount: 2, unitCode: 'tbsp'),
                ),
                QuantityChip(
                  quantity: QuantityView(amount: 1.5, unitCode: 'cup'),
                ),
                QuantityChip(
                  quantity: QuantityView(amount: 1, unitCode: 'clove'),
                ),
                QuantityChip(quantity: QuantityView(unitCode: 'to_taste')),
                QuantityChip(
                  quantity: QuantityView(amount: 320, unitCode: 'g'),
                  emphasis: QuantityEmphasis.strong,
                ),
              ],
            ),
          ),
        ),
        const GoldenScenario(
          name: 'IngredientRows',
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IngredientRow(
                  ingredient: IngredientView(
                    slug: 'spaghetti',
                    name: 'Spaghetti',
                    quantity: QuantityView(amount: 320, unitCode: 'g'),
                    anchor: true,
                  ),
                ),
                Divider(height: 1),
                IngredientRow(
                  ingredient: IngredientView(
                    slug: 'guanciale',
                    name: 'Guanciale',
                    quantity: QuantityView(amount: 150, unitCode: 'g'),
                    preparation: 'cut into strips',
                  ),
                ),
                Divider(height: 1),
                IngredientRow(
                  ingredient: IngredientView(
                    slug: 'grana-padano',
                    name: 'Grana Padano',
                    quantity: QuantityView(amount: 20, unitCode: 'g'),
                    preparation: 'finely grated',
                    optional: true,
                  ),
                ),
                Divider(height: 1),
                IngredientRow(
                  ingredient: IngredientView(
                    slug: 'black-pepper',
                    name: 'Black pepper',
                    quantity: QuantityView(unitCode: 'to_taste'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const GoldenScenario(
          name: 'StepCards',
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StepCard(
                  step: StepView(
                    id: 's1',
                    number: 1,
                    instruction:
                        'Sauté guanciale strips in a skillet until fat renders.',
                    durationSeconds: 480,
                    temperature: TemperatureView(
                      degrees: 160,
                      unit: TemperatureUnitView.c,
                    ),
                  ),
                ),
                SizedBox(height: 12),
                StepCard(
                  step: StepView(
                    id: 's2',
                    number: 2,
                    instruction:
                        'Whisk yolks, grated Pecorino Romano and pepper into a paste.',
                    durationSeconds: 120,
                  ),
                  selected: true,
                ),
                SizedBox(height: 12),
                StepCard(
                  step: StepView(
                    id: 's3',
                    number: 3,
                    instruction: 'Boil spaghetti al dente in salted water.',
                    temperature: TemperatureView(
                      degrees: 100,
                      unit: TemperatureUnitView.c,
                    ),
                  ),
                ),
                SizedBox(height: 12),
                StepCard(
                  step: StepView(
                    id: 's4',
                    number: 4,
                    instruction:
                        'Toss pasta vigorously with cheese and egg mixture off heat.',
                  ),
                ),
              ],
            ),
          ),
        ),
        GoldenScenario(
          name: 'CommitNodes',
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CommitNode(
                  commit: CommitView(
                    hash: 'd6e9f13a1b2c',
                    message: "Merge branch 'exp/more-pepper' into main",
                    authorHandle: 'oscar',
                    createdAt: DateTime.now().subtract(
                      const Duration(minutes: 5),
                    ),
                    isMerge: true,
                  ),
                  laneColor: const Color(0xFFB8321C),
                  isHead: true,
                  showBottomLine: true,
                  branches: const [
                    BranchView(name: 'main', isDefault: true, laneIndex: 0),
                  ],
                ),
                CommitNode(
                  commit: CommitView(
                    hash: 'c5d8e02f6a1b',
                    message:
                        'Toast 5g coarsely cracked black pepper in rendered guanciale fat',
                    authorHandle: 'oscar',
                    createdAt: DateTime.now().subtract(
                      const Duration(hours: 3),
                    ),
                  ),
                  laneColor: const Color(0xFF2F6B3A),
                  showTopLine: true,
                  showBottomLine: true,
                  branches: const [
                    BranchView(name: 'exp/more-pepper', laneIndex: 1),
                  ],
                ),
                CommitNode(
                  commit: CommitView(
                    hash: 'a3f8a80d4e5f',
                    message: 'Initial recipe: traditional Roman Carbonara',
                    authorHandle: 'oscar',
                    createdAt: DateTime.now().subtract(const Duration(days: 2)),
                  ),
                  laneColor: const Color(0xFFB8321C),
                  showTopLine: true,
                ),
              ],
            ),
          ),
        ),
        const GoldenScenario(
          name: 'BranchPills',
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                BranchPill(
                  branch: BranchView(
                    name: 'main',
                    isDefault: true,
                    laneIndex: 0,
                  ),
                ),
                BranchPill(
                  branch: BranchView(name: 'exp/more-pepper', laneIndex: 1),
                ),
                BranchPill(
                  branch: BranchView(name: 'exp/grana-padano-40', laneIndex: 2),
                ),
                BranchPill(
                  branch: BranchView(name: 'feat/plum-lane', laneIndex: 3),
                ),
                BranchPill(
                  branch: BranchView(name: 'feat/ocean-lane', laneIndex: 4),
                ),
                BranchPill(
                  branch: BranchView(name: 'feat/paprika-lane', laneIndex: 5),
                ),
                BranchPill(
                  branch: BranchView(
                    name: 'main',
                    isDefault: true,
                    laneIndex: 0,
                  ),
                  selected: true,
                ),
                BranchPill(
                  branch: BranchView(name: 'exp/grana-padano-40', laneIndex: 2),
                  selected: true,
                ),
              ],
            ),
          ),
        ),
        GoldenScenario(
          name: 'AddressesChefsBadges',
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const RecipeAddress(
                  ownerHandle: 'oscar',
                  slug: 'carbonara-clasica',
                ),
                const SizedBox(height: 8),
                RecipeAddress(
                  ownerHandle: 'oscar',
                  slug: 'carbonara-clasica',
                  onOwnerTap: () {},
                ),
                const SizedBox(height: 8),
                const SizedBox(
                  width: 220,
                  child: RecipeAddress(
                    ownerHandle: 'oscar',
                    slug: 'very-long-authentic-carbonara-recipe-overflow-test',
                  ),
                ),
                const SizedBox(height: 16),
                const ChefChip(handle: 'oscar', displayName: 'Oscar Álvarez'),
                const SizedBox(height: 8),
                const ChefChip(handle: 'mario'),
                const SizedBox(height: 8),
                const ChefChip(),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    VisibilityBadge(isPublic: true),
                    SizedBox(width: 8),
                    VisibilityBadge(isPublic: false),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
      fileName: 'domain_components_sheet',
      locales: true,
      maxWidth: 420.0,
    );
  });
}
