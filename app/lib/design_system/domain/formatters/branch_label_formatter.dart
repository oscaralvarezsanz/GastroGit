import '../../../core/l10n/gen/app_localizations.dart';

/// Derives localized, human-friendly culinary variant names from Git branch slugs.
abstract final class BranchLabelFormatter {
  static final RegExp _prefixPattern = RegExp(
    r'^(exp|feat|variant|fix|branch)/',
  );
  static final RegExp _separatorPattern = RegExp(r'[-_/]+');

  /// Returns a localized display label for [branchName].
  ///
  /// Default branches (`isDefault == true` or `'main'`) resolve to [AppLocalizations.labelOriginalVariant],
  /// known culinary preset slugs resolve to their localized preset labels, and
  /// custom slugs are humanized while falling back to [branchName] if empty.
  static String displayName(
    String branchName,
    AppLocalizations l10n, {
    bool isDefault = false,
  }) {
    if (isDefault || branchName == 'main') {
      return l10n.labelOriginalVariant;
    }

    switch (branchName) {
      case 'exp/spicier':
        return l10n.presetSpicier;
      case 'exp/plant-based':
        return l10n.presetPlantBased;
      case 'exp/quick-weeknight':
        return l10n.presetQuickWeeknight;
      case 'exp/extra-rich':
        return l10n.presetExtraRich;
      case 'exp/milder':
        return l10n.presetMilder;
    }

    final withoutPrefix = branchName.replaceFirst(_prefixPattern, '');
    final spaced = withoutPrefix.replaceAll(_separatorPattern, ' ').trim();
    if (spaced.isEmpty) {
      return branchName;
    }

    return '${spaced[0].toUpperCase()}${spaced.substring(1)}';
  }
}
