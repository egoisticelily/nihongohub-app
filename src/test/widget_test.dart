import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/app/app.dart';
import 'package:nihongohub_app/app/providers.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/models/auth/saved_credentials.dart';
import 'package:nihongohub_app/data/models/server/server_config.dart';

import 'helpers/test_doubles.dart';

ProviderScope _buildApp({
  ServerConfig? config,
  AuthSession? session,
  SavedCredentials? credentials,
  bool heartbeatSucceeds = true,
  bool autoSavePassword = false,
  InMemoryLocalConfigStorage? localConfigStorage,
  InMemoryCredentialStorage? credentialStorageOverride,
}) {
  final localConfig =
      localConfigStorage ??
      InMemoryLocalConfigStorage(autoSavePassword: autoSavePassword);
  final credentialStorage =
      credentialStorageOverride ?? InMemoryCredentialStorage(credentials);

  return ProviderScope(
    overrides: [
      serverConfigServiceProvider.overrideWithValue(
        FakeServerConfigService(config: config),
      ),
      localConfigStorageProvider.overrideWithValue(localConfig),
      tokenStorageProvider.overrideWithValue(InMemoryTokenStorage(session)),
      credentialStorageProvider.overrideWithValue(credentialStorage),
      authRepositoryProvider.overrideWithValue(
        FakeAuthRepository(heartbeatSucceeds: heartbeatSucceeds),
      ),
      vocabularyNotebookServiceProvider.overrideWithValue(
        FakeVocabularyNotebookService(),
      ),
      wordServiceProvider.overrideWithValue(FakeWordService()),
    ],
    child: const NihongoHubApp(),
  );
}

NavigationBar _navBar(WidgetTester tester) {
  return tester.widget<NavigationBar>(find.byType(NavigationBar));
}

Finder _navLabel(String label) {
  return find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
}

Finder _navIcon(IconData icon) {
  return find.descendant(
    of: find.byType(NavigationBar),
    matching: find.byIcon(icon),
  );
}

AuthSession _sessionFor(ServerConfig config) {
  return AuthSession(
    token: 'test-token',
    userId: 7,
    userType: 'user',
    expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
    serverIdentity: config.serverIdentity,
  );
}

List<TextFormField> _loginFields(WidgetTester tester) {
  return tester.widgetList<TextFormField>(find.byType(TextFormField)).toList();
}

