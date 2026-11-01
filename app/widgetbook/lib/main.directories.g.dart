// dart format width=80
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering

// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AppGenerator
// **************************************************************************

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:gastrogit_widgetbook/domain/domain_use_cases.dart'
    as _gastrogit_widgetbook_domain_domain_use_cases;
import 'package:gastrogit_widgetbook/features/auth/sign_in_use_case.dart'
    as _gastrogit_widgetbook_features_auth_sign_in_use_case;
import 'package:gastrogit_widgetbook/features/auth/sign_up_use_case.dart'
    as _gastrogit_widgetbook_features_auth_sign_up_use_case;
import 'package:gastrogit_widgetbook/features/auth/welcome_use_case.dart'
    as _gastrogit_widgetbook_features_auth_welcome_use_case;
import 'package:gastrogit_widgetbook/features/explore/explore_and_recipe_card_use_case.dart'
    as _gastrogit_widgetbook_features_explore_explore_and_recipe_card_use_case;
import 'package:gastrogit_widgetbook/features/recipes/culinary_visual_diff_card_use_case.dart'
    as _gastrogit_widgetbook_features_recipes_culinary_visual_diff_card_use_case;
import 'package:gastrogit_widgetbook/features/recipes/recipe_detail_use_case.dart'
    as _gastrogit_widgetbook_features_recipes_recipe_detail_use_case;
import 'package:gastrogit_widgetbook/features/recipes/recipe_editor_use_case.dart'
    as _gastrogit_widgetbook_features_recipes_recipe_editor_use_case;
import 'package:gastrogit_widgetbook/features/recipes/recipe_history_graph_use_case.dart'
    as _gastrogit_widgetbook_features_recipes_recipe_history_graph_use_case;
import 'package:gastrogit_widgetbook/features/recipes/variants_sheets_use_case.dart'
    as _gastrogit_widgetbook_features_recipes_variants_sheets_use_case;
import 'package:gastrogit_widgetbook/features/settings/delete_account_use_case.dart'
    as _gastrogit_widgetbook_features_settings_delete_account_use_case;
import 'package:gastrogit_widgetbook/features/settings/settings_use_case.dart'
    as _gastrogit_widgetbook_features_settings_settings_use_case;
import 'package:gastrogit_widgetbook/foundations/avatar_use_case.dart'
    as _gastrogit_widgetbook_foundations_avatar_use_case;
import 'package:gastrogit_widgetbook/foundations/button_use_case.dart'
    as _gastrogit_widgetbook_foundations_button_use_case;
import 'package:gastrogit_widgetbook/foundations/card_use_case.dart'
    as _gastrogit_widgetbook_foundations_card_use_case;
import 'package:gastrogit_widgetbook/foundations/chip_use_case.dart'
    as _gastrogit_widgetbook_foundations_chip_use_case;
import 'package:gastrogit_widgetbook/foundations/feedback_use_case.dart'
    as _gastrogit_widgetbook_foundations_feedback_use_case;
import 'package:gastrogit_widgetbook/foundations/icon_button_use_case.dart'
    as _gastrogit_widgetbook_foundations_icon_button_use_case;
import 'package:gastrogit_widgetbook/foundations/illustration_use_case.dart'
    as _gastrogit_widgetbook_foundations_illustration_use_case;
import 'package:gastrogit_widgetbook/foundations/overlays_use_case.dart'
    as _gastrogit_widgetbook_foundations_overlays_use_case;
import 'package:gastrogit_widgetbook/foundations/search_field_use_case.dart'
    as _gastrogit_widgetbook_foundations_search_field_use_case;
import 'package:gastrogit_widgetbook/foundations/text_field_use_case.dart'
    as _gastrogit_widgetbook_foundations_text_field_use_case;
import 'package:gastrogit_widgetbook/layout/adaptive_scaffold_use_case.dart'
    as _gastrogit_widgetbook_layout_adaptive_scaffold_use_case;
