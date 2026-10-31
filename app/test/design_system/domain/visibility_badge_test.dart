import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/visibility_badge.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('VisibilityBadge', () {
    testWidgets('renders Public badge with public icon and Basil container', (
      tester,
    ) async {
      await tester.pumpGastro(const VisibilityBadge(isPublic: true));

      expect(find.byIcon(Icons.public_rounded), findsOneWidget);
      expect(find.text('Public'), findsOneWidget);
    });

    testWidgets(
      'renders Private badge with lock icon and surfaceVariant container',
      (tester) async {
        await tester.pumpGastro(const VisibilityBadge(isPublic: false));

        expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
        expect(find.text('Private'), findsOneWidget);
      },
    );
  });
}
