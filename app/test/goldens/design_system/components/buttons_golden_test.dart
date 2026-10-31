@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/buttons/gg_icon_button.dart';
import '../../../helpers/golden_scenarios.dart';

void main() {
  group('Buttons Golden Tests', () {
    gastroGoldenGroup(
      'GgButton Variants',
      [
        GoldenScenario(
          name: 'Button Variants Grid',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final variant in GgButtonVariant.values) ...[
                  Text(
                    variant.name.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      GgButton(
                        label: 'Enabled M',
                        variant: variant,
                        size: GgButtonSize.m,
                        onPressed: () {},
                      ),
                      GgButton(
                        label: 'Disabled',
                        variant: variant,
                        size: GgButtonSize.m,
                        onPressed: null,
                      ),
                      GgButton(
                        label: 'Loading',
                        variant: variant,
                        size: GgButtonSize.m,
                        isLoading: true,
                        onPressed: () {},
                      ),
                      GgButton(
                        label: 'Large L',
                        variant: variant,
                        size: GgButtonSize.l,
                        icon: const Icon(Icons.check, size: 20),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
        ),
        GoldenScenario(
          name: 'IconButton Variants',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final variant in GgIconButtonVariant.values) ...[
                  GgIconButton(
                    icon: const Icon(Icons.favorite),
                    semanticLabel: '${variant.name} enabled',
                    variant: variant,
                    onPressed: () {},
                  ),
                  GgIconButton(
                    icon: const Icon(Icons.favorite),
                    semanticLabel: '${variant.name} disabled',
                    variant: variant,
                    onPressed: null,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
      fileName: 'buttons_sheet',
      maxWidth: 400,
    );
  });
}