import 'package:gastrogit_widgetbook/layout/two_pane_layout_use_case.dart'
    as _gastrogit_widgetbook_layout_two_pane_layout_use_case;
import 'package:gastrogit_widgetbook/states/states_use_case.dart'
    as _gastrogit_widgetbook_states_states_use_case;
import 'package:gastrogit_widgetbook/tokens/color_palette_use_case.dart'
    as _gastrogit_widgetbook_tokens_color_palette_use_case;
import 'package:gastrogit_widgetbook/tokens/elevation_use_case.dart'
    as _gastrogit_widgetbook_tokens_elevation_use_case;
import 'package:gastrogit_widgetbook/tokens/lane_colors_use_case.dart'
    as _gastrogit_widgetbook_tokens_lane_colors_use_case;
import 'package:gastrogit_widgetbook/tokens/motion_use_case.dart'
    as _gastrogit_widgetbook_tokens_motion_use_case;
import 'package:gastrogit_widgetbook/tokens/spacing_radius_use_case.dart'
    as _gastrogit_widgetbook_tokens_spacing_radius_use_case;
import 'package:gastrogit_widgetbook/tokens/typography_use_case.dart'
    as _gastrogit_widgetbook_tokens_typography_use_case;
import 'package:widgetbook/widgetbook.dart' as _widgetbook;

