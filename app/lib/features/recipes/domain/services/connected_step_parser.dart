import 'package:flutter/foundation.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';

/// Sealed token hierarchy produced by [ConnectedStepParser] (ADR-019 §4).
@immutable
sealed class StepToken {
  const StepToken();
}

/// Normal text segment.
@immutable
final class TextToken extends StepToken {
  const TextToken(this.text);

  final String text;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TextToken &&
          runtimeType == other.runtimeType &&
          text == other.text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => 'TextToken($text)';
}

/// Inline ingredient mention token matching `@<slug>`.
@immutable
final class IngredientMentionToken extends StepToken {
  const IngredientMentionToken({
    required this.rawToken,
    required this.slug,
    this.resolvedIngredient,
  });

  final String rawToken;
  final String slug;
  final IngredientView? resolvedIngredient;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IngredientMentionToken &&
          runtimeType == other.runtimeType &&
          rawToken == other.rawToken &&
          slug == other.slug &&
          resolvedIngredient == other.resolvedIngredient;

  @override
  int get hashCode => Object.hash(rawToken, slug, resolvedIngredient);

  @override
  String toString() =>
      'IngredientMentionToken(raw: $rawToken, slug: $slug, resolved: $resolvedIngredient)';
}

/// Inline timer duration token matching `[10 min]` etc.
@immutable
final class TimerToken extends StepToken {
  const TimerToken({required this.rawToken, required this.durationSeconds});

  final String rawToken;
  final int durationSeconds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimerToken &&
          runtimeType == other.runtimeType &&
          rawToken == other.rawToken &&
          durationSeconds == other.durationSeconds;

  @override
  int get hashCode => Object.hash(rawToken, durationSeconds);

  @override
  String toString() =>
      'TimerToken(raw: $rawToken, durationSeconds: $durationSeconds)';
}

/// Inline temperature token matching `180°C`, `350°F` etc.
@immutable
final class TemperatureToken extends StepToken {
  const TemperatureToken({required this.rawToken, required this.temperature});

  final String rawToken;
  final TemperatureView temperature;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TemperatureToken &&
          runtimeType == other.runtimeType &&
          rawToken == other.rawToken &&
          temperature == other.temperature;

  @override
  int get hashCode => Object.hash(rawToken, temperature);

  @override
  String toString() =>
      'TemperatureToken(raw: $rawToken, temperature: $temperature)';
}

/// Pure domain parser for Connected Step Blocks (ADR-019 §4).
abstract final class ConnectedStepParser {
  static final RegExp _mentionRegex = RegExp(
    r'@([a-z0-9]+(?:-[a-z0-9]+)*)',
    caseSensitive: false,
  );

  static final RegExp _timerRegex = RegExp(
    r'\[\s*(?:(\d+)\s*h(?:ours?|r)?)?\s*(?:(\d+)\s*m(?:in(?:ute)?s?)?)?\s*(?:(\d+)\s*s(?:ec(?:ond)?s?)?)?\s*\]',
    caseSensitive: false,
  );

  static final RegExp _tempRegex = RegExp(r'(-?\d+)\s*°\s*([CFcf])\b');

