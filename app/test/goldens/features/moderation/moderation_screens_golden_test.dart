@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/domain/data_export_archive.dart';
import 'package:gastrogit/features/moderation/presentation/blocked_chefs_controller.dart';
import 'package:gastrogit/features/moderation/presentation/blocked_chefs_screen.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/moderation/presentation/data_export_provider.dart';
import 'package:gastrogit/features/moderation/presentation/force_update_screen.dart';
import 'package:gastrogit/features/moderation/presentation/report_recipe_sheet.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/settings/presentation/data_export_sheet.dart';

import '../../../helpers/golden_scenarios.dart';

class _GoldenClientPolicyController extends ClientPolicyController {
  @override
  Future<ClientCompatibilityState> build() async {
    return const ClientCompatibilityState.updateRequired(
      currentVersion: '0.0.1',
      minVersion: '1.0.0',
      latestVersion: '1.2.0',
    );
  }
}

class _GoldenBlockedChefsController extends BlockedChefsController {
  _GoldenBlockedChefsController(this._chefs);
  final List<ChefProfile> _chefs;

  @override
  Future<List<ChefProfile>> build() async => _chefs;
}

void main() {
  final sampleArchive = DataExportArchive(
    exportedAt: DateTime.utc(2026, 11, 14, 12, 30),
    recipeCount: 2,
    commitCount: 5,
    formattedJson: '''{
  "exportedAt": "2026-11-14T12:30:00.000Z",
  "user": {
    "handle": "oscar",
    "displayName": "Oscar"
  },
  "blockedHandles": ["spam_chef"],
  "recipes": []
}''',
  );

  gastroGoldenGroup(
    'Moderation & GDPR Export Screens',
    fileName: 'moderation_screens',
    constraints: const BoxConstraints(maxWidth: 400, maxHeight: 720),
    [
      GoldenScenario(
        name: 'ForceUpdateScreen',
        child: ProviderScope(
          overrides: [
            clientPolicyControllerProvider.overrideWith(
              () => _GoldenClientPolicyController(),
            ),
          ],
          child: const ForceUpdateScreen(),
        ),
      ),
      const GoldenScenario(
        name: 'ReportRecipeSheet',
        child: ProviderScope(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: ReportRecipeSheet(
              ownerHandle: 'mario',
              recipeSlug: 'carbonara-clasica',
            ),
          ),
        ),
      ),
      GoldenScenario(
        name: 'BlockedChefsScreen - Populated',
        child: ProviderScope(
          overrides: [
            blockedChefsControllerProvider.overrideWith(
              () => _GoldenBlockedChefsController([
                ChefProfile(
                  id: 'u-1',
                  handle: 'spam_chef',
                  displayName: 'Spam Chef',
                  createdAt: DateTime.utc(2026, 1, 10),
                ),
              ]),
            ),
          ],
          child: const BlockedChefsScreen(),
        ),
      ),
      GoldenScenario(
        name: 'BlockedChefsScreen - Empty',
        child: ProviderScope(
          overrides: [
            blockedChefsControllerProvider.overrideWith(
              () => _GoldenBlockedChefsController(const []),
            ),
          ],
          child: const BlockedChefsScreen(),
        ),
      ),
      GoldenScenario(
        name: 'DataExportSheet',
        child: ProviderScope(
          overrides: [
            dataExportArchiveProvider.overrideWith(
              (ref) async => sampleArchive,
            ),
          ],
          child: const Padding(
            padding: EdgeInsets.all(24),
            child: DataExportSheet(),
          ),
        ),
      ),
    ],
  );
}
