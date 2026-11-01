import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit_widgetbook/main.dart';
import 'package:gastrogit_widgetbook/main.directories.g.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  test('directories contains Tokens folder with at least 6 use cases', () {
    final tokensCategory = directories
        .whereType<WidgetbookCategory>()
        .firstWhere(
          (c) => c.name.toLowerCase() == 'tokens',
          orElse: () => throw StateError('Tokens category not found'),
        );

    int countUseCases(WidgetbookNode node) {
      if (node is WidgetbookUseCase) {
        return 1;
      } else if (node is WidgetbookComponent) {
        return node.useCases.length;
      } else if (node is WidgetbookCategory) {
        final children = node.children;
        if (children == null) return 0;
        return children.fold<int>(
          0,
          (int sum, child) => sum + countUseCases(child),
        );
      } else if (node is WidgetbookFolder) {
        final children = node.children;
        if (children == null) return 0;
        return children.fold<int>(
          0,
          (int sum, child) => sum + countUseCases(child),
        );
      }
      return 0;
    }

    final totalUseCases = countUseCases(tokensCategory);
    expect(
      totalUseCases,
      greaterThanOrEqualTo(6),
      reason: 'Tokens must have at least 6 use cases (got $totalUseCases)',
    );

    final foundationsCategory = directories
        .whereType<WidgetbookCategory>()
        .firstWhere(
          (c) => c.name.toLowerCase() == 'foundations',
          orElse: () => throw StateError('Foundations category not found'),
        );
    final foundationsCount = countUseCases(foundationsCategory);
    expect(
      foundationsCount,
      greaterThanOrEqualTo(10),
      reason:
          'Foundations must have at least 10 use cases (got $foundationsCount)',
    );

    final statesCategory = directories
        .whereType<WidgetbookCategory>()
        .firstWhere(
          (c) => c.name.toLowerCase() == 'states',
          orElse: () => throw StateError('States category not found'),
        );
    final statesCount = countUseCases(statesCategory);
    expect(
      statesCount,
      greaterThanOrEqualTo(4),
      reason: 'States must have at least 4 use cases (got $statesCount)',
    );
  });

  testWidgets('GastroWidgetbookApp pumps without exceptions', (tester) async {
    await tester.pumpWidget(const GastroWidgetbookApp());
    await tester.pumpAndSettle();

    expect(find.byType(GastroWidgetbookApp), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
