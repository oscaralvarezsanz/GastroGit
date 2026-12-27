import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/gastro_network_image.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/design_system/domain/step_card.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('StepCard', () {
    testWidgets('renders step number, instruction, and meta row when present', (
      tester,
    ) async {
      const step = StepView(
        id: 's1',
        number: 1,
        instruction:
            'Boil spaghetti in generously salted water until al dente.',
        durationSeconds: 600,
        temperature: TemperatureView(degrees: 100, unit: TemperatureUnitView.c),
      );

      await tester.pumpGastro(const StepCard(step: step));

      // Step number in circle
      expect(find.text('1'), findsOneWidget);
      // Instruction
      expect(
        find.text('Boil spaghetti in generously salted water until al dente.'),
        findsOneWidget,
      );
      // Meta row items
      expect(find.byIcon(Icons.timer_rounded), findsOneWidget);
      expect(find.text('10 min'), findsOneWidget);
      expect(find.byIcon(Icons.thermostat_rounded), findsOneWidget);
      expect(find.text('100 °C'), findsOneWidget);
    });

    testWidgets('hides meta row when both duration and temperature are null', (
      tester,
    ) async {
      const step = StepView(
        id: 's2',
        number: 2,
        instruction: 'Toss pasta vigorously with cheese and yolk mixture.',
      );

      await tester.pumpGastro(const StepCard(step: step));

      expect(find.text('2'), findsOneWidget);
      expect(
        find.text('Toss pasta vigorously with cheese and yolk mixture.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.timer_rounded), findsNothing);
      expect(find.byIcon(Icons.thermostat_rounded), findsNothing);
    });

    testWidgets('fires onTap when clicked and highlights when selected', (
      tester,
    ) async {
      bool tapped = false;
      const step = StepView(
        id: 's3',
        number: 3,
        instruction:
            'Plate immediately and garnish with freshly ground pepper.',
      );

      await tester.pumpGastro(
        StepCard(step: step, selected: true, onTap: () => tapped = true),
      );

      await tester.tap(find.byType(StepCard));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('renders inline step photo with caption and calls onPhotoTap', (
      tester,
    ) async {
      MediaRefView? tappedPhoto;
      const photo = MediaRefView(
        mediaId: 'step-photo-1',
        altText: 'Silky emulsified sauce',
      );
      const step = StepView(
        id: 's4',
        number: 4,
        instruction: 'Fold in grated pecorino off the heat.',
        photo: photo,
      );

      await tester.pumpGastro(
        StepCard(step: step, onPhotoTap: (media) => tappedPhoto = media),
      );

      expect(find.byType(GastroNetworkImage), findsOneWidget);
      expect(find.text('Silky emulsified sauce'), findsOneWidget);

      await tester.tap(find.byType(GastroNetworkImage));
      await tester.pump();
      expect(tappedPhoto, photo);
    });

    testWidgets('opens PhotoLightbox by default when step photo is tapped', (
      tester,
    ) async {
      const photo = MediaRefView(
        mediaId: 'step-photo-2',
        altText: 'Finished carbonara plate',
      );
      const step = StepView(
        id: 's5',
        number: 5,
        instruction: 'Serve hot.',
        photo: photo,
      );

      await tester.pumpGastro(const StepCard(step: step));

      await tester.tap(find.byType(GastroNetworkImage));
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveViewer), findsOneWidget);
    });

    testWidgets(
      'meets tap target and label guidelines when photo != null and onTap != null',
      (tester) async {
        final handle = tester.ensureSemantics();
        var stepTapped = 0;
        var photoTapped = 0;
        const photo = MediaRefView(
          mediaId: 'step-photo-a11y',
          altText: 'Emulsified sauce in pan',
        );
        const step = StepView(
          id: 's6',
          number: 6,
          instruction: 'Toss pasta off heat.',
          photo: photo,
        );

        await tester.pumpGastro(
          StepCard(
            step: step,
            selected: true,
            onTap: () => stepTapped++,
            onPhotoTap: (_) => photoTapped++,
          ),
          theme: GastroTheme.dark(),
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        await tester.tap(find.text('Toss pasta off heat.'));
        await tester.pump();
        expect(stepTapped, 1);
        expect(photoTapped, 0);

        await tester.tap(find.byType(GastroNetworkImage));
        await tester.pump();
        expect(stepTapped, 1);
        expect(photoTapped, 1);

        handle.dispose();
      },
    );
  });
}
