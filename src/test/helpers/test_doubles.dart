import 'package:nihongohub_app/core/errors/app_exception.dart';
import 'package:nihongohub_app/core/logging/error_log_context.dart';
import 'package:nihongohub_app/core/network/api_client.dart';
import 'package:nihongohub_app/core/storage/local_config_storage.dart';
import 'package:nihongohub_app/core/storage/secure_credential_storage.dart';
import 'package:nihongohub_app/core/storage/secure_token_storage.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/models/auth/saved_credentials.dart';
import 'package:nihongohub_app/data/models/common/api_message.dart';
import 'package:nihongohub_app/data/models/common/batch_delete_failure.dart';
import 'package:nihongohub_app/data/models/notebook/notebook.dart';
import 'package:nihongohub_app/data/models/server/server_config.dart';
import 'package:nihongohub_app/data/models/word/word.dart';
import 'package:nihongohub_app/data/models/word/word_search_result.dart';
import 'package:nihongohub_app/data/repositories/auth_repository.dart';
import 'package:nihongohub_app/data/repositories/vocabulary_notebook_repository.dart';
import 'package:nihongohub_app/data/repositories/word_repository.dart';
import 'package:nihongohub_app/services/notebook/vocabulary_notebook_service.dart';
import 'package:nihongohub_app/services/server_config/server_config_service.dart';
import 'package:nihongohub_app/services/word/word_service.dart';

/// In-memory local configuration used by widget tests.
class InMemoryLocalConfigStorage extends LocalConfigStorage {
  InMemoryLocalConfigStorage({
    this.autoSavePassword = false,
    this.developerMode = false,
  });

  bool autoSavePassword;
  bool developerMode;

  @override
  Future<bool> readAutoSavePassword() async => autoSavePassword;

  @override
  Future<void> writeAutoSavePassword(bool enabled) async {
    autoSavePassword = enabled;
  }

  @override
  Future<bool> readDeveloperMode() async => developerMode;

  @override
  Future<void> writeDeveloperMode(bool enabled) async {
    developerMode = enabled;
  }
}

/// In-memory server configuration used by widget tests.
class FakeServerConfigService extends ServerConfigService {
  FakeServerConfigService({this.config});

  ServerConfig? config;

  @override
  Future<ServerConfig?> load() async => config;

  @override
  Future<void> save(ServerConfig value) async {
    config = value;
  }
}

/// In-memory secure token storage used by widget tests.
class InMemoryTokenStorage implements TokenStorage {
  InMemoryTokenStorage([this.session]);

  AuthSession? session;

  @override
  Future<AuthSession?> read() async => session;

  @override
  Future<void> write(AuthSession value) async {
    session = value;
  }

  @override
  Future<void> clear() async {
    session = null;
  }
}

/// In-memory credential storage used by widget tests.
class InMemoryCredentialStorage implements CredentialStorage {
  InMemoryCredentialStorage([this.credentials]);

  SavedCredentials? credentials;

  @override
  Future<SavedCredentials?> read() async => credentials;

  @override
  Future<void> write(SavedCredentials value) async {
    credentials = value;
  }

  @override
  Future<void> clear() async {
    credentials = null;
  }
}

/// Auth repository double. The startup heartbeat defaults to success so shell
/// tests can reach the main interface without a network.
class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({this.heartbeatSucceeds = true})
    : super(client: ApiClient());

  final bool heartbeatSucceeds;

  @override
  Future<void> heartbeat({
    required ServerConfig config,
    required String token,
    ErrorLogContext? logContext,
  }) async {
    if (!heartbeatSucceeds) {
      throw const AppException(AppErrorType.timeout);
    }
  }
}

/// In-memory notebook service for widget tests.
class FakeVocabularyNotebookService extends VocabularyNotebookService {
  FakeVocabularyNotebookService({List<Notebook> notebooks = const []})
    : notebooks = List<Notebook>.of(notebooks),
      super(repository: VocabularyNotebookRepository(client: ApiClient()));

  final List<Notebook> notebooks;
  final Map<int, Set<int>> wordAssociations = <int, Set<int>>{};

  int _nextId() {
    var maxId = 0;
    for (final notebook in notebooks) {
      if (notebook.id > maxId) {
        maxId = notebook.id;
      }
    }
    return maxId + 1;
  }

  @override
  Future<List<Notebook>> list(AuthSession session) async {
    return List<Notebook>.unmodifiable(notebooks);
  }

  @override
  Future<List<Notebook>> searchByTag(AuthSession session, String tag) async {
    return notebooks.where((notebook) => notebook.tags.contains(tag)).toList();
  }

  @override
  Future<void> create({
    required AuthSession session,
    required String name,
    String? note,
    List<String> tags = const <String>[],
  }) async {
    notebooks.add(Notebook(id: _nextId(), name: name, note: note, tags: tags));
  }

