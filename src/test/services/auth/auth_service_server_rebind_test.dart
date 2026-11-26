import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/models/server/server_config.dart';
import 'package:nihongohub_app/services/auth/auth_service.dart';

import '../../helpers/test_doubles.dart';

void main() {
  final session = AuthSession(
    token: 'token',
    userId: 1,
    userType: 'user',
    expiresAt: DateTime.utc(2099),
    serverIdentity: 'https://old.example.com:443',
  );

  AuthService buildService(InMemoryTokenStorage tokenStorage) {
    return AuthService(
      repository: FakeAuthRepository(),
      tokenStorage: tokenStorage,
      credentialStorage: InMemoryCredentialStorage(),
      configService: FakeServerConfigService(),
    );
  }

  test('rebinding keeps the token and updates the stored server', () async {
    final tokenStorage = InMemoryTokenStorage(session);
    final service = buildService(tokenStorage);
    const config = ServerConfig(host: 'new.example.com');

    final updated = await service.rebindSessionToServer(
      session: session,
      config: config,
    );

    expect(updated.token, 'token');
    expect(updated.serverIdentity, config.serverIdentity);
    expect(tokenStorage.session?.token, 'token');
    expect(tokenStorage.session?.serverIdentity, config.serverIdentity);
  });

  test('rebinds a stored session from the login page', () async {
    final tokenStorage = InMemoryTokenStorage(session);
    final service = buildService(tokenStorage);
    const config = ServerConfig(host: 'new.example.com');

    final usable = await service.rebindStoredSessionToServer(config);

    expect(usable, isTrue);
    expect(tokenStorage.session?.serverIdentity, config.serverIdentity);
  });

  test('does not clear an expired stored session while rebinding', () async {
    final expired = AuthSession(
      token: 'expired-token',
      userId: 1,
      userType: 'user',
      expiresAt: DateTime.utc(2000),
      serverIdentity: 'https://old.example.com:443',
    );
    final tokenStorage = InMemoryTokenStorage(expired);
    final service = buildService(tokenStorage);

    final usable = await service.rebindStoredSessionToServer(
      const ServerConfig(host: 'new.example.com'),
    );

    expect(usable, isFalse);
    expect(tokenStorage.session?.token, 'expired-token');
    expect(tokenStorage.session?.serverIdentity, 'https://old.example.com:443');
  });
}
