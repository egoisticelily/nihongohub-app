import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_client.dart';
import '../core/storage/secure_credential_storage.dart';
import '../core/storage/secure_token_storage.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/vocabulary_notebook_repository.dart';
import '../data/repositories/word_repository.dart';
import '../services/auth/auth_service.dart';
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
final serverConfigServiceProvider = Provider<ServerConfigService>(
  (ref) => ServerConfigService(),
);

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => SecureTokenStorage(),
);

final credentialStorageProvider = Provider<CredentialStorage>(
  (ref) => SecureCredentialStorage(),
);

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(client: ref.watch(apiClientProvider)),
);

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(
    repository: ref.watch(authRepositoryProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    credentialStorage: ref.watch(credentialStorageProvider),
    configService: ref.watch(serverConfigServiceProvider),
  ),
);

final vocabularyNotebookRepositoryProvider =
    Provider<VocabularyNotebookRepository>(
      (ref) =>
          VocabularyNotebookRepository(client: ref.watch(apiClientProvider)),
    );

final vocabularyNotebookServiceProvider = Provider<VocabularyNotebookService>(
  (ref) => VocabularyNotebookService(
    repository: ref.watch(vocabularyNotebookRepositoryProvider),
  ),
);

final wordRepositoryProvider = Provider<WordRepository>(
  (ref) => WordRepository(client: ref.watch(apiClientProvider)),
);

final wordServiceProvider = Provider<WordService>(
  (ref) => WordService(repository: ref.watch(wordRepositoryProvider)),
);

final notebookWordsCacheProvider = Provider<NotebookWordsCache>(
  (ref) => NotebookWordsCache(ref.watch(wordServiceProvider)),
);

final errorReportServiceProvider = Provider<ErrorReportService>(
  (ref) => ErrorReportService(),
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

final handwritingServiceProvider =
    NotifierProvider<HandwritingService, HandwritingState>(
      HandwritingService.new,
    );
