import 'package:flutter/material.dart';
import 'package:gastrogit/design_system/design_system.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import '../fixtures/carbonara_fixtures.dart';

@widgetbook.UseCase(name: 'QuantityChip', type: QuantityChip, path: '[Domain]')
Widget quantityChipUseCase(BuildContext context) {
  final amount = context.knobs.doubleOrNull.input(
    label: 'Amount',
    initialValue: 320,
  );
  final unitCode = context.knobs.string(label: 'Unit Code', initialValue: 'g');
  final isStrong = context.knobs.boolean(
    label: 'Strong Emphasis',
    initialValue: false,
  );

  return Center(
    child: QuantityChip(
      quantity: QuantityView(amount: amount, unitCode: unitCode),
      emphasis: isStrong ? QuantityEmphasis.strong : QuantityEmphasis.normal,
    ),
  );
}

@widgetbook.UseCase(
  name: 'IngredientRow',
  type: IngredientRow,
  path: '[Domain]',
)
Widget ingredientRowUseCase(BuildContext context) {
  final name = context.knobs.string(label: 'Name', initialValue: 'Guanciale');
  final amount = context.knobs.doubleOrNull.input(
    label: 'Amount',
    initialValue: 150,
  );
  final unitCode = context.knobs.string(label: 'Unit Code', initialValue: 'g');
  final preparation = context.knobs.stringOrNull(
    label: 'Preparation',
    initialValue: 'cut into strips',
  );
  final isAnchor = context.knobs.boolean(label: 'Anchor', initialValue: false);
  final isOptional = context.knobs.boolean(
    label: 'Optional',
    initialValue: false,
  );
  final isDense = context.knobs.boolean(label: 'Dense', initialValue: false);

  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: Card(
        child: IngredientRow(
          ingredient: IngredientView(
            slug: 'ingredient',
            name: name,
            quantity: QuantityView(amount: amount, unitCode: unitCode),
            preparation: preparation,
            anchor: isAnchor,
            optional: isOptional,
          ),
          dense: isDense,
          onTap: () {},
        ),
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'StepCard', type: StepCard, path: '[Domain]')
Widget stepCardUseCase(BuildContext context) {
  final number = context.knobs.int.input(label: 'Step Number', initialValue: 1);
  final instruction = context.knobs.string(
    label: 'Instruction',
    initialValue:
        'Sauté guanciale strips in a skillet over medium-low heat until browned and fat renders.',
  );
  final duration = context.knobs.intOrNull.input(
    label: 'Duration Seconds',
    initialValue: 480,
  );
  final degrees = context.knobs.intOrNull.input(
    label: 'Degrees (°C)',
    initialValue: 160,
  );
  final isSelected = context.knobs.boolean(
    label: 'Selected',
    initialValue: false,
  );

  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: StepCard(
        step: StepView(
          id: 'step-$number',
          number: number,
          instruction: instruction,
          durationSeconds: duration,
          temperature: degrees != null
              ? TemperatureView(degrees: degrees, unit: TemperatureUnitView.c)
              : null,
        ),
        selected: isSelected,
        onTap: () {},
      ),
    ),
  );
}

@widgetbook.UseCase(name: 'CommitHash', type: CommitHash, path: '[Domain]')
Widget commitHashUseCase(BuildContext context) {
  final hash = context.knobs.string(
    label: 'Hash',
    initialValue:
        'a3f8a80d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b',
  );
  final length = context.knobs.int.input(
    label: 'Truncated Length',
    initialValue: 7,
  );
  final copyable = context.knobs.boolean(label: 'Copyable', initialValue: true);

  return Center(
    child: CommitHash(hash: hash, length: length, copyable: copyable),
  );
}

@widgetbook.UseCase(name: 'BranchPill', type: BranchPill, path: '[Domain]')
Widget branchPillUseCase(BuildContext context) {
  final name = context.knobs.string(
    label: 'Branch Name',
    initialValue: 'exp/more-pepper',
  );
  final laneIndex = context.knobs.int.input(
    label: 'Lane Index',
    initialValue: 1,
  );
  final isDefault = context.knobs.boolean(
    label: 'Is Default',
    initialValue: false,
  );
  final selected = context.knobs.boolean(
    label: 'Selected',
    initialValue: false,
  );

  return Center(
    child: BranchPill(
      branch: BranchView(
        name: name,
        laneIndex: laneIndex,
        isDefault: isDefault,
      ),
      selected: selected,
      onTap: () {},
    ),
  );
}

