import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/commit_hash.dart';
import '../../helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CommitHash', () {
    const fullHash =
        'c123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

    testWidgets('displays truncated hash in monospace', (tester) async {
      await tester.pumpGastro(const CommitHash(hash: fullHash));

      // Default length 7
      expect(find.text('c123456'), findsOneWidget);
    });

    testWidgets(
      'tap copies full 64-char hash to clipboard and shows snackbar',
      (tester) async {
        final List<MethodCall> log = [];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (MethodCall methodCall) async {
            log.add(methodCall);
            return null;
          },
        );

        await tester.pumpGastro(
          const Scaffold(body: CommitHash(hash: fullHash)),
        );

        await tester.tap(find.byType(CommitHash));
        await tester.pumpAndSettle();

        // Check Clipboard setData was called with FULL hash
        final clipboardCalls = log.where(
          (call) => call.method == 'Clipboard.setData',
        );
        expect(clipboardCalls, isNotEmpty);
        final args = clipboardCalls.first.arguments as Map<dynamic, dynamic>?;
        expect(args?['text'], equals(fullHash));

        // Check snackbar with "Copied" appears
        expect(find.text('Copied'), findsOneWidget);
      },
    );

    testWidgets('has character-spaced semantics label with double tap hint', (
      tester,
    ) async {
      await tester.pumpGastro(const CommitHash(hash: 'a3f8a80'));

      expect(
        find.bySemanticsLabel(
          RegExp('commit a 3 f 8 a 8 0', caseSensitive: false),
        ),
        findsOneWidget,
      );
    });
  });
}
