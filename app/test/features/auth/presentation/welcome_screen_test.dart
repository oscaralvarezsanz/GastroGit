import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/auth/presentation/welcome_screen.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('WelcomeScreen', () {
    testWidgets('renders headline, CTAs, and guest button', (tester) async {
      await tester.pumpGastro(
        const WelcomeScreen(),
      );
      await tester.pumpAndSettle();

      expect(find.text('Version your recipes like code.'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Browse as guest'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Terms of Service'), findsOneWidget);
    });
  });
}
