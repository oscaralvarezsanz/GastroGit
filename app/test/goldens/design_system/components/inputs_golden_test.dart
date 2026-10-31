@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/inputs/gg_search_field.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import '../../../helpers/golden_scenarios.dart';

void main() {
  group('Inputs Golden Tests', () {
    gastroGoldenGroup(
      'GgTextField and GgSearchField Variants',
      [
        GoldenScenario(
          name: 'TextField States',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const GgTextField(
                  label: 'Empty Field',
                  hint: 'Enter your name...',
                ),
                const SizedBox(height: 16),
                GgTextField(
                  label: 'Filled Field',
                  controller: TextEditingController(text: 'Pasta Carbonara'),
                ),
                const SizedBox(height: 16),
                GgTextField(
                  label: 'Error State',
                  controller: TextEditingController(text: 'invalid_email'),
                  errorText: 'Please enter a valid email address.',
                ),
                const SizedBox(height: 16),
                GgTextField(
                  label: 'Password Field',
                  controller: TextEditingController(text: 'secret_recipe_123'),
                  obscure: true,
                ),
                const SizedBox(height: 16),
                GgTextField(
                  label: 'Monospace (Branch)',
                  controller: TextEditingController(
                    text: 'feat/spicy-arrabbiata',
                  ),
                  monospace: true,
                ),
              ],
            ),
          ),
        ),
        GoldenScenario(
          name: 'SearchField States',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const GgSearchField(hint: 'Search recipes, tags, authors...'),
                const SizedBox(height: 16),
                GgSearchField(
                  hint: 'Search...',
                  controller: TextEditingController(text: 'Risotto'),
                ),
              ],
            ),
          ),
        ),
      ],
      fileName: 'inputs_sheet',
      maxWidth: 400,
    );
  });
}
