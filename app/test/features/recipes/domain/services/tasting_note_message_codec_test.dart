import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/recipes/domain/services/tasting_note_message_codec.dart';

void main() {
  group('TastingNoteMessageCodec (ADR-019 §3)', () {
    test('round-trip encode and parse with both whatChanged and tastingNote', () {
      const whatChanged = 'Increase Guanciale to 150g and use 4 yolks';
      const tastingNote =
          'Whole egg made the sauce too set last time; 4 yolks gave a glossier emulsion';

      final encoded = TastingNoteMessageCodec.encode(
        whatChanged: whatChanged,
        tastingNote: tastingNote,
      );

      expect(
        encoded,
        equals(
          'Increase Guanciale to 150g and use 4 yolks — Why: Whole egg made the sauce too set last time; 4 yolks gave a glossier emulsion',
        ),
      );

      final parsed = TastingNoteMessageCodec.parse(encoded);
      expect(parsed.headline, equals(whatChanged));
      expect(parsed.tastingNote, equals(tastingNote));
    });

    test('encode without tastingNote produces plain headline', () {
      final encoded = TastingNoteMessageCodec.encode(
        whatChanged: 'Traditional Roman Carbonara',
      );
      expect(encoded, equals('Traditional Roman Carbonara'));

      final parsed = TastingNoteMessageCodec.parse(encoded);
      expect(parsed.headline, equals('Traditional Roman Carbonara'));
      expect(parsed.tastingNote, isNull);
    });

    test(
      'parsing legacy seed message returns headline and null tastingNote',
      () {
        const seedMessage = 'Initial recipe: traditional Roman Carbonara';
        final parsed = TastingNoteMessageCodec.parse(seedMessage);
        expect(parsed.headline, equals(seedMessage));
        expect(parsed.tastingNote, isNull);
      },
    );

    test('collapses internal whitespace during encode', () {
      final encoded = TastingNoteMessageCodec.encode(
        whatChanged: '  Too    many   spaces  here  ',
        tastingNote: '  And    here   too  ',
      );
      expect(encoded, equals('Too many spaces here — Why: And here too'));
    });

    test('throws FormatException if whatChanged is empty', () {
      expect(
        () => TastingNoteMessageCodec.encode(whatChanged: '   '),
        throwsFormatException,
      );
    });

    test('throws FormatException if encoded length exceeds 500 characters', () {
      final longNote = 'a' * 495;
      expect(
        () => TastingNoteMessageCodec.encode(
          whatChanged: 'Headline',
          tastingNote: longNote,
        ),
        throwsFormatException,
      );
    });

    test('remainingCharacters calculates capacity accurately', () {
      expect(
        TastingNoteMessageCodec.remainingCharacters(whatChanged: 'Hello'),
        equals(495),
      );

      // 'Hello' (5) + ' — Why: ' (8) + 'World' (5) = 18 -> 500 - 18 = 482
      expect(
        TastingNoteMessageCodec.remainingCharacters(
          whatChanged: 'Hello',
          tastingNote: 'World',
        ),
        equals(482),
      );
    });
  });
}
