import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';

/// Carbonara showcase fixtures mirroring the Phase 2 seeder (ADR-017 §8, Task 06 §4.3).
abstract final class CarbonaraFixtures {
  static const ingredients = <IngredientView>[
    IngredientView(
      slug: 'spaghetti',
      name: 'Spaghetti',
      quantity: QuantityView(amount: 320, unitCode: 'g'),
      anchor: true,
    ),
    IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 150, unitCode: 'g'),
      preparation: 'cut into strips',
    ),
    IngredientView(
      slug: 'pecorino-romano',
      name: 'Pecorino Romano',
      quantity: QuantityView(amount: 50, unitCode: 'g'),
      preparation: 'finely grated',
    ),
    IngredientView(
      slug: 'egg-yolk',
      name: 'Egg yolk',
      quantity: QuantityView(amount: 4, unitCode: 'unit'),
    ),
    IngredientView(
      slug: 'black-pepper',
      name: 'Black pepper',
      quantity: QuantityView(unitCode: 'to_taste'),
      preparation: 'freshly cracked',
    ),
    IngredientView(
      slug: 'grana-padano',
      name: 'Grana Padano',
      quantity: QuantityView(amount: 20, unitCode: 'g'),
      preparation: 'finely grated',
      optional: true,
    ),
  ];

  static const steps = <StepView>[
    StepView(
      id: 'step-1',
      number: 1,
      instruction:
          'Sauté guanciale strips in a skillet over medium-low heat until browned and fat renders.',
      durationSeconds: 480,
      temperature: TemperatureView(degrees: 160, unit: TemperatureUnitView.c),
    ),
    StepView(
      id: 'step-2',
      number: 2,
      instruction:
          'Whisk whole egg, yolks, grated Pecorino Romano and black pepper in a bowl into a paste.',
      durationSeconds: 120,
    ),
    StepView(
      id: 'step-3',
      number: 3,
      instruction:
          'Boil spaghetti al dente, transfer to skillet, then off-heat toss with egg mixture and pasta water.',
      durationSeconds: 180,
      temperature: TemperatureView(degrees: 100, unit: TemperatureUnitView.c),
    ),
  ];

  static final commits = <CommitView>[
    CommitView(
      hash: 'a3f8a80d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b',
      message: 'Initial recipe: traditional Roman Carbonara',
      authorHandle: 'oscar',
      authorName: 'Oscar Álvarez',
      createdAt: DateTime.utc(2026, 10, 28, 10, 0, 0),
    ),
    CommitView(
      hash: 'b4c7d91e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c',
      message:
          'Increase Guanciale to 150g and use 4 yolks only for richer emulsion',
      authorHandle: 'oscar',
      authorName: 'Oscar Álvarez',
      createdAt: DateTime.utc(2026, 10, 28, 14, 30, 0),
    ),
    CommitView(
      hash: 'c5d8e02f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d',
      message:
          'Toast 5g coarsely cracked black pepper in rendered guanciale fat',
      authorHandle: 'oscar',
      authorName: 'Oscar Álvarez',
      createdAt: DateTime.utc(2026, 10, 29, 9, 15, 0),
    ),
    CommitView(
      hash: 'd6e9f13a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e',
      message: 'Merge branch \'exp/more-pepper\' into main',
      authorHandle: 'oscar',
      authorName: 'Oscar Álvarez',
      createdAt: DateTime.utc(2026, 10, 30, 11, 45, 0),
      isMerge: true,
    ),
  ];

  static const branches = <BranchView>[
    BranchView(name: 'main', isDefault: true, laneIndex: 0),
    BranchView(name: 'exp/more-pepper', laneIndex: 1),
    BranchView(name: 'exp/grana-padano-40', laneIndex: 2),
  ];
}
