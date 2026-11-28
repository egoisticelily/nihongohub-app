import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/errors/app_exception.dart';
import 'package:nihongohub_app/core/network/api_client.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/models/auth/saved_credentials.dart';
import 'package:nihongohub_app/data/repositories/auth_repository.dart';
import 'package:nihongohub_app/services/auth/auth_service.dart';

import '../../helpers/test_doubles.dart';

class _RecordingAuthRepository extends AuthRepository {
  _RecordingAuthRepository() : super(client: ApiClient());

  int calls = 0;
  String? lastPassword;

  @override
  Future<void> changePassword({
    required AuthSession session,
    required String newPassword,
  }) async {
    calls++;
    lastPassword = newPassword;
  }
}

void main() {
  final session = AuthSession(
    token: 'token',
    userId: 1,
    userType: 'user',
    expiresAt: DateTime.utc(2099),
    serverIdentity: 'https://example.com:443',
  );

  AuthService buildService({
    required _RecordingAuthRepository repository,
    required InMemoryCredentialStorage credentialStorage,
  }) {
    return AuthService(
      repository: repository,
      tokenStorage: InMemoryTokenStorage(session),
      credentialStorage: credentialStorage,
      configService: FakeServerConfigService(),
    );
  }

  test(
    'rejects blank and shorter-than-8 passwords before the API call',
    () async {
      final repository = _RecordingAuthRepository();
      final service = buildService(
        repository: repository,
        credentialStorage: InMemoryCredentialStorage(),
      );

      await expectLater(
        service.changePassword(
          session: session,
          newPassword: '        ',
          savePassword: true,
        ),
        throwsA(isA<AppException>()),
      );
      await expectLater(
        service.changePassword(
          session: session,
          newPassword: ' short ',
          savePassword: true,
        ),
        throwsA(isA<AppException>()),
      );

      expect(repository.calls, 0);
    },
  );

  test('updates the saved password for the current server', () async {
    final repository = _RecordingAuthRepository();
    final credentialStorage = InMemoryCredentialStorage(
      const SavedCredentials(
        username: 'alice',
        password: 'oldpassword',
        serverIdentity: 'https://example.com:443',
      ),
    );
    final service = buildService(
      repository: repository,
      credentialStorage: credentialStorage,
    );

    await service.changePassword(
      session: session,
      newPassword: 'newpassword',
      savePassword: true,
    );

    expect(repository.calls, 1);
    expect(repository.lastPassword, 'newpassword');
    expect(credentialStorage.credentials?.password, 'newpassword');
  });

  test('does not update credentials bound to another server', () async {
    final repository = _RecordingAuthRepository();
    final credentialStorage = InMemoryCredentialStorage(
      const SavedCredentials(
        username: 'alice',
        password: 'oldpassword',
        serverIdentity: 'https://other.example.com:443',
      ),
    );
    final service = buildService(
      repository: repository,
      credentialStorage: credentialStorage,
    );

    await service.changePassword(
      session: session,
      newPassword: 'newpassword',
      savePassword: true,
    );

    expect(credentialStorage.credentials?.password, 'oldpassword');
  });

  test('clears saved credentials when auto-save is off', () async {
    final repository = _RecordingAuthRepository();
    final credentialStorage = InMemoryCredentialStorage(
      const SavedCredentials(
        username: 'alice',
        password: 'oldpassword',
        serverIdentity: 'https://example.com:443',
      ),
    );
    final service = buildService(
      repository: repository,
      credentialStorage: credentialStorage,
    );

    await service.changePassword(
      session: session,
      newPassword: 'newpassword',
      savePassword: false,
    );

    expect(repository.calls, 1);
    expect(credentialStorage.credentials, isNull);
  });
}
