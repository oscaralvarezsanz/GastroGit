import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/moderation/data/moderation_repository.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/domain/data_export_archive.dart';
import 'package:gastrogit/features/moderation/domain/report_reason_view.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

class MockIdentityApi extends Mock implements IdentityApi {}

void main() {
  late MockIdentityApi mockIdentityApi;
  late ModerationRepository repository;
  final now = DateTime.utc(2026, 11, 14, 12, 0);

  setUpAll(() {
    registerFallbackValue(
      CreateContentReportRequest(
        ownerHandle: 'chef',
        recipeSlug: 'slug',
        reason: ReportReason.SPAM,
      ),
    );
  });

  setUp(() {
    mockIdentityApi = MockIdentityApi();
    repository = ModerationRepository(mockIdentityApi);
  });

  group('ModerationRepository.getClientPolicy', () {
    test('maps ClientPolicyResponse to ClientPolicyModel', () async {
      when(() => mockIdentityApi.getClientPolicy()).thenAnswer(
        (_) async => Response(
          data: ClientPolicyResponse(
            apiVersion: '1.0.0',
            minSupportedAppVersion: '0.5.0',
            latestAppVersion: '1.2.0',
          ),
          statusCode: 200,
          requestOptions: RequestOptions(path: '/api/v1/meta/client-policy'),
        ),
      );

      final result = await repository.getClientPolicy();
      expect(
        result,
        const Ok<ClientPolicyModel, AppFailure>(
          ClientPolicyModel(
            apiVersion: '1.0.0',
            minSupportedAppVersion: '0.5.0',
            latestAppVersion: '1.2.0',
          ),
        ),
      );
    });

    test('maps mediaEnabled true from ClientPolicyResponse', () async {
      when(() => mockIdentityApi.getClientPolicy()).thenAnswer(
        (_) async => Response(
          data: ClientPolicyResponse(
            apiVersion: '1.0.0',
            minSupportedAppVersion: '0.5.0',
            latestAppVersion: '1.2.0',
            mediaEnabled: true,
          ),
          statusCode: 200,
          requestOptions: RequestOptions(path: '/api/v1/meta/client-policy'),
        ),
      );

      final result = await repository.getClientPolicy();
      expect(
        result,
        const Ok<ClientPolicyModel, AppFailure>(
          ClientPolicyModel(
            apiVersion: '1.0.0',
            minSupportedAppVersion: '0.5.0',
            latestAppVersion: '1.2.0',
            mediaEnabled: true,
          ),
        ),
      );
    });

    test('maps mediaEnabled false from ClientPolicyResponse', () async {
      when(() => mockIdentityApi.getClientPolicy()).thenAnswer(
        (_) async => Response(
          data: ClientPolicyResponse(
            apiVersion: '1.0.0',
            minSupportedAppVersion: '0.5.0',
            latestAppVersion: '1.2.0',
            mediaEnabled: false,
          ),
          statusCode: 200,
          requestOptions: RequestOptions(path: '/api/v1/meta/client-policy'),
        ),
      );

      final result = await repository.getClientPolicy();
      expect(
        result,
        const Ok<ClientPolicyModel, AppFailure>(
          ClientPolicyModel(
            apiVersion: '1.0.0',
            minSupportedAppVersion: '0.5.0',
            latestAppVersion: '1.2.0',
          ),
        ),
      );
    });

    test('maps null mediaEnabled to false', () async {
      when(() => mockIdentityApi.getClientPolicy()).thenAnswer(
        (_) async => Response(
          data: ClientPolicyResponse(
            apiVersion: '1.0.0',
            minSupportedAppVersion: '0.5.0',
            latestAppVersion: '1.2.0',
            mediaEnabled: null,
          ),
          statusCode: 200,
          requestOptions: RequestOptions(path: '/api/v1/meta/client-policy'),
        ),
      );

      final result = await repository.getClientPolicy();
      expect(
        result,
        const Ok<ClientPolicyModel, AppFailure>(
          ClientPolicyModel(
            apiVersion: '1.0.0',
            minSupportedAppVersion: '0.5.0',
            latestAppVersion: '1.2.0',
          ),
        ),
      );
    });
  });

  group('ModerationRepository.reportRecipe', () {
    test('submits CreateContentReportRequest and returns Ok', () async {
      when(
        () => mockIdentityApi.createContentReport(
          createContentReportRequest: any(named: 'createContentReportRequest'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: ContentReportResponse(
            id: 'rep-1',
            ownerHandle: 'mario',
            recipeSlug: 'carbonara',
            reason: ReportReason.OTHER,
            details: 'Duplicate spam',
            status: ReportStatus.OPEN,
            createdAt: now,
          ),
          statusCode: 201,
          requestOptions: RequestOptions(path: '/api/v1/reports'),
        ),
      );

      final result = await repository.reportRecipe(
        ownerHandle: 'mario',
        recipeSlug: 'carbonara',
        reason: ReportReasonView.other,
        details: '  Duplicate spam  ',
      );

      expect(result.isOk, isTrue);
      final captured =
          verify(
                () => mockIdentityApi.createContentReport(
                  createContentReportRequest: captureAny(
                    named: 'createContentReportRequest',
                  ),
                ),
              ).captured.single
              as CreateContentReportRequest;
      expect(captured.ownerHandle, 'mario');
      expect(captured.recipeSlug, 'carbonara');
      expect(captured.reason, ReportReason.OTHER);
      expect(captured.details, 'Duplicate spam');
    });

    test(
      'reportUserProfile submits USER_PROFILE target with null recipeSlug',
      () async {
        when(
          () => mockIdentityApi.createContentReport(
            createContentReportRequest: any(
              named: 'createContentReportRequest',
            ),
          ),
        ).thenAnswer(
          (_) async => Response(
            data: ContentReportResponse(
              id: 'rep-2',
              targetType: ReportTargetType.USER_PROFILE,
              ownerHandle: 'spam_chef',
              recipeSlug: null,
              reason: ReportReason.INAPPROPRIATE,
              details: 'Abusive bio',
              status: ReportStatus.OPEN,
              createdAt: now,
            ),
            statusCode: 201,
            requestOptions: RequestOptions(path: '/api/v1/reports'),
          ),
        );

        final result = await repository.reportUserProfile(
          ownerHandle: 'spam_chef',
          reason: ReportReasonView.inappropriate,
          details: '  Abusive bio  ',
        );

        expect(result.isOk, isTrue);
        final captured =
            verify(
                  () => mockIdentityApi.createContentReport(
                    createContentReportRequest: captureAny(
                      named: 'createContentReportRequest',
                    ),
                  ),
                ).captured.single
                as CreateContentReportRequest;
        expect(captured.targetType, ReportTargetType.USER_PROFILE);
        expect(captured.ownerHandle, 'spam_chef');
        expect(captured.recipeSlug, isNull);
        expect(captured.reason, ReportReason.INAPPROPRIATE);
        expect(captured.details, 'Abusive bio');
      },
    );
  });

  group('ModerationRepository blocks', () {
    test('listBlockedUsers maps PublicUserProfileResponse list', () async {
      when(() => mockIdentityApi.listBlockedUsers()).thenAnswer(
        (_) async => Response(
          data: [
            PublicUserProfileResponse(
              id: 'u-1',
              handle: 'spam_chef',
              displayName: 'Spam Chef',
              avatar: MediaRef(
                mediaId: 'med-spam-avatar',
                url: 'https://cdn.example.com/spam.webp',
              ),
              createdAt: now,
            ),
          ],
          statusCode: 200,
          requestOptions: RequestOptions(path: '/api/v1/users/me/blocks'),
        ),
      );

      final result = await repository.listBlockedUsers();
      expect(result.isOk, isTrue);
      final users = (result as Ok<List<ChefProfile>, AppFailure>).value;
      expect(users, hasLength(1));
      expect(users.first.handle, 'spam_chef');
      expect(users.first.displayName, 'Spam Chef');
      expect(users.first.avatar?.mediaId, 'med-spam-avatar');
    });

    test('blockUser and unblockUser call IdentityApi', () async {
      when(() => mockIdentityApi.blockUser(handle: 'spam_chef')).thenAnswer(
        (_) async => Response<void>(
          statusCode: 204,
          requestOptions: RequestOptions(
            path: '/api/v1/users/me/blocks/spam_chef',
          ),
        ),
      );
      when(() => mockIdentityApi.unblockUser(handle: 'spam_chef')).thenAnswer(
        (_) async => Response<void>(
          statusCode: 204,
          requestOptions: RequestOptions(
            path: '/api/v1/users/me/blocks/spam_chef',
          ),
        ),
      );

      expect((await repository.blockUser('spam_chef')).isOk, isTrue);
      expect((await repository.unblockUser('spam_chef')).isOk, isTrue);
    });
  });

  group('ModerationRepository.exportMyData', () {
    test('counts recipes and commits and formats JSON', () async {
      when(() => mockIdentityApi.exportMyData()).thenAnswer(
        (_) async => Response(
          data: UserDataExportResponse(
            exportedAt: now,
            user: UserProfileResponse(
              id: 'u-1',
              handle: 'oscar',
              displayName: 'Oscar',
              email: 'oscar@gastrogit.com',
              createdAt: now,
            ),
            blockedHandles: ['spam_chef'],
            recipes: [
              ExportedRecipe(
                id: 'r-1',
                name: 'Carbonara',
                slug: 'carbonara',
                visibility: 'PUBLIC',
                createdAt: now,
                branches: [],
                commits: [
                  ExportedCommit(
                    id: 'c-1',
                    commitHash: 'abcdef1',
                    message: 'Initial',
                    snapshotJson: '{}',
                    createdAt: now,
                  ),
                  ExportedCommit(
                    id: 'c-2',
                    commitHash: 'abcdef2',
                    message: 'Tweak salt',
                    snapshotJson: '{}',
                    createdAt: now,
                  ),
                ],
              ),
            ],
          ),
          statusCode: 200,
          requestOptions: RequestOptions(path: '/api/v1/users/me/export'),
        ),
      );

      final result = await repository.exportMyData();
      expect(result.isOk, isTrue);
      final archive = (result as Ok<DataExportArchive, AppFailure>).value;
      expect(archive.recipeCount, 1);
      expect(archive.commitCount, 2);
      expect(archive.formattedJson, contains('"oscar"'));
      expect(archive.formattedJson, contains('"Carbonara"'));
    });
  });
}
