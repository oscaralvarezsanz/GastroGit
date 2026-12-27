import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_avatar.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';
import 'package:gastrogit/design_system/tokens/gastro_colors.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/profile/presentation/widgets/chef_profile_header.dart';

Widget _buildTestApp(Widget child) {
  return MaterialApp(
    theme: GastroTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  final testProfile = ChefProfile(
    id: 'u1',
    handle: 'oscar',
    displayName: 'Chef Oscar',
    email: 'oscar@gastrogit.com',
    createdAt: DateTime(2026, 1, 15),
  );

  group('ChefProfileHeader', () {
    testWidgets('renders avatar, display name, handle, and joined date', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildTestApp(
          ChefProfileHeader(profile: testProfile, isOwnProfile: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GgAvatar), findsOneWidget);
      expect(find.text('Chef Oscar'), findsOneWidget);
      expect(find.text('@oscar'), findsOneWidget);
      expect(find.textContaining('Cooking on GastroGit since'), findsOneWidget);
      expect(find.text('New recipe'), findsNothing);
      expect(find.text('Settings'), findsNothing);
    });

    testWidgets('falls back to handle when displayName is null', (
      tester,
    ) async {
      final noNameProfile = testProfile.copyWith(displayName: null);
      await tester.pumpWidget(
        _buildTestApp(
          ChefProfileHeader(profile: noNameProfile, isOwnProfile: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('oscar'), findsOneWidget);
      expect(find.text('@oscar'), findsOneWidget);
    });

    testWidgets('shows action buttons when isOwnProfile is true', (
      tester,
    ) async {
      var newRecipeTapped = false;
      var settingsTapped = false;

      await tester.pumpWidget(
        _buildTestApp(
          ChefProfileHeader(
            profile: testProfile,
            isOwnProfile: true,
            onNewRecipeTap: () => newRecipeTapped = true,
            onSettingsTap: () => settingsTapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GgButton), findsNWidgets(2));
      expect(find.text('New recipe'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      await tester.tap(find.text('New recipe'));
      expect(newRecipeTapped, isTrue);

      await tester.tap(find.text('Settings'));
      expect(settingsTapped, isTrue);
    });

    testWidgets(
      'tapping handle copies @handle to clipboard and shows SnackBar',
      (tester) async {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (MethodCall methodCall) async {
            if (methodCall.method == 'Clipboard.setData') {
              return null;
            }
            return null;
          },
        );

        await tester.pumpWidget(
          _buildTestApp(
            ChefProfileHeader(profile: testProfile, isOwnProfile: false),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('@oscar'));
        await tester.pump();

        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text('Copied @oscar to clipboard'), findsOneWidget);
      },
    );

    testWidgets('passes avatar url and mediaId to GgAvatar', (tester) async {
      final profileWithAvatar = testProfile.copyWith(
        avatar: const MediaRefView(
          mediaId: 'med-oscar',
          url: 'https://cdn.example.com/oscar.webp',
        ),
      );

      await tester.pumpWidget(
        _buildTestApp(
          ChefProfileHeader(profile: profileWithAvatar, isOwnProfile: false),
        ),
      );
      await tester.pump();

      final avatar = tester.widget<GgAvatar>(find.byType(GgAvatar));
      expect(avatar.imageUrl, 'https://cdn.example.com/oscar.webp');
      expect(avatar.cacheKey, 'med-oscar');
      expect(find.byIcon(Icons.camera_alt_outlined), findsNothing);
    });

    testWidgets('shows edit badge and handles tap when onAvatarTap is set', (
      tester,
    ) async {
      var avatarTapped = false;

      await tester.pumpWidget(
        _buildTestApp(
          ChefProfileHeader(
            profile: testProfile,
            isOwnProfile: true,
            onAvatarTap: () => avatarTapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
      expect(find.bySemanticsLabel('Change profile photo'), findsOneWidget);

      await tester.tap(find.byType(GgAvatar));
      expect(avatarTapped, isTrue);
    });

    testWidgets(
      'shows progress overlay and disables tap while uploading avatar',
      (tester) async {
        var avatarTapped = false;

        await tester.pumpWidget(
          _buildTestApp(
            ChefProfileHeader(
              profile: testProfile,
              isOwnProfile: true,
              onAvatarTap: () => avatarTapped = true,
              isUploadingAvatar: true,
              avatarUploadProgress: 0.65,
            ),
          ),
        );
        await tester.pump();

        expect(find.byIcon(Icons.camera_alt_outlined), findsNothing);
        final indicator = tester.widget<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        );
        expect(indicator.value, closeTo(0.65, 0.001));
        expect(indicator.color, GastroColors.dark.onSurface);

        await tester.tap(find.byType(GgAvatar), warnIfMissed: false);
        expect(avatarTapped, isFalse);
      },
    );

    testWidgets(
      'uses light spinner color over dark scrim in dark theme while uploading',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: GastroTheme.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ChefProfileHeader(
                profile: testProfile,
                isOwnProfile: true,
                onAvatarTap: () {},
                isUploadingAvatar: true,
                avatarUploadProgress: 0.4,
              ),
            ),
          ),
        );
        await tester.pump();

        final indicator = tester.widget<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        );
        expect(indicator.color, GastroColors.dark.onSurface);
        expect(
          indicator.color,
          isNot(equals(GastroTheme.dark().colorScheme.onPrimary)),
        );
      },
    );
  });
}
