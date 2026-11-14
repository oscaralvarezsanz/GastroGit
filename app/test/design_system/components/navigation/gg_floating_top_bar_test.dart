import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('GgFloatingTopBar', () {
    testWidgets(
      'renders BackButton inside circular pill with >= 48x48 target',
      (tester) async {
        var tapped = false;
        await tester.pumpGastro(
          Scaffold(
            body: GgFloatingTopBar(onBack: () => tapped = true),
          ),
        );

        final backFinder = find.byType(BackButton);
        expect(backFinder, findsOneWidget);
        expect(tester.getSize(backFinder).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(backFinder).height, greaterThanOrEqualTo(48));

        await tester.tap(backFinder);
        expect(tapped, isTrue);
      },
    );

    testWidgets(
      'hides BackButton when showBack is false and renders trailing',
      (tester) async {
        await tester.pumpGastro(
          Scaffold(
            body: GgFloatingTopBar(
              showBack: false,
              trailing: GgFloatingIconButton(
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Settings',
                onPressed: () {},
              ),
            ),
          ),
        );

        expect(find.byType(BackButton), findsNothing);
        expect(find.byTooltip('Settings'), findsOneWidget);
      },
    );
  });
}
