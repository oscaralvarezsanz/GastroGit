import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/containers/gg_avatar.dart';
import 'package:gastrogit/design_system/domain/chef_chip.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('ChefChip', () {
    testWidgets('renders avatar and display name', (tester) async {
      await tester.pumpGastro(
        const ChefChip(
          handle: 'oscar',
          displayName: 'Oscar Álvarez',
        ),
      );

      expect(find.byType(GgAvatar), findsOneWidget);
      expect(find.text('Oscar Álvarez'), findsOneWidget);
    });

    testWidgets('renders @handle when displayName is not provided', (tester) async {
      await tester.pumpGastro(
        const ChefChip(handle: 'oscar'),
      );

      expect(find.text('@oscar'), findsOneWidget);
    });

    testWidgets('renders "Deleted chef" when author handle is null', (tester) async {
      await tester.pumpGastro(
        const ChefChip(),
      );

      expect(find.text('Deleted chef'), findsOneWidget);
    });

    testWidgets('fires onTap when clicked', (tester) async {
      bool tapped = false;

      await tester.pumpGastro(
        ChefChip(
          handle: 'mario',
          onTap: () => tapped = true,
        ),
      );

      await tester.tap(find.byType(ChefChip));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
