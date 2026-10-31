import 'package:flutter/foundation.dart';

/// Represents a parsed two-prompt commit message (ADR-019 §3).
@immutable
class ParsedCommitMessage {
  const ParsedCommitMessage({required this.headline, this.tastingNote});

  final String headline;
  final String? tastingNote;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParsedCommitMessage &&
          runtimeType == other.runtimeType &&
          headline == other.headline &&
          tastingNote == other.tastingNote;

  @override
  int get hashCode => Object.hash(headline, tastingNote);

  @override
  String toString() =>
      'ParsedCommitMessage(headline: $headline, tastingNote: $tastingNote)';
}

/// Codec for the two-prompt "What changed? — Why: Tasting Note" commit message convention (ADR-011, ADR-019).
abstract final class TastingNoteMessageCodec {
  static const String delimiter = ' — Why: ';
  static const int maxLength = 500;

  /// Splits [rawMessage] into [ParsedCommitMessage.headline] and optional [ParsedCommitMessage.tastingNote].
  static ParsedCommitMessage parse(String rawMessage) {
    final trimmed = rawMessage.trim();
    final delimiterIndex = trimmed.indexOf(delimiter);

    if (delimiterIndex == -1) {
      return ParsedCommitMessage(headline: trimmed, tastingNote: null);
    }

    final headline = trimmed.substring(0, delimiterIndex).trim();
    final note = trimmed.substring(delimiterIndex + delimiter.length).trim();

    return ParsedCommitMessage(
      headline: headline,
      tastingNote: note.isEmpty ? null : note,
    );
  }

  /// Encodes [whatChanged] headline and optional [tastingNote] into a whitespace-normalised commit message.
  ///
  /// Throws [FormatException] if [whatChanged] is empty or if total length exceeds [maxLength].
  static String encode({required String whatChanged, String? tastingNote}) {
    final normChanged = whatChanged.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normChanged.isEmpty) {
      throw const FormatException(
        'Commit headline (what changed) must not be empty',
      );
    }

    final normNote = tastingNote?.replaceAll(RegExp(r'\s+'), ' ').trim();
    final hasNote = normNote != null && normNote.isNotEmpty;

    final encoded = hasNote ? '$normChanged$delimiter$normNote' : normChanged;

    if (encoded.length > maxLength) {
      throw FormatException(
        'Encoded commit message exceeds maximum allowed length of $maxLength characters (current: ${encoded.length})',
      );
    }

    return encoded;
  }

  /// Calculates remaining character capacity out of [maxLength].
  static int remainingCharacters({
    required String whatChanged,
    String? tastingNote,
  }) {
    final normChanged = whatChanged.replaceAll(RegExp(r'\s+'), ' ').trim();
    final normNote = tastingNote?.replaceAll(RegExp(r'\s+'), ' ').trim();
    final hasNote = normNote != null && normNote.isNotEmpty;

    final currentLength = hasNote
        ? normChanged.length + delimiter.length + normNote.length
        : normChanged.length;

    return maxLength - currentLength;
  }
}
