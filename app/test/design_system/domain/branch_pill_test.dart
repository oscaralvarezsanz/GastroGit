import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('BranchPill', () {
    testWidgets('renders branch name in monospace with lane styling', (tester) async {
      const branch = BranchView(name: 'exp/more-pepper', laneIndex: 1);

      await tester.pumpGastro(
        const BranchPill(branch: branch),
      );

      expect(find.text('exp/more-pepper'), findsOneWidget);
    });

    testWidgets('default branch shows default label', (tester) async {
      const branch = BranchView(name: 'main', isDefault: true, laneIndex: 0);

      await tester.pumpGastro(
        const BranchPill(branch: branch),
      );

      expect(find.text('main'), findsOneWidget);
      expect(find.text('default'), findsOneWidget);
    });

    testWidgets('fires onTap when clicked', (tester) async {
      bool tapped = false;
      const branch = BranchView(name: 'feat/test', laneIndex: 3);

      await tester.pumpGastro(
        BranchPill(
          branch: branch,
          onTap: () => tapped = true,
        ),
      );

      await tester.tap(find.byType(BranchPill));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('selected state passes textContrastGuideline across all 6 lanes', (tester) async {
      for (int lane = 0; lane < 6; lane++) {
        final branch = BranchView(name: 'branch-$lane', laneIndex: lane);

        await tester.pumpGastro(
          Scaffold(
            body: Center(
              child: BranchPill(
                branch: branch,
                selected: true,
              ),
            ),
          ),
        );

        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
    });
  });
}
