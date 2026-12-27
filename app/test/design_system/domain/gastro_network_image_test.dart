import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/gastro_network_image.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('GastroNetworkImage', () {
    testWidgets('renders placeholder without throwing when media.url is null', (
      tester,
    ) async {
      const media = MediaRefView(mediaId: 'm-deleted');

      await tester.pumpGastro(
        const Center(
          child: SizedBox(
            width: 240,
            height: 160,
            child: GastroNetworkImage(media: media),
          ),
        ),
      );

      expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
      expect(find.text('Photo unavailable'), findsOneWidget);
      expect(find.byType(CachedNetworkImage), findsNothing);
    });

    testWidgets(
      'renders compact icon-only placeholder without overflow in small box',
      (tester) async {
        const media = MediaRefView(mediaId: 'm-small');

        await tester.pumpGastro(
          const Center(
            child: SizedBox(
              width: 48,
              height: 48,
              child: GastroNetworkImage(media: media),
            ),
          ),
        );

        expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
        expect(find.text('Photo unavailable'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('applies Semantics label from altText', (tester) async {
      const media = MediaRefView(
        mediaId: 'm-alt',
        altText: 'Crispy golden sourdough loaf',
      );

      await tester.pumpGastro(
        const Center(
          child: SizedBox(
            width: 240,
            height: 160,
            child: GastroNetworkImage(media: media),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(GastroNetworkImage)),
        matchesSemantics(label: 'Crispy golden sourdough loaf', isImage: true),
      );
    });

    testWidgets('fires onTap when tapped and marks button semantics', (
      tester,
    ) async {
      var tapped = false;
      const media = MediaRefView(mediaId: 'm-tap', altText: 'Plated carbonara');

      await tester.pumpGastro(
        Center(
          child: SizedBox(
            width: 240,
            height: 160,
            child: GastroNetworkImage(media: media, onTap: () => tapped = true),
          ),
        ),
      );

      await tester.tap(find.byType(GastroNetworkImage));
      await tester.pump();

      expect(tapped, isTrue);
      expect(
        tester.getSemantics(find.byType(GastroNetworkImage)),
        matchesSemantics(
          label: 'Plated carbonara',
          isImage: true,
          isButton: true,
          hasTapAction: true,
        ),
      );
    });

    testWidgets(
      'uses CachedNetworkImage keyed by mediaId when url is non-null on mobile',
      (tester) async {
        const media = MediaRefView(
          mediaId: 'media-123',
          url: 'https://cdn.example.com/signed.webp',
          altText: 'Pasta dish',
        );

        await tester.pumpGastro(
          const Center(
            child: SizedBox(
              width: 240,
              height: 160,
              child: GastroNetworkImage(media: media),
            ),
          ),
          disableAnimations: true,
          settle: false,
        );

        final cachedImage = tester.widget<CachedNetworkImage>(
          find.byType(CachedNetworkImage),
        );
        expect(cachedImage.imageUrl, 'https://cdn.example.com/signed.webp');
        expect(cachedImage.cacheKey, 'media-123');
      },
    );

    testWidgets(
      'uses fallback View photo label when tappable and altText is empty',
      (tester) async {
        var tapped = false;
        const media = MediaRefView(
          mediaId: 'm-tap-no-alt',
          url: 'https://cdn.example.com/no-alt.webp',
          altText: '   ',
        );

        await tester.pumpGastro(
          Center(
            child: SizedBox(
              width: 240,
              height: 160,
              child: GastroNetworkImage(
                media: media,
                onTap: () => tapped = true,
              ),
            ),
          ),
          disableAnimations: true,
          settle: false,
        );

        expect(
          tester.getSemantics(find.byType(GastroNetworkImage)),
          matchesSemantics(
            label: 'View photo',
            isImage: true,
            isButton: true,
            hasTapAction: true,
          ),
        );

        await tester.tap(find.byType(GastroNetworkImage));
        await tester.pump();
        expect(tapped, isTrue);
      },
    );
  });
}
