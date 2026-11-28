import '../../core/errors/api_error_code.dart';
import '../../core/errors/app_exception.dart';
import '../../core/logging/error_reporter.dart';
import '../../data/models/auth/auth_session.dart';
import '../../data/models/common/batch_delete_failure.dart';
import '../../data/models/word/word_search_result.dart';
import '../../data/repositories/word_repository.dart';

/// Word business rules. Words are global entities; no notebook association
/// create/remove/move operation is exposed.
class WordService {
  WordService({
    required WordRepository repository,
    ErrorReporter? errorReporter,
  }) : _repository = repository,
       _errorReporter = errorReporter;

  final WordRepository _repository;
  final ErrorReporter? _errorReporter;

  /// Fetches words for a notebook. The id is required and may be `-1` for the
  /// backend-provided virtual notebook.
  Future<WordSearchResult> wordsOf(AuthSession session, int notebookId) {
    return _repository.searchByNotebook(session, notebookId);
  }

  /// Global keyword search. It is not scoped to a notebook.
  Future<WordSearchResult> search(AuthSession session, String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      throw const AppException(
        AppErrorType.api,
        apiCode: ApiErrorCode.invalidParameter,
        message: 'Search query is empty',
      );
    }
    return _repository.search(session, trimmed);
  }

  Future<int?> create({
    required AuthSession session,
    required String? kannji,
    required String kana,
    required int? akusennto,
    required String meaning,
    String? note,
  }) {
    final normalizedKana = kana.trim();
    final normalizedMeaning = meaning.trim();
    _validateRequired(normalizedKana, normalizedMeaning);
    return _repository.create(
      session: session,
      kannji: _normalizeOptional(kannji),
      kana: normalizedKana,
      akusennto: akusennto,
      meaning: normalizedMeaning,
      note: _normalizeOptional(note),
    );
  }

  /// Locates a word created immediately before this call.
  ///
  /// `/words/create` does not return an id, so the new word is found with a
  /// global search for the most specific field and an exact comparison of every
  /// editable field. The highest matching id wins.
  Future<int> findCreatedWordId({
    required AuthSession session,
    required String? kannji,
    required String kana,
    required int? akusennto,
    required String meaning,
    String? note,
  }) async {
    final normalizedKannji = _normalizeOptional(kannji);
    final normalizedKana = kana.trim();
    final normalizedMeaning = meaning.trim();
    final normalizedNote = _normalizeOptional(note);
    final query = normalizedKannji ?? normalizedKana;
    final result = await _repository.search(session, query);

    final matches = result.words.where((word) {
      return _normalizeOptional(word.kannji) == normalizedKannji &&
          word.kana.trim() == normalizedKana &&
          word.meaning.trim() == normalizedMeaning &&
          _normalizeOptional(word.note) == normalizedNote &&
          word.akusennto == akusennto;
    }).toList();

    if (matches.isEmpty) {
      const error = AppException(
        AppErrorType.invalidResponse,
        message: 'Created word could not be located after create',
      );
      throw await logApiFailure(
        reporter: _errorReporter,
        error: error,
        operation: 'words.locate_created',
        context: session.errorLogContext,
      );
    }

    matches.sort((a, b) => b.id.compareTo(a.id));
    return matches.first.id;
  }

  /// Creates a word and returns its id, searching after create when the response
  /// does not include one.
  Future<int> createAndResolve({
    required AuthSession session,
    required String? kannji,
    required String kana,
    required int? akusennto,
    required String meaning,
    String? note,
  }) async {
    final createdId = await create(
      session: session,
      kannji: kannji,
      kana: kana,
      akusennto: akusennto,
      meaning: meaning,
      note: note,
    );
    if (createdId != null) {
      return createdId;
    }
    return findCreatedWordId(
      session: session,
      kannji: kannji,
      kana: kana,
      akusennto: akusennto,
      meaning: meaning,
      note: note,
    );
  }

  Future<void> update({
    required AuthSession session,
    required int id,
    required String? kannji,
    required String kana,
    required int? akusennto,
    required String meaning,
    String? note,
  }) {
    final normalizedKana = kana.trim();
    final normalizedMeaning = meaning.trim();
    _validateRequired(normalizedKana, normalizedMeaning);
    return _repository.update(
      session: session,
      id: id,
      kannji: _normalizeOptional(kannji),
      kana: normalizedKana,
      akusennto: akusennto,
      meaning: normalizedMeaning,
      note: _normalizeOptional(note),
    );
  }

  Future<void> delete({required AuthSession session, required int id}) {
    return _repository.delete(session: session, id: id);
  }

  Future<List<BatchDeleteFailure>> deleteBatch({
    required AuthSession session,
    required Iterable<int> ids,
  }) {
    final filtered = ids.toSet().toList();
    if (filtered.isEmpty) {
      return Future.value(const <BatchDeleteFailure>[]);
    }
    return _repository.deleteBatch(session: session, ids: filtered);
  }

  void _validateRequired(String kana, String meaning) {
    if (kana.isEmpty || meaning.isEmpty) {
      throw const AppException(
        AppErrorType.api,
        apiCode: ApiErrorCode.invalidParameter,
        message: 'Word kana or meaning is empty',
      );
    }
  }

  String? _normalizeOptional(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
