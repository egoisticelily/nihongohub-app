import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/app/providers.dart';
import 'package:nihongohub_app/app/theme/app_theme.dart';
import 'package:nihongohub_app/core/app_info/app_info.dart';
import 'package:nihongohub_app/core/network/api_client.dart';
import 'package:nihongohub_app/core/storage/local_config_storage.dart';
import 'package:nihongohub_app/data/repositories/auth_repository.dart';
import 'package:nihongohub_app/data/repositories/vocabulary_notebook_repository.dart';
import 'package:nihongohub_app/data/repositories/word_repository.dart';
import 'package:nihongohub_app/features/settings/presentation/pages/self_test_page.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';
import 'package:nihongohub_app/services/developer/self_test_models.dart';
import 'package:nihongohub_app/services/developer/self_test_service.dart';
import 'package:nihongohub_app/services/handwriting/handwriting_engine.dart';
import 'package:nihongohub_app/services/handwriting/models/handwriting_candidate.dart';
import 'package:nihongohub_app/services/handwriting/models/handwriting_stroke.dart';
import 'package:nihongohub_app/services/notebook/vocabulary_notebook_service.dart';
import 'package:nihongohub_app/services/server_config/server_config_service.dart';
import 'package:nihongohub_app/services/word/word_service.dart';

import '../../helpers/test_doubles.dart';

class _EnabledStorage extends LocalConfigStorage {
  @override
  Future<bool> readDeveloperMode() async => true;
}

class _DisabledStorage extends LocalConfigStorage {
  @override
  Future<bool> readDeveloperMode() async => false;
}

class _FakeHandwritingEngine implements HandwritingEngine {
  @override
  String get languageCode => 'ja';

  @override
  Future<void> close() async {}

  @override
  Future<bool> downloadModel() async => false;

  @override
  Future<HandwritingModelStatus> modelStatus() async =>
      HandwritingModelStatus.ready;

  @override
  Future<List<HandwritingCandidate>> recognize(
    List<HandwritingStroke> strokes,
  ) async {
    return const <HandwritingCandidate>[];
  }
}

class _FakeSelfTestService extends SelfTestService {
  _FakeSelfTestService()
    : super(
        configService: ServerConfigService(),
        tokenStorage: InMemoryTokenStorage(),
        credentialStorage: InMemoryCredentialStorage(),
        authRepository: AuthRepository(client: ApiClient()),
        notebookService: VocabularyNotebookService(
          repository: VocabularyNotebookRepository(client: ApiClient()),
        ),
        wordService: WordService(
          repository: WordRepository(client: ApiClient()),
        ),
        handwritingEngine: _FakeHandwritingEngine(),
      );

  @override
  Future<SelfTestRunResult> run({
    required AppInfo appInfo,
    required Future<SelfTestCredentials?> Function(String? suggestedUsername)
    requestCredentials,
    void Function(SelfTestCheck check)? onCheck,
  }) async {
    const checks = <SelfTestCheck>[
      SelfTestCheck(
        id: 'env.app_version',
        status: SelfTestStatus.passed,
        duration: Duration(milliseconds: 1),
        detail: 'ok',
      ),
      SelfTestCheck(
        id: 'api.notebooks.list',
        status: SelfTestStatus.passed,
        duration: Duration(milliseconds: 2),
        detail: '0 notebooks',
      ),
    ];
    for (final check in checks) {
      onCheck?.call(check);
    }
    return SelfTestRunResult(
      startedAt: DateTime.utc(2026, 11, 28),
      finishedAt: DateTime.utc(2026, 11, 28, 0, 0, 1),
      checks: checks,
      appVersion: appInfo.displayVersion,
      serverIdentity: null,
      userId: null,
      authMethod: null,
    );
  }
}

void main() {
  testWidgets('runs the self-test and shows the result summary', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localConfigStorageProvider.overrideWithValue(_EnabledStorage()),
          selfTestServiceProvider.overrideWithValue(_FakeSelfTestService()),
          appInfoProvider.overrideWith(
            (ref) async => const AppInfo(version: '9.9.9', buildNumber: '42'),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const SelfTestPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('测试所有内容'), findsOneWidget);
    expect(find.text('开始测试'), findsOneWidget);

    await tester.tap(find.text('开始测试'));
    await tester.pumpAndSettle();

    expect(find.text('测试结果'), findsOneWidget);
    expect(find.text('全部通过'), findsOneWidget);
    expect(find.text('通过 2，失败 0，跳过 0'), findsOneWidget);
    expect(find.text('env.app_version'), findsOneWidget);
    expect(find.text('api.notebooks.list'), findsOneWidget);
  });

  testWidgets('requires developer mode before running tests', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localConfigStorageProvider.overrideWithValue(_DisabledStorage()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const SelfTestPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('请先在“关于软件”中开启开发者模式'), findsOneWidget);
    expect(find.text('开始测试'), findsNothing);
  });
}
