import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/network/api_client.dart';
import 'package:nihongohub_app/data/models/auth/login_result.dart';
import 'package:nihongohub_app/data/models/auth/saved_credentials.dart';
import 'package:nihongohub_app/data/models/server/server_config.dart';
import 'package:nihongohub_app/data/repositories/auth_repository.dart';
import 'package:nihongohub_app/services/auth/auth_service.dart';

import '../../helpers/test_doubles.dart';

class _LoginAuthRepository extends AuthRepository {
  _LoginAuthRepository() : super(client: ApiClient());

  @override
  Future<LoginResult> login({
    required ServerConfig config,
    required String username,
    required String password,
  }) async {
    return LoginResult(
      token: 'token',
      userId: 7,
      userType: 'user',
      expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
    );
  }
}

void main() {
  const config = ServerConfig(host: 'example.com');

  AuthService buildService(InMemoryCredentialStorage credentialStorage) {
    return AuthService(
      repository: _LoginAuthRepository(),
      tokenStorage: InMemoryTokenStorage(),
      credentialStorage: credentialStorage,
      configService: FakeServerConfigService(config: config),
    );
  }

  test('saves credentials after login when auto-save is on', () async {
    final credentialStorage = InMemoryCredentialStorage();
    final service = buildService(credentialStorage);

    await service.login(
      config: config,
      username: 'alice',
      password: 'secret',
      savePassword: true,
    );

    expect(credentialStorage.credentials?.username, 'alice');
    expect(credentialStorage.credentials?.password, 'secret');
    expect(
      credentialStorage.credentials?.serverIdentity,
      config.serverIdentity,
    );
  });

  test('does not save credentials when auto-save is off', () async {
    final credentialStorage = InMemoryCredentialStorage();
    final service = buildService(credentialStorage);

    await service.login(
      config: config,
      username: 'alice',
      password: 'secret',
      savePassword: false,
    );

    expect(credentialStorage.credentials, isNull);
  });

  test('clears stale credentials when logging in with auto-save off', () async {
    final credentialStorage = InMemoryCredentialStorage(
      const SavedCredentials(
        username: 'old',
        password: 'old-secret',
        serverIdentity: 'https://example.com:443',
      ),
    );
    final service = buildService(credentialStorage);

    await service.login(
      config: config,
      username: 'alice',
      password: 'secret',
      savePassword: false,
    );

    expect(credentialStorage.credentials, isNull);
  });
}
