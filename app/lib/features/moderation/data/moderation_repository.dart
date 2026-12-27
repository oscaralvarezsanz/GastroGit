import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/dio_provider.dart';
import 'package:gastrogit/core/network/media_ref_mapper.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/domain/data_export_archive.dart';
import 'package:gastrogit/features/moderation/domain/report_reason_view.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'moderation_repository.g.dart';

/// Repository wrapping Phase 5 client policy, UGC moderation, and GDPR export
/// endpoints (ADR-020 §§3–5).
class ModerationRepository {
  ModerationRepository(this._identityApi);

  final IdentityApi _identityApi;

  /// Fetches the backend's minimum-supported and latest app version policy.
  Future<Result<ClientPolicyModel, AppFailure>> getClientPolicy() {
    return guardApiCall(() async {
      final response = await _identityApi.getClientPolicy();
      final data = response.data!;
      return ClientPolicyModel(
        apiVersion: data.apiVersion,
        minSupportedAppVersion: data.minSupportedAppVersion,
        latestAppVersion: data.latestAppVersion,
        mediaEnabled: data.mediaEnabled ?? false,
      );
    });
  }

  /// Submits a moderation report for a public recipe.
  Future<Result<void, AppFailure>> reportRecipe({
    required String ownerHandle,
    required String recipeSlug,
    required ReportReasonView reason,
    String? details,
  }) {
    return guardApiCall(() async {
      final trimmedDetails = details?.trim();
      final request = CreateContentReportRequest(
        ownerHandle: ownerHandle,
        recipeSlug: recipeSlug,
        reason: _mapReportReason(reason),
        details: (trimmedDetails != null && trimmedDetails.isNotEmpty)
            ? trimmedDetails
            : null,
      );
      await _identityApi.createContentReport(
        createContentReportRequest: request,
      );
    });
  }

  /// Submits a moderation report for a public chef profile.
  Future<Result<void, AppFailure>> reportUserProfile({
    required String ownerHandle,
    required ReportReasonView reason,
    String? details,
  }) {
    return guardApiCall(() async {
      final trimmedDetails = details?.trim();
      final request = CreateContentReportRequest(
        targetType: ReportTargetType.USER_PROFILE,
        ownerHandle: ownerHandle,
        recipeSlug: null,
        reason: _mapReportReason(reason),
        details: (trimmedDetails != null && trimmedDetails.isNotEmpty)
            ? trimmedDetails
            : null,
      );
      await _identityApi.createContentReport(
        createContentReportRequest: request,
      );
    });
  }

  ReportReason _mapReportReason(ReportReasonView reason) {
    return switch (reason) {
      ReportReasonView.spam => ReportReason.SPAM,
      ReportReasonView.inappropriate => ReportReason.INAPPROPRIATE,
      ReportReasonView.copyright => ReportReason.COPYRIGHT,
      ReportReasonView.other => ReportReason.OTHER,
    };
  }

  /// Lists all chefs currently blocked by the authenticated user.
  Future<Result<List<ChefProfile>, AppFailure>> listBlockedUsers() {
    return guardApiCall(() async {
      final response = await _identityApi.listBlockedUsers();
      final items = response.data ?? const <PublicUserProfileResponse>[];
      return items
          .map(
            (u) => ChefProfile(
              id: u.id,
              handle: u.handle,
              displayName: u.displayName.isNotEmpty ? u.displayName : null,
              email: null,
              avatar: u.avatar?.toDomain(),
              createdAt: u.createdAt,
            ),
          )
          .toList();
    });
  }

  /// Blocks a chef by [handle] (idempotent).
  Future<Result<void, AppFailure>> blockUser(String handle) {
    return guardApiCall(() async {
      await _identityApi.blockUser(handle: handle);
    });
  }

  /// Unblocks a chef by [handle] (idempotent).
  Future<Result<void, AppFailure>> unblockUser(String handle) {
    return guardApiCall(() async {
      await _identityApi.unblockUser(handle: handle);
    });
  }

  /// Exports all personal data for the authenticated user in portable JSON format.
  Future<Result<DataExportArchive, AppFailure>> exportMyData() {
    return guardApiCall(() async {
      final response = await _identityApi.exportMyData();
      final data = response.data!;
      final commitCount = data.recipes.fold<int>(
        0,
        (sum, recipe) => sum + recipe.commits.length,
      );
      final formattedJson = const JsonEncoder.withIndent(
        '  ',
      ).convert(data.toJson());
      return DataExportArchive(
        exportedAt: data.exportedAt,
        recipeCount: data.recipes.length,
        commitCount: commitCount,
        formattedJson: formattedJson,
      );
    });
  }
}

/// Provides the [ModerationRepository] backed by [IdentityApi].
@Riverpod(keepAlive: true)
ModerationRepository moderationRepository(Ref ref) {
  return ModerationRepository(ref.watch(gastroGitApiProvider).getIdentityApi());
}
