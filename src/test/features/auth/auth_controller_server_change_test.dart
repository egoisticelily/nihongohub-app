import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/app/providers.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/models/server/server_config.dart';
import 'package:nihongohub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:nihongohub_app/services/auth/auth_service.dart';

import '../../helpers/test_doubles.dart';

void main() {
  const config = ServerConfig(host: 'example.com');
  final session = AuthSession(
    token: 'token',
    userId: 7,
    userType: 'user',
    expiresAt: DateTime.utc(2099),
    serverIdentity: config.serverIdentity,
  );

  test('clears the token when the server changes', () async {
    final tokenStorage = InMemoryTokenStorage(session);
    final service = AuthService(
      repository: FakeAuthRepository(),
      tokenStorage: tokenStorage,
      credentialStorage: InMemoryCredentialStorage(),
      configService: FakeServerConfigService(config: config),
    );
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(service),
        wordServiceProvider.overrideWithValue(FakeWordService()),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(authControllerProvider.notifier)
        .clearSessionAfterServerChange();

    expect(tokenStorage.session, isNull);
    expect(
      container.read(authControllerProvider).status,
      AuthStatus.unauthenticated,
    );
  });
}
