/// Compares semantic version strings (`major.minor.patch`) safely.
abstract final class SemverComparator {
  /// Returns `true` if [current] is strictly lower than [minimum].
  ///
  /// Strips an optional leading `v`/`V`, build metadata (`+...`), and
  /// pre-release suffix (`-...`). Returns `false` if either version string is
  /// malformed (fail-safe so offline/unknown versions are never locked out).
  static bool isLowerThan(String current, String minimum) {
    final currentParts = _parse(current);
    final minimumParts = _parse(minimum);
    if (currentParts == null || minimumParts == null) {
      return false;
    }

    for (var i = 0; i < 3; i++) {
      if (currentParts[i] < minimumParts[i]) return true;
      if (currentParts[i] > minimumParts[i]) return false;
    }
    return false;
  }

  /// Strips optional `v` prefix and `+build` metadata, returning normalized `major.minor.patch`.
  static String normalize(String version) {
    var trimmed = version.trim();
    if (trimmed.startsWith('v') || trimmed.startsWith('V')) {
      trimmed = trimmed.substring(1);
    }
    final plusIndex = trimmed.indexOf('+');
    if (plusIndex != -1) {
      trimmed = trimmed.substring(0, plusIndex);
    }
    final dashIndex = trimmed.indexOf('-');
    if (dashIndex != -1) {
      trimmed = trimmed.substring(0, dashIndex);
    }
    return trimmed;
  }

  static List<int>? _parse(String version) {
    final normalized = normalize(version);
    if (normalized.isEmpty) return null;

    final segments = normalized.split('.');
    if (segments.length != 3) return null;

    final parsed = <int>[];
    for (final segment in segments) {
      if (segment.isEmpty) return null;
      final value = int.tryParse(segment);
      if (value == null || value < 0) return null;
      parsed.add(value);
    }
    return parsed;
  }
}
