import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/main.dart';

void main() {
  testWidgets('app boots and shows the product name', (tester) async {
    await tester.pumpWidget(const GastroGitApp());

    expect(find.text('GastroGit'), findsOneWidget);
  });
}