@widgetbook.UseCase(
  name: 'RecipeAddress',
  type: RecipeAddress,
  path: '[Domain]',
)
Widget recipeAddressUseCase(BuildContext context) {
  final owner = context.knobs.string(
    label: 'Owner Handle',
    initialValue: 'oscar',
  );
  final slug = context.knobs.string(
    label: 'Slug',
    initialValue: 'carbonara-clasica',
  );
  final tappable = context.knobs.boolean(
    label: 'Tappable Owner',
    initialValue: true,
  );

  return Center(
    child: RecipeAddress(
      ownerHandle: owner,
      slug: slug,
      onOwnerTap: tappable ? () {} : null,
    ),
  );
}

@widgetbook.UseCase(name: 'ChefChip', type: ChefChip, path: '[Domain]')
Widget chefChipUseCase(BuildContext context) {
  final handle = context.knobs.stringOrNull(
    label: 'Handle',
    initialValue: 'oscar',
  );
  final displayName = context.knobs.stringOrNull(
    label: 'Display Name',
    initialValue: 'Oscar Álvarez',
  );

  return Center(
    child: ChefChip(handle: handle, displayName: displayName, onTap: () {}),
  );
}

@widgetbook.UseCase(
  name: 'VisibilityBadge',
  type: VisibilityBadge,
  path: '[Domain]',
)
Widget visibilityBadgeUseCase(BuildContext context) {
  final isPublic = context.knobs.boolean(
    label: 'Is Public',
    initialValue: true,
  );

  return Center(child: VisibilityBadge(isPublic: isPublic));
}

/// Composite widget rendering the full Carbonara showcase recipe.
class CarbonaraCompositeView extends StatelessWidget {
  const CarbonaraCompositeView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header with recipe address, visibility, and author
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const RecipeAddress(
                    ownerHandle: 'oscar',
                    slug: 'carbonara-clasica',
                  ),
                  const VisibilityBadge(isPublic: true),
                ],
              ),
              const SizedBox(height: 8),
              const ChefChip(handle: 'oscar', displayName: 'Oscar Álvarez'),
              const SizedBox(height: 16),
              // Branches
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: CarbonaraFixtures.branches
                    .map((b) => BranchPill(branch: b))
                    .toList(),
              ),
              const SizedBox(height: 24),
              // Ingredients section
              Text('Ingredients', style: context.text.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (
                      int i = 0;
                      i < CarbonaraFixtures.ingredients.length;
                      i++
                    ) ...[
                      if (i > 0) const Divider(height: 1),
                      IngredientRow(
                        ingredient: CarbonaraFixtures.ingredients[i],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Steps section
              Text('Steps', style: context.text.titleLarge),
              const SizedBox(height: 12),
              for (final step in CarbonaraFixtures.steps) ...[
                StepCard(step: step),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 16),
              // Commit History
              Text('History', style: context.text.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      for (
                        int i = 0;
                        i < CarbonaraFixtures.commits.length;
                        i++
                      ) ...[
                        CommitNode(
                          commit: CarbonaraFixtures.commits[i],
                          laneColor: context
                              .tokens
                              .lanes[i % context.tokens.lanes.length],
                          isHead: i == 0,
                          showTopLine: i > 0,
                          showBottomLine:
                              i < CarbonaraFixtures.commits.length - 1,
                          branches: i == 0
                              ? [CarbonaraFixtures.branches[0]]
                              : (i == 2
                                    ? [CarbonaraFixtures.branches[1]]
                                    : const []),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@widgetbook.UseCase(
  name: 'Carbonara',
  type: CarbonaraCompositeView,
  path: '[Domain]',
)
Widget carbonaraShowcaseUseCase(BuildContext context) {
  return const CarbonaraCompositeView();
}
