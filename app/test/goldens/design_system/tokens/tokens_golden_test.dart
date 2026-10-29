@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import '../../../helpers/golden_scenarios.dart';
import 'token_sheets.dart';

void main() {
  group('Design Tokens Golden Tests', () {
    gastroGoldenGroup(
      'Color Palette Sheet',
      [
        const GoldenScenario(
          name: 'Palette',
          child: ColorPaletteSheet(),
        ),
      ],
      fileName: 'palette_sheet',
      maxWidth: 400,
    );

    gastroGoldenGroup(
      'Typography Scale Sheet',
      [
        const GoldenScenario(
          name: 'Typography',
          child: TypographySheet(),
        ),
      ],
      fileName: 'typography_sheet',
      maxWidth: 400,
    );

    gastroGoldenGroup(
      'Spacing and Radius Sheet',
      [
        const GoldenScenario(
          name: 'Spacing and Radius',
          child: SpacingRadiusSheet(),
        ),
      ],
      fileName: 'spacing_radius_sheet',
      maxWidth: 400,
    );

    gastroGoldenGroup(
      'Elevation Sheet',
      [
        const GoldenScenario(
          name: 'Elevation',
          child: ElevationSheet(),
        ),
      ],
      fileName: 'elevation_sheet',
      maxWidth: 400,
    );

    gastroGoldenGroup(
      'Branch Lane Colors Sheet',
      [
        const GoldenScenario(
          name: 'Lane Colors',
          child: BranchLaneColorsSheet(),
        ),
      ],
      fileName: 'lane_colors_sheet',
      maxWidth: 400,
    );
  });
}
