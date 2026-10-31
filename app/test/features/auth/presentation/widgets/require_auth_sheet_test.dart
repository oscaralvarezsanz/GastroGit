import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/auth/presentation/widgets/require_auth_sheet.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  group('showRequireAuthSheet', () {
    testWidgets('renders title, description, and action buttons', (
      tester,
    ) async {
      await tester.pumpGastro(
        Consumer(
          builder: (context, ref, _) => ElevatedButton(
            onPressed: () => showRequireAuthSheet(
              context,
              title: 'Sign in to fork',
              description:
                  'You need an account to create your own recipe fork.',
              returnUri: '/oscar/carbonara',
            ),
            child: const Text('Open Sheet'),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to fork'), findsOneWidget);
      expect(
        find.text('You need an account to create your own recipe fork.'),
        findsOneWidget,
      );
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Sign up'), findsOneWidget);
    });
  });
}
