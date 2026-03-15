import 'package:flutter_test/flutter_test.dart';
import 'package:nexxus_app/app/services/api_service.dart';
import 'package:nexxus_app/features/auth/feature_auth.dart';

void main() {
  group('AuthRemoteDataSourceImpl.refreshTokens', () {
    test('returns tokens from top-level payload', () async {
      final dataSource = AuthRemoteDataSourceImpl(
        _FakeApiService(
          payload: <String, dynamic>{
            'accessToken': 'new-access',
            'refreshToken': 'new-refresh',
          },
        ),
      );

      final result = await dataSource.refreshTokens('old-refresh');

      expect(result, isNotNull);
      expect(result?.accessToken, equals('new-access'));
      expect(result?.refreshToken, equals('new-refresh'));
    });

    test('returns tokens from nested data payload', () async {
      final dataSource = AuthRemoteDataSourceImpl(
        _FakeApiService(
          payload: <String, dynamic>{
            'data': <String, dynamic>{'access_token': 'new-access'},
          },
        ),
      );

      final result = await dataSource.refreshTokens('old-refresh');

      expect(result, isNotNull);
      expect(result?.accessToken, equals('new-access'));
      expect(result?.refreshToken, equals('old-refresh'));
    });

    test('returns null when access token is missing', () async {
      final dataSource = AuthRemoteDataSourceImpl(
        _FakeApiService(
          payload: <String, dynamic>{'refreshToken': 'new-refresh'},
        ),
      );

      final result = await dataSource.refreshTokens('old-refresh');

      expect(result, isNull);
    });

    test('returns null when API throws', () async {
      final dataSource = AuthRemoteDataSourceImpl(
        _FakeApiService(payload: <String, dynamic>{}, shouldThrow: true),
      );

      final result = await dataSource.refreshTokens('old-refresh');

      expect(result, isNull);
    });
  });
}

class _FakeApiService extends APIService {
  _FakeApiService({required this.payload, this.shouldThrow = false});

  final Map<String, dynamic> payload;
  final bool shouldThrow;

  @override
  Future<Map<String, dynamic>> postMap(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    if (shouldThrow) {
      throw Exception('refresh failed');
    }

    return payload;
  }
}
