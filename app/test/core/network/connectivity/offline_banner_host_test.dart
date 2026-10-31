import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/network/connectivity/connectivity_controller.dart';
import 'package:gastrogit/core/network/connectivity/offline_banner_host.dart';
import 'package:gastrogit/design_system/components/feedback/gg_banner.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('OfflineBannerHost', () {
    testWidgets('shows nothing above child when isOffline is false', (tester) async {
      await tester.pumpGastro(
        ProviderScope(
          overrides: [
            isOfflineProvider.overrideWith((ref) => false),
          ],
          child: const OfflineBannerHost(
            child: Scaffold(
              body: Text('Main Content'),
            ),
          ),
        ),
      );

      expect(find.text('Main Content'), findsOneWidget);
      expect(find.byType(GgBanner), findsNothing);
    });

    testWidgets('renders GgBanner with warning tone and offline message when isOffline is true', (tester) async {
      await tester.pumpGastro(
        ProviderScope(
          overrides: [
            isOfflineProvider.overrideWith((ref) => true),
          ],
          child: const OfflineBannerHost(
            child: Scaffold(
              body: Text('Main Content'),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Main Content'), findsOneWidget);
      expect(find.byType(GgBanner), findsOneWidget);

      final banner = tester.widget<GgBanner>(find.byType(GgBanner));
      expect(banner.tone, GgTone.warning);
      expect(banner.message, isNotEmpty);
    });
  });
}
