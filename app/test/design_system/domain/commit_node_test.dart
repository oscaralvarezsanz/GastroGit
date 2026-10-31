import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/commit_hash.dart';
import 'package:gastrogit/design_system/domain/commit_node.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('CommitNode', () {
    final testDate = DateTime.now().subtract(const Duration(minutes: 5));
    final commit = CommitView(
      hash: 'a1b2c3d4e5f6',
      message: 'feat: add carbonara recipe',
      authorHandle: 'oscar',
      createdAt: testDate,
    );

    testWidgets('renders message, author, commit hash, and relative time', (tester) async {
      await tester.pumpGastro(
        CommitNode(
          commit: commit,
          laneColor: const Color(0xFFB8321C),
        ),
      );

      expect(find.text('feat: add carbonara recipe'), findsOneWidget);
      expect(find.text('@oscar'), findsOneWidget);
      expect(find.byType(CommitHash), findsOneWidget);
      expect(find.text('5 min ago'), findsOneWidget);
    });

    testWidgets('renders branch pills when pointing to commit', (tester) async {
      await tester.pumpGastro(
        CommitNode(
          commit: commit,
          laneColor: const Color(0xFF2F6B3A),
          branches: const [
            BranchView(name: 'main', isDefault: true, laneIndex: 0),
          ],
        ),
      );

      expect(find.byType(BranchPill), findsOneWidget);
      expect(find.text('main'), findsOneWidget);
    });

    testWidgets('fires onTap when clicked', (tester) async {
      bool tapped = false;

      await tester.pumpGastro(
        CommitNode(
          commit: commit,
          laneColor: const Color(0xFFB8321C),
          onTap: () => tapped = true,
        ),
      );

      await tester.tap(find.byType(CommitNode));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