final directories = <_widgetbook.WidgetbookNode>[
  _widgetbook.WidgetbookCategory(
    name: 'Domain',
    children: [
      _widgetbook.WidgetbookComponent(
        name: 'BranchPill',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'BranchPill',
            builder:
                _gastrogit_widgetbook_domain_domain_use_cases.branchPillUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'CarbonaraCompositeView',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Carbonara',
            builder: _gastrogit_widgetbook_domain_domain_use_cases
                .carbonaraShowcaseUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'ChefChip',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'ChefChip',
            builder:
                _gastrogit_widgetbook_domain_domain_use_cases.chefChipUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'CommitHash',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'CommitHash',
            builder:
                _gastrogit_widgetbook_domain_domain_use_cases.commitHashUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'IngredientRow',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'IngredientRow',
            builder: _gastrogit_widgetbook_domain_domain_use_cases
                .ingredientRowUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'QuantityChip',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'QuantityChip',
            builder: _gastrogit_widgetbook_domain_domain_use_cases
                .quantityChipUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'RecipeAddress',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'RecipeAddress',
            builder: _gastrogit_widgetbook_domain_domain_use_cases
                .recipeAddressUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'StepCard',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'StepCard',
            builder:
                _gastrogit_widgetbook_domain_domain_use_cases.stepCardUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'VisibilityBadge',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'VisibilityBadge',
            builder: _gastrogit_widgetbook_domain_domain_use_cases
                .visibilityBadgeUseCase,
          ),
        ],
      ),
    ],
  ),
  _widgetbook.WidgetbookCategory(
    name: 'Features',
    children: [
      _widgetbook.WidgetbookFolder(
        name: 'Auth',
        children: [
          _widgetbook.WidgetbookComponent(
            name: 'SignInScreen',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'SignInScreen',
                builder: _gastrogit_widgetbook_features_auth_sign_in_use_case
                    .signInUseCase,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'SignUpScreen',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'SignUpScreen',
                builder: _gastrogit_widgetbook_features_auth_sign_up_use_case
                    .signUpUseCase,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'WelcomeScreen',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'WelcomeScreen',
                builder: _gastrogit_widgetbook_features_auth_welcome_use_case
                    .welcomeUseCase,
              ),
            ],
          ),
        ],
      ),
      _widgetbook.WidgetbookFolder(
        name: 'Explore',
        children: [
          _widgetbook.WidgetbookComponent(
            name: 'ExploreScreen',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'ExploreScreen',
                builder:
                    _gastrogit_widgetbook_features_explore_explore_and_recipe_card_use_case
                        .exploreScreenUseCase,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'RecipeCard',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'RecipeCard',
                builder:
                    _gastrogit_widgetbook_features_explore_explore_and_recipe_card_use_case
                        .recipeCardUseCase,
              ),
            ],
          ),
        ],
      ),
      _widgetbook.WidgetbookFolder(
        name: 'Recipes',
        children: [
          _widgetbook.WidgetbookComponent(
            name: 'CommitDetailScreen',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'CommitDetailScreen',
                builder:
                    _gastrogit_widgetbook_features_recipes_recipe_detail_use_case
                        .commitDetailScreenUseCase,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'CreateVariantSheet',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'CreateVariantSheet',
                builder:
                    _gastrogit_widgetbook_features_recipes_variants_sheets_use_case
                        .createVariantSheetUseCase,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'CulinaryVisualDiffCard',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'CulinaryVisualDiffCard',
                builder:
                    _gastrogit_widgetbook_features_recipes_culinary_visual_diff_card_use_case
                        .culinaryVisualDiffCardUseCase,
              ),
            ],
          ),
          _widgetbook.WidgetbookFolder(
            name: 'Editor',
            children: [
              _widgetbook.WidgetbookComponent(
                name: 'NonFastForwardRecoverySheet',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Non-Fast-Forward Conflict Recovery',
                    builder:
                        _gastrogit_widgetbook_features_recipes_recipe_editor_use_case
                            .nonFastForwardRecoverySheetUseCase,
                  ),
                ],
              ),
              _widgetbook.WidgetbookComponent(
                name: 'RecipeEditorScreen',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Create Recipe Mode',
                    builder:
                        _gastrogit_widgetbook_features_recipes_recipe_editor_use_case
                            .recipeEditorCreateUseCase,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Edit Iteration Mode',
                    builder:
                        _gastrogit_widgetbook_features_recipes_recipe_editor_use_case
                            .recipeEditorEditUseCase,
                  ),
                ],
              ),
            ],
          ),
          _widgetbook.WidgetbookFolder(
            name: 'History',
            children: [
              _widgetbook.WidgetbookComponent(
                name: 'RecipeHistoryScreen',
                useCases: [
                  _widgetbook.WidgetbookUseCase(
                    name: 'Carbonara 3-Branch DAG',
                    builder:
                        _gastrogit_widgetbook_features_recipes_recipe_history_graph_use_case
                            .recipeHistoryCarbonaraUseCase,
                  ),
                  _widgetbook.WidgetbookUseCase(
                    name: 'Diamond Merge DAG',
                    builder:
                        _gastrogit_widgetbook_features_recipes_recipe_history_graph_use_case
                            .recipeHistoryDiamondMergeUseCase,
                  ),
                ],
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'MyRecipesScreen',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'MyRecipesScreen',
                builder:
                    _gastrogit_widgetbook_features_explore_explore_and_recipe_card_use_case
                        .myRecipesScreenUseCase,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'RecipeDetailScreen',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'RecipeDetailScreen',
                builder:
                    _gastrogit_widgetbook_features_recipes_recipe_detail_use_case
                        .recipeDetailScreenUseCase,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'VariantSwitcherSheet',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'VariantSwitcherSheet - Guest',
                builder:
                    _gastrogit_widgetbook_features_recipes_variants_sheets_use_case
                        .variantSwitcherSheetGuestUseCase,
              ),
              _widgetbook.WidgetbookUseCase(
                name: 'VariantSwitcherSheet - Owner',
                builder:
                    _gastrogit_widgetbook_features_recipes_variants_sheets_use_case
                        .variantSwitcherSheetOwnerUseCase,
              ),
            ],
          ),
        ],
      ),
      _widgetbook.WidgetbookFolder(
        name: 'Settings',
        children: [
          _widgetbook.WidgetbookComponent(
            name: 'DeleteAccountScreen',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'DeleteAccountScreen',
                builder:
                    _gastrogit_widgetbook_features_settings_delete_account_use_case
                        .deleteAccountUseCase,
              ),
            ],
          ),
          _widgetbook.WidgetbookComponent(
            name: 'SettingsScreen',
            useCases: [
              _widgetbook.WidgetbookUseCase(
                name: 'SettingsScreen',
                builder:
                    _gastrogit_widgetbook_features_settings_settings_use_case
                        .settingsUseCase,
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  _widgetbook.WidgetbookCategory(
    name: 'Foundations',
    children: [
      _widgetbook.WidgetbookComponent(
        name: 'Dialog',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Dialog & BottomSheet',
            builder: _gastrogit_widgetbook_foundations_overlays_use_case
                .overlaysUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgAvatar',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Avatar',
            builder:
                _gastrogit_widgetbook_foundations_avatar_use_case.avatarUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgBanner',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Banner & Snackbar',
            builder: _gastrogit_widgetbook_foundations_feedback_use_case
                .feedbackUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgButton',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Button',
            builder:
                _gastrogit_widgetbook_foundations_button_use_case.buttonUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgCard',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Card',
            builder:
                _gastrogit_widgetbook_foundations_card_use_case.cardUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgChip',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Chip',
            builder:
                _gastrogit_widgetbook_foundations_chip_use_case.chipUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgIconButton',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Icon Button',
            builder: _gastrogit_widgetbook_foundations_icon_button_use_case
                .iconButtonUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgIllustration',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Illustrations',
            builder: _gastrogit_widgetbook_foundations_illustration_use_case
                .illustrationUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgSearchField',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Search Field',
            builder: _gastrogit_widgetbook_foundations_search_field_use_case
                .searchFieldUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgTextField',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Text Field',
            builder: _gastrogit_widgetbook_foundations_text_field_use_case
                .textFieldUseCase,
          ),
        ],
      ),
    ],
  ),
  _widgetbook.WidgetbookCategory(
    name: 'Layout',
    children: [
      _widgetbook.WidgetbookComponent(
        name: 'AdaptiveScaffold',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'AdaptiveScaffold',
            builder: _gastrogit_widgetbook_layout_adaptive_scaffold_use_case
                .adaptiveScaffoldUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'TwoPaneLayout',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'TwoPaneLayout',
            builder: _gastrogit_widgetbook_layout_two_pane_layout_use_case
                .twoPaneLayoutUseCase,
          ),
        ],
      ),
    ],
  ),
  _widgetbook.WidgetbookCategory(
    name: 'States',
    children: [
      _widgetbook.WidgetbookComponent(
        name: 'GgEmptyState',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Empty State',
            builder:
                _gastrogit_widgetbook_states_states_use_case.emptyStateUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgErrorState',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Error State',
            builder:
                _gastrogit_widgetbook_states_states_use_case.errorStateUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgLoadingIndicator',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Loading Indicator',
            builder: _gastrogit_widgetbook_states_states_use_case
                .loadingIndicatorUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'GgSkeleton',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Skeletons',
            builder:
                _gastrogit_widgetbook_states_states_use_case.skeletonUseCase,
          ),
        ],
      ),
    ],
  ),
  _widgetbook.WidgetbookCategory(
    name: 'Tokens',
    children: [
      _widgetbook.WidgetbookComponent(
        name: 'ColorPaletteView',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Color Palette',
            builder: _gastrogit_widgetbook_tokens_color_palette_use_case
                .colorPaletteUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'ElevationView',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Elevation Levels',
            builder: _gastrogit_widgetbook_tokens_elevation_use_case
                .elevationUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'LaneColorsView',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Lane Colors',
            builder: _gastrogit_widgetbook_tokens_lane_colors_use_case
                .laneColorsUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'MotionView',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Motion & Durations',
            builder: _gastrogit_widgetbook_tokens_motion_use_case.motionUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'SpacingRadiusView',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Spacing & Radius',
            builder: _gastrogit_widgetbook_tokens_spacing_radius_use_case
                .spacingRadiusUseCase,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'TypographyView',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'Typography Scale',
            builder: _gastrogit_widgetbook_tokens_typography_use_case
                .typographyUseCase,
          ),
        ],
      ),
    ],
  ),
];
