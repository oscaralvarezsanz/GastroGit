/// Normalisation utilities and generators for ingredient, recipe, and branch slugs (ADR-007, ADR-010, ADR-012).
library;

String _removeDiacriticsAndLigatures(String text) {
  var s = text
      .replaceAll('ß', 'ss')
      .replaceAll('ẞ', 'ss')
      .replaceAll('æ', 'ae')
      .replaceAll('Æ', 'ae')
      .replaceAll('œ', 'oe')
      .replaceAll('Œ', 'oe')
      .replaceAll('ø', 'o')
      .replaceAll('Ø', 'o')
      .replaceAll('ł', 'l')
      .replaceAll('Ł', 'l');

  const withDia =
      'ÀÁÂÃÄÅàáâãäåĀāĂăĄąÇçĆćĈĉĊċČčÐðĎďĐđÈÉÊËèéêëĒēĔĕĖėĘęĚě'
      'ĜĝĞğĠġĢģĤĥĦħÌÍÎÏìíîïĨĩĪīĬĭĮįİıĴĵĶķĸĹĺĻļĽľĿŀÑñŃńŅņŇňŉŊŋ'
      'ÒÓÔÕÖòóôõöŌōŎŏŐőŔŕŖŗŘřŚśŜŝŞşŠšŢţŤťŦŧ'
      'ÙÚÛÜùúûüŨũŪūŬŭŮůŰűŲųŴŵÝýÿŶŷŸŹźŻżŽž';
  const withoutDia =
      'AAAAAAaaaaaaAaAaAaCcCcCcCcCcDdDdDdEEEEeeeeEeEeEeEeEe'
      'GgGgGgGgHhHhIIIIiiiiIiIiIiIiIiJjKkkLlLlLlLlNnNnNnNnnNn'
      'OOOOOoooooOoOoOoRrRrRrSsSsSsSsTtTtTt'
      'UUUUuuuuUuUuUuUuUuUuWwYyyYyYZzZzZz';

  for (var i = 0; i < withDia.length; i++) {
    s = s.replaceAll(withDia[i], withoutDia[i]);
  }

  // Strip any remaining combining diacritical marks (\u0300-\u036F)
  s = s.replaceAll(RegExp(r'[\u0300-\u036f]'), '');
  return s;
}

String _generateSlug(String raw, {required int maxLength}) {
  final stripped = _removeDiacriticsAndLigatures(raw);
  final lower = stripped.toLowerCase();
  final hyphenated = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
  final slug = hyphenated.replaceAll(RegExp(r'^-+|-+$'), '');

  if (slug.isEmpty) {
    throw const FormatException(
      'Slug must contain at least one alphanumeric character',
    );
  }
  if (slug.length > maxLength) {
    throw FormatException('Slug must not exceed $maxLength characters');
  }
  return slug;
}

/// Generates and validates deterministic ingredient slugs (ADR-007).
abstract final class IngredientSlugGenerator {
  static const int maxLength = 100;
  static final RegExp _pattern = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

  /// Derives an ingredient slug from an ingredient display name.
  static String fromName(String name) {
    return _generateSlug(name, maxLength: maxLength);
  }

  /// Verifies if a string is a valid normalised ingredient slug.
  static bool isValid(String slug) {
    return slug.isNotEmpty &&
        slug.length <= maxLength &&
        _pattern.hasMatch(slug);
  }
}

/// Generates and validates deterministic recipe slugs (ADR-010).
abstract final class RecipeSlugGenerator {
  static const int maxLength = 100;
  static final RegExp _pattern = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

  /// Derives a recipe slug from a recipe title.
  static String fromName(String name) {
    return _generateSlug(name, maxLength: maxLength);
  }

  /// Verifies if a string is a valid normalised recipe slug.
  static bool isValid(String slug) {
    return slug.isNotEmpty &&
        slug.length <= maxLength &&
        _pattern.hasMatch(slug);
  }

  /// Formats a recipe slug into a human-friendly fallback title.
  static String toDisplayName(String slug) {
    final words = slug
        .split('-')
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
    if (words.isEmpty) {
      return slug;
    }
    final joined = words.join(' ');
    return '${joined[0].toUpperCase()}${joined.substring(1)}';
  }
}

/// Generates and validates hierarchical branch slugs (ADR-012, ADR-019).
abstract final class BranchSlugGenerator {
  static const int maxLength = 50;
  static final RegExp _pattern = RegExp(
    r'^[a-z0-9]+(-[a-z0-9]+)*(/[a-z0-9]+(-[a-z0-9]+)*)*$',
  );

  /// Derives a valid `<prefix>/<slug>` branch name from an experiment title or preset chip.
  static String fromExperimentTitle(String title, {String prefix = 'exp'}) {
    // Strip leading prefix if user already entered it (e.g. "exp/" or "exp-")
    var cleanTitle = title.trim();
    final pLower = prefix.toLowerCase();
    if (pLower.isNotEmpty) {
      if (cleanTitle.toLowerCase().startsWith('$pLower/')) {
        cleanTitle = cleanTitle.substring(pLower.length + 1);
      } else if (cleanTitle.toLowerCase().startsWith('$pLower-')) {
        cleanTitle = cleanTitle.substring(pLower.length + 1);
      }
    }

    final stripped = _removeDiacriticsAndLigatures(cleanTitle);
    final lower = stripped.toLowerCase();
    final hyphenated = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    var slugPart = hyphenated.replaceAll(RegExp(r'^-+|-+$'), '');

    if (slugPart.isEmpty) {
      slugPart = 'experiment';
    }

    // Must fit within maxLength (50 chars), accounting for prefix + "/"
    final prefixLength = prefix.isNotEmpty ? prefix.length + 1 : 0;
    final maxSlugPartLength = maxLength - prefixLength;
    if (slugPart.length > maxSlugPartLength) {
      slugPart = slugPart
          .substring(0, maxSlugPartLength)
          .replaceAll(RegExp(r'-+$'), '');
    }

    return prefix.isNotEmpty ? '$prefix/$slugPart' : slugPart;
  }

  /// Verifies if [branchName] satisfies ADR-012 naming invariants.
  static bool isValid(String branchName) {
    final normalized = branchName.trim().toLowerCase();
    if (normalized.isEmpty || normalized.length > maxLength) {
      return false;
    }
    if (normalized == 'head') {
      return false;
    }
    return _pattern.hasMatch(normalized);
  }
}
