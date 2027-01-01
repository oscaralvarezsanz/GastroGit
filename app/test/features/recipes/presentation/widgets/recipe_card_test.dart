import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/chef_chip.dart';
import 'package:gastrogit/design_system/domain/gastro_network_image.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/domain/recipe_address.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  group('RecipeCard', () {
    testWidgets('renders friendly dish title above RecipeAddress', (
      tester,
    ) async {
      final recipe = RecipeSummary(
        id: 'rec-1',
        ownerId: 'u1',
        ownerHandle: 'oscar',
        name: 'Tortilla de patatas',
        slug: 'tortilla-de-patatas',
        description: 'Jugosa con cebolla pochada.',
        isPublic: true,
        createdAt: DateTime.utc(2026, 10, 20),
      );

      await tester.pumpGastro(RecipeCard(recipe: recipe));

      final titleDy = tester.getTopLeft(find.text('Tortilla de patatas')).dy;
      final addressDy = tester.getTopLeft(find.byType(RecipeAddress)).dy;
      expect(titleDy, lessThan(addressDy));
      expect(find.byType(GastroNetworkImage), findsNothing);
      expect(find.byType(AspectRatio), findsNothing);
    });

    testWidgets(
      'renders 16:9 GastroNetworkImage above title when coverPhoto is present and passes ownerAvatar to ChefChip',
      (tester) async {
        const cover = MediaRefView(
          mediaId: 'cover-1',
          altText: 'Golden sliced tortilla',
        );
        const avatar = MediaRefView(
          mediaId: 'avatar-1',
          url: 'https://cdn.example.com/oscar.webp',
        );
        final recipe = RecipeSummary(
          id: 'rec-1',
          ownerId: 'u1',
          ownerHandle: 'oscar',
          ownerAvatar: avatar,
          coverPhoto: cover,
          name: 'Tortilla de patatas',
          slug: 'tortilla-de-patatas',
          description: 'Jugosa con cebolla pochada.',
          isPublic: true,
          createdAt: DateTime.utc(2026, 10, 20),
        );

        await tester.pumpGastro(
          SingleChildScrollView(
            child: Center(
              child: SizedBox(width: 400, child: RecipeCard(recipe: recipe)),
            ),
          ),
        );

        final aspectRatioFinder = find.byType(AspectRatio);
        expect(aspectRatioFinder, findsOneWidget);
        expect(
          tester.widget<AspectRatio>(aspectRatioFinder).aspectRatio,
          closeTo(16 / 9, 0.001),
        );

        final imageFinder = find.byType(GastroNetworkImage);
        expect(imageFinder, findsOneWidget);
        expect(tester.widget<GastroNetworkImage>(imageFinder).media, cover);

        final imageDy = tester.getTopLeft(imageFinder).dy;
        final titleDy = tester.getTopLeft(find.text('Tortilla de patatas')).dy;
        expect(imageDy, lessThan(titleDy));

        final chefChip = tester.widget<ChefChip>(find.byType(ChefChip));
        expect(chefChip.avatar, avatar);
      },
    );

    testWidgets(
      'renders coverPhoto without overflow at 2x text scale on 375x667',
      (tester) async {
        final recipe = RecipeSummary(
          id: 'rec-1',
          ownerId: 'u1',
          ownerHandle: 'oscar',
          coverPhoto: const MediaRefView(
            mediaId: 'cover-1',
            altText: 'Tortilla',
          ),
          name: 'Tortilla de patatas',
          slug: 'tortilla-de-patatas',
          description: 'Jugosa con cebolla pochada.',
          isPublic: true,
          createdAt: DateTime.utc(2026, 10, 20),
        );

        await tester.pumpGastro(
          RecipeCard(recipe: recipe, showVisibility: true),
          size: const Size(375, 667),
          textScale: 2.0,
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(GastroNetworkImage), findsOneWidget);
      },
    );
  });
}
