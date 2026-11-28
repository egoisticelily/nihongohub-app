import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/models/server/server_config.dart';
import 'package:nihongohub_app/services/auth/auth_service.dart';

import '../../helpers/test_doubles.dart';

void main() {
  const config = ServerConfig(host: 'new.example.com');
  final matchingSession = AuthSession(
    token: 'token',
    userId: 1,
    userType: 'user',
    expiresAt: DateTime.utc(2099),
    serverIdentity: config.serverIdentity,
  );
  final otherServerSession = AuthSession(
    token: 'token',
    userId: 1,
    userType: 'user',
    expiresAt: DateTime.utc(2099),
    serverIdentity: 'https://old.example.com:443',
  );

  AuthService buildService({
    required InMemoryTokenStorage tokenStorage,
    ServerConfig? configured = config,
  }) {
    return AuthService(
      repository: FakeAuthRepository(),
      tokenStorage: tokenStorage,
      credentialStorage: InMemoryCredentialStorage(),
      configService: FakeServerConfigService(config: configured),
    );
  }

  test('clears a stored token when the configured server changed', () async {
    final tokenStorage = InMemoryTokenStorage(otherServerSession);
    final service = buildService(tokenStorage: tokenStorage);

    final restored = await service.restoreSession();

    expect(restored, isNull);
    expect(tokenStorage.session, isNull);
  });

  test('restores a token bound to the current server', () async {
    final tokenStorage = InMemoryTokenStorage(matchingSession);
    final service = buildService(tokenStorage: tokenStorage);

    final restored = await service.restoreSession();

    expect(restored?.token, 'token');
    expect(tokenStorage.session?.serverIdentity, config.serverIdentity);
  });

  test('hasUsableStoredSession clears a token for another server', () async {
    final tokenStorage = InMemoryTokenStorage(otherServerSession);
    final service = buildService(tokenStorage: tokenStorage);

    final usable = await service.hasUsableStoredSession();

    expect(usable, isFalse);
    expect(tokenStorage.session, isNull);
  });

  test('hasUsableStoredSession keeps a matching token', () async {
    final tokenStorage = InMemoryTokenStorage(matchingSession);
    final service = buildService(tokenStorage: tokenStorage);

    final usable = await service.hasUsableStoredSession();

    expect(usable, isTrue);
    expect(tokenStorage.session?.token, 'token');
  });

  test('clears an expired token on restore', () async {
    final expired = AuthSession(
      token: 'expired-token',
      userId: 1,
      userType: 'user',
      expiresAt: DateTime.utc(2000),
      serverIdentity: config.serverIdentity,
    );
    final tokenStorage = InMemoryTokenStorage(expired);
    final service = buildService(tokenStorage: tokenStorage);

    final restored = await service.restoreSession();

    expect(restored, isNull);
    expect(tokenStorage.session, isNull);
  });
}
