import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

class MockIdentityApi extends Mock implements IdentityApi {}

void main() {
  late MockIdentityApi mockIdentityApi;
  late ProfileRepository repository;

  final now = DateTime.utc(2026, 10, 31, 12, 0);

  setUp(() {
    mockIdentityApi = MockIdentityApi();
    repository = ProfileRepository(identityApi: mockIdentityApi);
  });

  group('ProfileRepository.getMyProfile', () {
    test('returns Ok with ChefProfile', () async {
      final userProfile = UserProfileResponse(
        id: 'usr-1',
        handle: 'oscar',
        displayName: 'Oscar',
        email: 'oscar@gastrogit.com',
        createdAt: now,
      );

      when(() => mockIdentityApi.getCurrentUser()).thenAnswer(
        (_) async => Response(
          data: userProfile,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/auth/me'),
        ),
      );

      final result = await repository.getMyProfile();

      expect(result.isOk, isTrue);
      final profile = (result as Ok<ChefProfile, AppFailure>).value;
      expect(profile.handle, equals('oscar'));
      expect(profile.email, equals('oscar@gastrogit.com'));
    });
  });

  group('ProfileRepository.getPublicProfile', () {
    test('returns Ok with public ChefProfile', () async {
      final publicProfile = PublicUserProfileResponse(
        id: 'usr-2',
        handle: 'chef_mario',
        displayName: 'Mario',
        createdAt: now,
      );

      when(
        () => mockIdentityApi.getUserByHandle(handle: 'chef_mario'),
      ).thenAnswer(
        (_) async => Response(
          data: publicProfile,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/users/chef_mario'),
        ),
      );

      final result = await repository.getPublicProfile('chef_mario');

      expect(result.isOk, isTrue);
      final profile = (result as Ok<ChefProfile, AppFailure>).value;
      expect(profile.handle, equals('chef_mario'));
      expect(profile.email, isNull);
    });
  });
}
