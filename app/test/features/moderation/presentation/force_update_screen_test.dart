import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/moderation/presentation/force_update_screen.dart';

class _TestClientPolicyController extends ClientPolicyController {
  _TestClientPolicyController(this.onRetry);
  final VoidCallback onRetry;

  @override
  Future<ClientCompatibilityState> build() async {
    return const ClientCompatibilityState.updateRequired(
      currentVersion: '0.0.1',
      minVersion: '1.0.0',
      latestVersion: '1.2.0',
    );
  }

  @override
  Future<void> retry() async {
    onRetry();
  }
}

void main() {
  testWidgets('displays current and required versions and triggers retry', (
    tester,
  ) async {
    var retryCount = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clientPolicyControllerProvider.overrideWith(
            () => _TestClientPolicyController(() => retryCount++),
          ),
        ],
        child: MaterialApp(
          theme: GastroTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ForceUpdateScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Time to upgrade your kitchen tools'), findsOneWidget);
    expect(find.textContaining('v0.0.1'), findsOneWidget);
    expect(find.textContaining('v1.0.0'), findsOneWidget);

    await tester.tap(find.text('Retry check'));
    await tester.pump();

    expect(retryCount, 1);
  });
}
