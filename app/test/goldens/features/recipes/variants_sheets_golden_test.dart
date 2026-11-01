@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/config/app_environment.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/connectivity/connectivity_controller.dart';
import 'package:gastrogit/core/preferences/app_preferences.dart';
import 'package:gastrogit/core/preferences/preferences_controller.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/presentation/branches/create_variant_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/branches/variant_switcher_sheet.dart';
import 'package:logging/logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/golden_scenarios.dart';

class _GoldenPreferencesController extends PreferencesController {
  @override
  AppPreferences build() => const AppPreferences(themeMode: ThemeMode.system);
}

class _GoldenAuthController extends AuthController {
  _GoldenAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}

const _defaultBranch = BranchView(name: 'main', isDefault: true, laneIndex: 0);
const _goldenBranches = [
  _defaultBranch,
  BranchView(name: 'exp/more-pepper', isDefault: false, laneIndex: 1),
  BranchView(name: 'exp/grana-padano-40', isDefault: false, laneIndex: 2),
];

class _GoldenBranchesRepo implements BranchesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #listBranches) {
      return Future.value(
        const Ok<List<BranchView>, AppFailure>(_goldenBranches),
      );
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  group('Variants Sheets Goldens', () {
    final testChef = AuthenticatedUser(
      id: 'u1',
      handle: 'oscar',
      displayName: 'Oscar',
      email: 'oscar@gastrogit.local',
      createdAt: DateTime.utc(2026, 10, 1),
    );

    gastroGoldenGroup(
      'Variants Sheets',
      overrides: [
        environmentProvider.overrideWithValue(
          const AppEnvironment(
            apiBaseUrl: 'https://api.gastrogit.com',
            envName: EnvName.prod,
            logLevel: Level.INFO,
          ),
        ),
        isOfflineProvider.overrideWith((ref) => false),
        preferencesControllerProvider.overrideWith(
          () => _GoldenPreferencesController(),
        ),
        authControllerProvider.overrideWith(
          () => _GoldenAuthController(AuthState.authenticated(user: testChef)),
        ),
        branchesRepositoryProvider.overrideWithValue(_GoldenBranchesRepo()),
      ],
      [
        const GoldenScenario(
          name: 'Variant Switcher (Owner)',
          child: SizedBox(
            width: 440,
            child: VariantSwitcherSheet(
              owner: 'oscar',
              slug: 'carbonara-clasica',
              activeBranch: _defaultBranch,
              isOwner: true,
              currentCommitHash: 'a3f8a80',
            ),
          ),
        ),
        const GoldenScenario(
          name: 'Variant Switcher (Guest)',
          child: SizedBox(
            width: 440,
            child: VariantSwitcherSheet(
              owner: 'oscar',
              slug: 'carbonara-clasica',
              activeBranch: _defaultBranch,
              isOwner: false,
              currentCommitHash: 'a3f8a80',
            ),
          ),
        ),
        const GoldenScenario(
          name: 'Create Variant Sheet',
          child: SizedBox(
            width: 440,
            child: CreateVariantSheet(
              owner: 'oscar',
              slug: 'carbonara-clasica',
              sourceCommitId: 'a3f8a80123456789',
              sourceBranchName: 'main',
            ),
          ),
        ),
      ],
    );
  });
}
