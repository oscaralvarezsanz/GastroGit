@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/containers/gg_avatar.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/containers/gg_chip.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import '../../../helpers/golden_scenarios.dart';

void main() {
  group('Containers Golden Tests', () {
    gastroGoldenGroup(
      'GgCard GgChip and GgAvatar Variants',
      [
        GoldenScenario(
          name: 'Cards and Chips',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                GgCard(
                  child: const Text('Default Flat Card'),
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                const GgCard(
                  selected: true,
                  child: Text('Selected Card (2px Primary Border)'),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tone in GgTone.values) ...[
                      GgChip(
                        label: tone.name,
                        tone: tone,
                        selected: false,
                        icon: Icon(tone.icon),
                      ),
                      GgChip(
                        label: '${tone.name} (sel)',
                        tone: tone,
                        selected: true,
                        icon: Icon(tone.icon),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        GoldenScenario(
          name: 'Avatars Grid',
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: const [
                GgAvatar(name: 'Oscar Álvarez', seed: 'oscar', size: 32),
                GgAvatar(name: 'Julia Child', seed: 'frenchchef', size: 40),
                GgAvatar(name: 'Gordon Ramsay', seed: 'hellskitchen', size: 56),
                GgAvatar(name: 'Massimo Bottura', seed: 'osteria', size: 40),
                GgAvatar(name: 'Ferran Adrià', seed: 'elbulli', size: 40),
                GgAvatar(name: 'Alice Waters', seed: 'chezpanisse', size: 40),
              ],
            ),
          ),
        ),
      ],
      fileName: 'containers_sheet',
      maxWidth: 400,
    );
  });
}
