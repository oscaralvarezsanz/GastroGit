import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/containers/gg_avatar.dart';
import 'package:gastrogit/design_system/tokens/gastro_contrast.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('GgAvatar', () {
    testWidgets(
      'computes initials correctly: Oscar Álvarez -> OÁ and oscar -> O',
      (tester) async {
        await tester.pumpGastro(
          const Column(
            children: [
              GgAvatar(name: 'Oscar Álvarez', seed: 'oscaralvarez'),
              GgAvatar(name: 'oscar', seed: 'oscar'),
            ],
          ),
        );

        expect(find.text('OÁ'), findsOneWidget);
        expect(find.text('O'), findsOneWidget);
      },
    );

    testWidgets('same seed produces same lane color', (tester) async {
      await tester.pumpGastro(
        const Column(
          children: [
            GgAvatar(name: 'Chef One', seed: 'culinary_master'),
            GgAvatar(name: 'Chef Two', seed: 'culinary_master'),
          ],
        ),
      );

      final boxes = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .toList();
      final avatarBoxes = boxes.where((box) {
        if (box.decoration is BoxDecoration) {
          final deco = box.decoration as BoxDecoration;
          return deco.shape == BoxShape.circle && deco.color != null;
        }
        return false;
      }).toList();

      expect(avatarBoxes.length, 2);
      final color1 = (avatarBoxes[0].decoration as BoxDecoration).color;
      final color2 = (avatarBoxes[1].decoration as BoxDecoration).color;
      expect(color1, equals(color2));
    });

    testWidgets(
      'text color meets WCAG AA >= 4.5:1 contrast against lane background',
      (tester) async {
        await tester.pumpGastro(
          const GgAvatar(name: 'Gastro User', seed: 'recipe_dev'),
        );

        final text = tester.widget<Text>(find.byType(Text));
        final textColor = text.style!.color!;

        final decoratedBox = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(GgAvatar),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        final bgColor = (decoratedBox.decoration as BoxDecoration).color!;

        final ratio = contrastRatio(textColor, bgColor);
        expect(ratio, greaterThanOrEqualTo(4.5));
      },
    );

    testWidgets('exposes name in Semantics', (tester) async {
      await tester.pumpGastro(
        const GgAvatar(name: 'Julia Child', seed: 'frenchchef'),
      );

      expect(
        tester.getSemantics(find.byType(GgAvatar)),
        matchesSemantics(label: 'Julia Child'),
      );
    });

    testWidgets(
      'renders initials when imageUrl is null even if cacheKey is set',
      (tester) async {
        await tester.pumpGastro(
          const GgAvatar(
            name: 'Samin Nosrat',
            seed: 'samin',
            cacheKey: 'avatar-1',
          ),
        );

        expect(find.text('SN'), findsOneWidget);
        expect(find.byType(CachedNetworkImage), findsNothing);
      },
    );

    testWidgets(
      'uses CachedNetworkImage with cacheKey when imageUrl and cacheKey are set',
      (tester) async {
        await tester.pumpGastro(
          const GgAvatar(
            name: 'Samin Nosrat',
            seed: 'samin',
            imageUrl: 'https://cdn.example.com/samin.webp',
            cacheKey: 'avatar-99',
          ),
          disableAnimations: true,
          settle: false,
        );

        final cached = tester.widget<CachedNetworkImage>(
          find.byType(CachedNetworkImage),
        );
        expect(cached.imageUrl, 'https://cdn.example.com/samin.webp');
        expect(cached.cacheKey, 'avatar-99');
      },
    );
  });
}
