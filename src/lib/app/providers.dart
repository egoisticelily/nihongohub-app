import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_info/app_info.dart';
import '../core/localization/app_language.dart';
import '../core/localization/app_language_controller.dart';
import '../core/network/api_client.dart';
import '../core/storage/local_config_storage.dart';
import '../core/storage/secure_credential_storage.dart';
import '../core/storage/secure_token_storage.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/vocabulary_notebook_repository.dart';
import '../data/repositories/word_repository.dart';
import '../services/app_info/app_info_service.dart';
import '../services/auth/auth_service.dart';
import '../services/developer/self_test_service.dart';
import '../services/diagnostics/batch_operation_runner.dart';
import '../services/diagnostics/error_report_service.dart';
import '../services/handwriting/handwriting_engine.dart';
import '../services/handwriting/handwriting_service.dart';
import '../services/handwriting/mlkit_handwriting_engine.dart';
import '../services/notebook/vocabulary_notebook_service.dart';
import '../services/practice/practice_service.dart';
import '../services/server_config/server_config_service.dart';
import '../services/word/notebook_words_cache.dart';
import '../services/word/word_service.dart';

/// Application-wide dependency providers.
///
/// Tests override these entries with fakes instead of touching platform
/// storage or the network.
final appLanguageProvider =
    NotifierProvider<AppLanguageController, AppLanguage>(
      () => AppLanguageController(),
    );

final appInfoProvider = FutureProvider<AppInfo>(
  (ref) => AppInfoService().load(),
);

final localConfigStorageProvider = Provider<LocalConfigStorage>(
  (ref) => LocalConfigStorage(),
);

final errorReportServiceProvider = Provider<ErrorReportService>(
  (ref) => ErrorReportService(),
);

final serverConfigServiceProvider = Provider<ServerConfigService>(
  (ref) =>
      ServerConfigService(errorReporter: ref.watch(errorReportServiceProvider)),
);

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => SecureTokenStorage(),
);

final credentialStorageProvider = Provider<CredentialStorage>(
  (ref) => SecureCredentialStorage(),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(errorReporter: ref.watch(errorReportServiceProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    client: ref.watch(apiClientProvider),
    errorReporter: ref.watch(errorReportServiceProvider),
  ),
);

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(
    repository: ref.watch(authRepositoryProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    credentialStorage: ref.watch(credentialStorageProvider),
    configService: ref.watch(serverConfigServiceProvider),
    errorReporter: ref.watch(errorReportServiceProvider),
  ),
);

final vocabularyNotebookRepositoryProvider =
    Provider<VocabularyNotebookRepository>(
      (ref) => VocabularyNotebookRepository(
        client: ref.watch(apiClientProvider),
        errorReporter: ref.watch(errorReportServiceProvider),
      ),
    );

final vocabularyNotebookServiceProvider = Provider<VocabularyNotebookService>(
  (ref) => VocabularyNotebookService(
    repository: ref.watch(vocabularyNotebookRepositoryProvider),
  ),
);

final wordRepositoryProvider = Provider<WordRepository>(
  (ref) => WordRepository(
    client: ref.watch(apiClientProvider),
    errorReporter: ref.watch(errorReportServiceProvider),
  ),
);

final wordServiceProvider = Provider<WordService>(
  (ref) => WordService(
    repository: ref.watch(wordRepositoryProvider),
    errorReporter: ref.watch(errorReportServiceProvider),
  ),
);

final notebookWordsCacheProvider = Provider<NotebookWordsCache>(
  (ref) => NotebookWordsCache(ref.watch(wordServiceProvider)),
);

final batchOperationRunnerProvider = Provider<BatchOperationRunner>(
  (ref) => BatchOperationRunner(ref.watch(errorReportServiceProvider)),
);

final practiceServiceProvider = Provider<PracticeService>(
  (ref) => PracticeService(),
);

final handwritingEngineProvider = Provider<HandwritingEngine>(
  (ref) => MlKitHandwritingEngine(),
);

final selfTestServiceProvider = Provider<SelfTestService>((ref) {
  // Self-test traffic must never reach the app's normal error log, so this
  // client deliberately has no ErrorReporter.
  final client = ApiClient();
  final notebookRepository = VocabularyNotebookRepository(client: client);
  final wordRepository = WordRepository(client: client);

  return SelfTestService(
    configService: ServerConfigService(),
    tokenStorage: ref.watch(tokenStorageProvider),
    credentialStorage: ref.watch(credentialStorageProvider),
    authRepository: AuthRepository(client: client),
    notebookService: VocabularyNotebookService(repository: notebookRepository),
    wordService: WordService(repository: wordRepository),
    handwritingEngine: ref.watch(handwritingEngineProvider),
  );
});

final handwritingServiceProvider =
    NotifierProvider<HandwritingService, HandwritingState>(
      HandwritingService.new,
    );