void main() {
  testWidgets('renders the login screen', (tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('NihongoHub'), findsOneWidget);
    expect(find.text('账号登录'), findsOneWidget);
    expect(find.text('服务器未配置'), findsOneWidget);
  });

  testWidgets('opens the server settings screen', (tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pump();
    await tester.pumpAndSettle();

    await tester.tap(find.text('去设置'));
    await tester.pumpAndSettle();

    expect(find.text('设置'), findsOneWidget);
    expect(find.text('简体中文'), findsOneWidget);

    // The server card is collapsed by default; expand it to reveal the form.
    await tester.tap(find.text('服务器'));
    await tester.pumpAndSettle();
    expect(find.text('HTTPS'), findsOneWidget);
    expect(find.text('HTTP'), findsOneWidget);
  });

  testWidgets('shows the login form when a server is configured', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildApp(config: const ServerConfig(host: 'example.com')),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('服务器已配置'), findsOneWidget);
    expect(find.text('配置服务器后才能登录'), findsNothing);
  });

  testWidgets('prefills credentials saved for the configured server', (
    tester,
  ) async {
    const config = ServerConfig(host: 'example.com');
    final credentials = SavedCredentials(
      username: 'alice',
      password: 'secret',
      serverIdentity: config.serverIdentity,
    );

    await tester.pumpWidget(
      _buildApp(
        config: config,
        credentials: credentials,
        autoSavePassword: true,
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    final fields = _loginFields(tester);
    expect(fields, hasLength(2));
    expect(fields[0].controller?.text, 'alice');
    expect(fields[1].controller?.text, 'secret');
  });

  testWidgets('does not prefill credentials when auto-save is off', (
    tester,
  ) async {
    const config = ServerConfig(host: 'example.com');
    final credentials = SavedCredentials(
      username: 'alice',
      password: 'secret',
      serverIdentity: config.serverIdentity,
    );

    await tester.pumpWidget(
      _buildApp(config: config, credentials: credentials),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    final fields = _loginFields(tester);
    expect(fields, hasLength(2));
    expect(fields[0].controller?.text, isEmpty);
    expect(fields[1].controller?.text, isEmpty);
  });

  testWidgets('turning off auto-save clears saved credentials', (tester) async {
    const config = ServerConfig(host: 'example.com');
    final credentials = SavedCredentials(
      username: 'alice',
      password: 'secret',
      serverIdentity: config.serverIdentity,
    );
    final localConfig = InMemoryLocalConfigStorage(autoSavePassword: true);
    final credentialStorage = InMemoryCredentialStorage(credentials);

    await tester.pumpWidget(
      _buildApp(
        config: config,
        localConfigStorage: localConfig,
        credentialStorageOverride: credentialStorage,
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('自动保存密码'), findsOneWidget);
    await tester.ensureVisible(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(localConfig.autoSavePassword, isFalse);
    expect(credentialStorage.credentials, isNull);
  });

  testWidgets('turning on auto-save persists the preference', (tester) async {
    const config = ServerConfig(host: 'example.com');
    final localConfig = InMemoryLocalConfigStorage();

    await tester.pumpWidget(
      _buildApp(config: config, localConfigStorage: localConfig),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(localConfig.autoSavePassword, isTrue);
  });

  testWidgets('does not prefill credentials bound to another server', (
    tester,
  ) async {
    const config = ServerConfig(host: 'example.com');
    const credentials = SavedCredentials(
      username: 'alice',
      password: 'secret',
      serverIdentity: 'https://other.example:443',
    );

    await tester.pumpWidget(
      _buildApp(
        config: config,
        credentials: credentials,
        autoSavePassword: true,
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    final fields = _loginFields(tester);
    expect(fields, hasLength(2));
    expect(fields[0].controller?.text, isEmpty);
    expect(fields[1].controller?.text, isEmpty);
  });

  testWidgets('restores a saved session and opens the main shell', (
    tester,
  ) async {
    const config = ServerConfig(host: 'example.com');

    await tester.pumpWidget(
      _buildApp(config: config, session: _sessionFor(config)),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(_navBar(tester).selectedIndex, 0);
    expect(find.text('还没有单词本'), findsOneWidget);
    expect(_navLabel('单词本'), findsOneWidget);
    expect(_navLabel('练习'), findsOneWidget);
    expect(_navLabel('设置'), findsOneWidget);

    await tester.tap(_navIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(_navBar(tester).selectedIndex, 2);
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.settings),
      ),
      findsOneWidget,
    );
    expect(find.text('账号'), findsOneWidget);
    expect(find.text('普通用户'), findsOneWidget);
    expect(find.text('退出登录'), findsOneWidget);

    await tester.tap(find.text('账号'));
    await tester.pumpAndSettle();

    expect(find.text('用户 ID'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Token 有效期至'), findsOneWidget);
    expect(find.text('清除已保存的账号密码'), findsOneWidget);
  });

  testWidgets('keeps token and offers retry when startup heartbeat fails', (
    tester,
  ) async {
    const config = ServerConfig(host: 'example.com');

    await tester.pumpWidget(
      _buildApp(
        config: config,
        session: _sessionFor(config),
        heartbeatSucceeds: false,
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('账号登录'), findsOneWidget);
    expect(find.text('无法验证登录状态'), findsOneWidget);
    expect(find.textContaining('连接超时，请检查网络或服务器地址'), findsOneWidget);
  });

  testWidgets('switches to the practice tab', (tester) async {
    const config = ServerConfig(host: 'example.com');

    await tester.pumpWidget(
      _buildApp(config: config, session: _sessionFor(config)),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    await tester.tap(_navIcon(Icons.school_outlined));
    await tester.pumpAndSettle();

    expect(_navBar(tester).selectedIndex, 1);
    expect(find.text('本地练习'), findsOneWidget);
  });
}