  /// Parses a step [instruction] into an ordered list of [StepToken]s.
  static List<StepToken> parseInstruction(
    String instruction, {
    List<IngredientView> ingredients = const [],
  }) {
    if (instruction.isEmpty) return const [];

    final ingredientMap = {
      for (final ing in ingredients) ing.slug.toLowerCase(): ing,
    };

    // Find all matches with their start/end indices
    final matchSpans = <_TokenSpan>[];

    for (final m in _mentionRegex.allMatches(instruction)) {
      final raw = m.group(0)!;
      final slug = m.group(1)!.toLowerCase();
      final resolved = ingredientMap[slug];
      matchSpans.add(
        _TokenSpan(
          start: m.start,
          end: m.end,
          token: IngredientMentionToken(
            rawToken: raw,
            slug: slug,
            resolvedIngredient: resolved,
          ),
        ),
      );
    }

    for (final m in _timerRegex.allMatches(instruction)) {
      final hStr = m.group(1);
      final mStr = m.group(2);
      final sStr = m.group(3);
      if (hStr == null && mStr == null && sStr == null) continue;
      final h = int.tryParse(hStr ?? '0') ?? 0;
      final min = int.tryParse(mStr ?? '0') ?? 0;
      final s = int.tryParse(sStr ?? '0') ?? 0;
      final totalSeconds = h * 3600 + min * 60 + s;
      if (totalSeconds > 0) {
        matchSpans.add(
          _TokenSpan(
            start: m.start,
            end: m.end,
            token: TimerToken(
              rawToken: m.group(0)!,
              durationSeconds: totalSeconds,
            ),
          ),
        );
      }
    }

    for (final m in _tempRegex.allMatches(instruction)) {
      final deg = int.tryParse(m.group(1)!);
      final unitChar = m.group(2)!.toLowerCase();
      if (deg == null) continue;

      if (unitChar == 'c' && deg >= -50 && deg <= 500) {
        matchSpans.add(
          _TokenSpan(
            start: m.start,
            end: m.end,
            token: TemperatureToken(
              rawToken: m.group(0)!,
              temperature: TemperatureView(
                degrees: deg,
                unit: TemperatureUnitView.c,
              ),
            ),
          ),
        );
      } else if (unitChar == 'f' && deg >= -58 && deg <= 932) {
        matchSpans.add(
          _TokenSpan(
            start: m.start,
            end: m.end,
            token: TemperatureToken(
              rawToken: m.group(0)!,
              temperature: TemperatureView(
                degrees: deg,
                unit: TemperatureUnitView.f,
              ),
            ),
          ),
        );
      }
    }

    // Sort by start position
    matchSpans.sort((a, b) => a.start.compareTo(b.start));

    // Resolve non-overlapping spans and insert TextTokens
    final tokens = <StepToken>[];
    var cursor = 0;

    for (final span in matchSpans) {
      if (span.start < cursor) {
        // Overlap detected; skip overlapping match
        continue;
      }
      if (span.start > cursor) {
        tokens.add(TextToken(instruction.substring(cursor, span.start)));
      }
      tokens.add(span.token);
      cursor = span.end;
    }

    if (cursor < instruction.length) {
      tokens.add(TextToken(instruction.substring(cursor)));
    }

    return tokens;
  }

  /// Extracts all `@<slug>` mentions from the provided [steps].
  static Set<String> extractMentionedSlugs(Iterable<StepView> steps) {
    final slugs = <String>{};
    for (final step in steps) {
      for (final m in _mentionRegex.allMatches(step.instruction)) {
        slugs.add(m.group(1)!.toLowerCase());
      }
    }
    return slugs;
  }

  /// Identifies ingredients not mentioned in any step's `@<slug>` tokens
  /// (with fallback to case-insensitive name match).
  static List<IngredientView> findUnusedIngredients(
    List<IngredientView> ingredients,
    List<StepView> steps,
  ) {
    final mentionedSlugs = extractMentionedSlugs(steps);
    final unused = <IngredientView>[];

    for (final ing in ingredients) {
      final slugMatch = mentionedSlugs.contains(ing.slug.toLowerCase());
      if (slugMatch) continue;

      // Fallback: check case-insensitive name match in step instructions
      final nameLower = ing.name.toLowerCase();
      final hasNameMatch = steps.any(
        (s) => s.instruction.toLowerCase().contains(nameLower),
      );

      if (!hasNameMatch) {
        unused.add(ing);
      }
    }

    return unused;
  }

  /// Infers the first duration in seconds from [instruction], or `null` if none.
  static int? inferDurationSeconds(String instruction) {
    final tokens = parseInstruction(instruction);
    for (final token in tokens) {
      if (token is TimerToken) {
        return token.durationSeconds;
      }
    }
    return null;
  }

  /// Infers the first temperature from [instruction], or `null` if none.
  static TemperatureView? inferTemperature(String instruction) {
    final tokens = parseInstruction(instruction);
    for (final token in tokens) {
      if (token is TemperatureToken) {
        return token.temperature;
      }
    }
    return null;
  }
}

class _TokenSpan {
  const _TokenSpan({
    required this.start,
    required this.end,
    required this.token,
  });

  final int start;
  final int end;
  final StepToken token;
}
