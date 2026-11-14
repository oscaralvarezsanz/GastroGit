import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

class _FakeClientPolicyController extends ClientPolicyController {
  @override
  Future<ClientCompatibilityState> build() async {
    return const ClientCompatibilityState.updateRequired(
      currentVersion: '0.0.1',
      minVersion: '1.0.0',
      latestVersion: '1.2.0',
    );
  }
}

class _FakeBlockedChefsController extends BlockedChefsController {
  _FakeBlockedChefsController(this._chefs);
  final List<ChefProfile> _chefs;

  @override
  Future<List<ChefProfile>> build() async => _chefs;
}

@widgetbook.UseCase(
  name: 'ForceUpdateScreen',
  type: ForceUpdateScreen,
  path: '[Features]/Moderation',
)
Widget forceUpdateUseCase(BuildContext context) {
  return ProviderScope(
    overrides: [
      clientPolicyControllerProvider.overrideWith(
        () => _FakeClientPolicyController(),
      ),
    ],
    child: const ForceUpdateScreen(),
  );
}

@widgetbook.UseCase(
  name: 'ReportRecipeSheet',
  type: ReportRecipeSheet,
  path: '[Features]/Moderation',
)
Widget reportRecipeSheetUseCase(BuildContext context) {
  return const ProviderScope(
    child: Material(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: ReportRecipeSheet(
          ownerHandle: 'chef_mario',
          recipeSlug: 'carbonara-clasica',
        ),
      ),
    ),
  );
}

@widgetbook.UseCase(
  name: 'BlockedChefsScreen',
  type: BlockedChefsScreen,
  path: '[Features]/Moderation',
)
Widget blockedChefsUseCase(BuildContext context) {
  final isEmpty = context.knobs.boolean(
    label: 'Empty state',
    initialValue: false,
  );
  final chefs = isEmpty
      ? const <ChefProfile>[]
      : [
          ChefProfile(
            id: 'u-1',
            handle: 'spam_chef',
            displayName: 'Spam Chef',
            createdAt: DateTime.utc(2026, 1, 10),
          ),
          ChefProfile(
            id: 'u-2',
            handle: 'rude_cook',
            displayName: null,
            createdAt: DateTime.utc(2026, 2, 5),
          ),
        ];

  return ProviderScope(
    overrides: [
      blockedChefsControllerProvider.overrideWith(
        () => _FakeBlockedChefsController(chefs),
      ),
    ],
    child: const BlockedChefsScreen(),
  );
}

@widgetbook.UseCase(
  name: 'DataExportSheet',
  type: DataExportSheet,
  path: '[Features]/Moderation',
)
Widget dataExportSheetUseCase(BuildContext context) {
  final archive = DataExportArchive(
    exportedAt: DateTime.utc(2026, 11, 14, 12, 30),
    recipeCount: 2,
    commitCount: 5,
    formattedJson: '''{
  "exportedAt": "2026-11-14T12:30:00.000Z",
  "user": {
    "handle": "oscar",
    "displayName": "Oscar"
  },
  "blockedHandles": [],
  "recipes": []
}''',
  );

  return ProviderScope(
    overrides: [
      dataExportArchiveProvider.overrideWith((ref) async => archive),
    ],
    child: const Material(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: DataExportSheet(),
      ),
    ),
  );
}