  @override
  Future<void> update({
    required AuthSession session,
    required Notebook notebook,
    required String name,
    String? note,
  }) async {
    final index = notebooks.indexWhere((item) => item.id == notebook.id);
    if (index < 0) {
      return;
    }
    final current = notebooks[index];
    notebooks[index] = Notebook(
      id: current.id,
      name: name,
      note: note,
      tags: current.tags,
    );
  }

  @override
  Future<void> delete({
    required AuthSession session,
    required Notebook notebook,
  }) async {
    notebooks.removeWhere((item) => item.id == notebook.id && !item.isVirtual);
  }

  @override
  Future<void> addWord({
    required AuthSession session,
    required int wordId,
    required int notebookId,
  }) async {
    if (notebookId == -1) {
      throw const AppException(
        AppErrorType.api,
        message: 'Virtual default notebook cannot be an association target',
      );
    }
    wordAssociations.putIfAbsent(wordId, () => <int>{}).add(notebookId);
  }

  @override
  Future<void> removeWord({
    required AuthSession session,
    required int wordId,
    required int notebookId,
  }) async {
    if (notebookId == -1) {
      throw const AppException(
        AppErrorType.api,
        message: 'Virtual default notebook cannot be an association target',
      );
    }
    wordAssociations[wordId]?.remove(notebookId);
  }

  @override
  Future<List<BatchDeleteFailure>> deleteBatch({
    required AuthSession session,
    required Iterable<int> ids,
  }) async {
    final filtered = ids.where((id) => id != -1).toSet();
    notebooks.removeWhere(
      (notebook) => !notebook.isVirtual && filtered.contains(notebook.id),
    );
    return const <BatchDeleteFailure>[];
  }
}

/// In-memory word service for widget tests.
class FakeWordService extends WordService {
  FakeWordService({List<Word> words = const []})
    : words = List<Word>.of(words),
      super(repository: WordRepository(client: ApiClient()));

  final List<Word> words;

  int _nextId() {
    var maxId = 0;
    for (final word in words) {
      if (word.id > maxId) {
        maxId = word.id;
      }
    }
    return maxId + 1;
  }

  @override
  Future<WordSearchResult> wordsOf(AuthSession session, int notebookId) async {
    return WordSearchResult(
      words: List<Word>.unmodifiable(words),
      messages: const <ApiMessage>[],
    );
  }

  @override
  Future<WordSearchResult> search(AuthSession session, String query) async {
    final normalized = query.toLowerCase();
    final matches = words.where((word) {
      final kannji = word.kannji?.toLowerCase() ?? '';
      return kannji.contains(normalized) ||
          word.kana.toLowerCase().contains(normalized) ||
          word.meaning.toLowerCase().contains(normalized);
    }).toList();
    return WordSearchResult(words: matches, messages: const <ApiMessage>[]);
  }

  @override
  Future<int?> create({
    required AuthSession session,
    required String? kannji,
    required String kana,
    required int? akusennto,
    required String meaning,
    String? note,
  }) async {
    final id = _nextId();
    words.add(
      Word(
        id: id,
        kannji: kannji,
        kana: kana,
        akusennto: akusennto,
        meaning: meaning,
        note: note,
      ),
    );
    return id;
  }

  @override
  Future<int> findCreatedWordId({
    required AuthSession session,
    required String? kannji,
    required String kana,
    required int? akusennto,
    required String meaning,
    String? note,
  }) async {
    final normalizedKannji = _normalize(kannji);
    final normalizedKana = kana.trim();
    final normalizedMeaning = meaning.trim();
    final normalizedNote = _normalize(note);
    final matches = words.where((word) {
      return _normalize(word.kannji) == normalizedKannji &&
          word.kana.trim() == normalizedKana &&
          word.meaning.trim() == normalizedMeaning &&
          _normalize(word.note) == normalizedNote &&
          word.akusennto == akusennto;
    }).toList();
    if (matches.isEmpty) {
      throw const AppException(
        AppErrorType.invalidResponse,
        message: 'Created word could not be located after create',
      );
    }
    matches.sort((a, b) => b.id.compareTo(a.id));
    return matches.first.id;
  }

  String? _normalize(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<void> update({
    required AuthSession session,
    required int id,
    required String? kannji,
    required String kana,
    required int? akusennto,
    required String meaning,
    String? note,
  }) async {
    final index = words.indexWhere((word) => word.id == id);
    if (index < 0) {
      return;
    }
    final current = words[index];
    words[index] = Word(
      id: current.id,
      kannji: kannji,
      kana: kana,
      akusennto: akusennto,
      meaning: meaning,
      note: note,
      vocabularynotebooks: current.vocabularynotebooks,
    );
  }

  @override
  Future<void> delete({required AuthSession session, required int id}) async {
    words.removeWhere((word) => word.id == id);
  }

  @override
  Future<List<BatchDeleteFailure>> deleteBatch({
    required AuthSession session,
    required Iterable<int> ids,
  }) async {
    final filtered = ids.toSet();
    words.removeWhere((word) => filtered.contains(word.id));
    return const <BatchDeleteFailure>[];
  }
}
