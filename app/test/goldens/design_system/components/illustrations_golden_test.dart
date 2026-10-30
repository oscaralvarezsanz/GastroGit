@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/illustrations/gg_illustration.dart';
import '../../../helpers/golden_scenarios.dart';

void main() {
  group('GgIllustration Golden Tests', () {
    gastroGoldenGroup(
      'GgIllustration Variants',
      [
        GoldenScenario(
          name: 'All Illustrations',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              children: GgIllustrationType.values
                  .map(
                    (type) => SizedBox(
                      width: 100,
                      height: 100,
                      child: GgIllustration(type: type),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ],
      fileName: 'illustrations_sheet',
      maxWidth: 400,
    );
  });
}
