@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/feedback/gg_banner.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import '../../../helpers/golden_scenarios.dart';

void main() {
  group('Feedback & Overlays Golden Tests', () {
    gastroGoldenGroup(
      'Feedback and Dialog Variants',
      [
        GoldenScenario(
          name: 'Banner Tones',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final tone in GgTone.values) ...[
                GgBanner(
                  message:
                      '${tone.name.toUpperCase()} notification message banner',
                  tone: tone,
                  onDismiss: () {},
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        GoldenScenario(
          name: 'Dialog Layout',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Discard Recipe Changes?',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'You have unsaved changes in step 3 (baking temperature). Discarding will revert to HEAD.',
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          GgButton(
                            label: 'Cancel',
                            variant: GgButtonVariant.ghost,
                            onPressed: () {},
                          ),
                          const SizedBox(width: 8),
                          GgButton(
                            label: 'Discard',
                            variant: GgButtonVariant.destructive,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      fileName: 'feedback_overlays_sheet',
      maxWidth: 400,
    );
  });
}
