// dart format width=80
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering

// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AppGenerator
// **************************************************************************

// ignore_for_file: no_leading_underscores_for_library_prefixes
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
