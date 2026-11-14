import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations_en.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations_es.dart';
import 'package:gastrogit/design_system/domain/formatters/branch_label_formatter.dart';

void main() {
  group('BranchLabelFormatter', () {
    final l10nEn = AppLocalizationsEn();
    final l10nEs = AppLocalizationsEs();

    test('returns localized Original label for main or isDefault branch', () {
      expect(BranchLabelFormatter.displayName('main', l10nEn), 'Original');
      expect(
        BranchLabelFormatter.displayName('trunk', l10nEs, isDefault: true),
        'Original',
      );
    });

    test('returns localized preset labels for known preset slugs', () {
      expect(
        BranchLabelFormatter.displayName('exp/spicier', l10nEn),
        '🌶 Spicier',
      );
      expect(
        BranchLabelFormatter.displayName('exp/spicier', l10nEs),
        '🌶 Más picante',
      );
      expect(
        BranchLabelFormatter.displayName('exp/plant-based', l10nEs),
        '🌱 Basada en plantas',
      );
    });

    test('humanizes custom branch slugs by stripping technical prefixes', () {
      expect(
        BranchLabelFormatter.displayName('exp/sin-lactosa', l10nEs),
        'Sin lactosa',
      );
      expect(
        BranchLabelFormatter.displayName('feat/more_black-pepper', l10nEn),
        'More black pepper',
      );
    });

    test('falls back to raw branchName when stripped slug is empty', () {
      expect(BranchLabelFormatter.displayName('exp/', l10nEn), 'exp/');
      expect(BranchLabelFormatter.displayName('---', l10nEn), '---');
    });
  });
}
