import '../../core/constants/api_constants.dart';
import '../../core/errors/api_error_code.dart';
import '../../core/errors/app_exception.dart';
import '../../core/logging/error_reporter.dart';
import '../../core/network/api_client.dart';
import '../../core/network/request_builder.dart';
import '../models/auth/auth_session.dart';
import '../models/common/batch_delete_failure.dart';
import '../models/word/word_search_result.dart';

/// Calls the NihongoHub word endpoints.
///
/// Word reads always carry a notebook id. There is no repository method that
/// fetches all words without a notebook context.
class WordRepository {
  WordRepository({required ApiClient client, ErrorReporter? errorReporter})
    : _client = client,
      _errorReporter = errorReporter;

  final ApiClient _client;
  final ErrorReporter? _errorReporter;

  Future<WordSearchResult> searchByNotebook(
    AuthSession session,
    int notebookId,
  ) {
    return _fetchWords(
      session: session,
      path: ApiConstants.wordsSearchByNotebook,
      data: <String, Object?>{'id': notebookId},
      notebookId: notebookId,
    );
  }

  Future<WordSearchResult> search(AuthSession session, String query) {
    return _fetchWords(
      session: session,
      path: ApiConstants.wordsSearch,
      data: <String, Object?>{'query': query.trim()},
    );
  }

  Future<WordSearchResult> _fetchWords({
    required AuthSession session,
    required String path,
    required Map<String, Object?> data,
    int? notebookId,
  }) async {
    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: path,
      body: RequestBuilder.withToken(session.token, data: data),
      logContext: session.errorLogContext,
      notebookId: notebookId,
    );
    try {
      response.ensureSuccess();
      return WordSearchResult.fromJson(response.requireDataMap());
    } on AppException catch (error) {
      throw await logApiFailure(
        reporter: _errorReporter,
        error: error,
        operation: 'words.fetch',
        endpoint: path,
        context: session.errorLogContext,
        notebookId: notebookId,
      );
    }
  }

  /// Creates a word and returns its id when the backend includes one.
  ///
  /// The documented response has no `data`, so callers that need the id must
  /// fall back to a follow-up search.
  Future<int?> create({
    required AuthSession session,
    required String? kannji,
    required String kana,
    required int? akusennto,
    required String meaning,
    String? note,
  }) async {
    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: ApiConstants.wordsCreate,
      body: RequestBuilder.withToken(
        session.token,
        data: <String, Object?>{
          'kannji': kannji,
          'kana': kana,
          'akusennto': akusennto,
          'meaning': meaning,
          'note': note,
        },
      ),
      logContext: session.errorLogContext,
    );
    response.ensureSuccess();
    final data = response.data;
    if (data is Map) {
      final id = data['id'];
      if (id is int) {
        return id;
      }
    }
    return null;
  }

  Future<void> update({
    required AuthSession session,
    required int id,
    required String? kannji,
    required String kana,
    required int? akusennto,
    required String meaning,
    String? note,
  }) async {
    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: ApiConstants.wordsUpdate,
      body: RequestBuilder.withToken(
        session.token,
        data: <String, Object?>{
          'id': id,
          'kannji': kannji,
          'kana': kana,
          'akusennto': akusennto,
          'meaning': meaning,
          'note': note,
        },
      ),
      logContext: session.errorLogContext,
      wordId: id,
    );
    response.ensureSuccess();
  }

  Future<void> delete({required AuthSession session, required int id}) async {
    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: ApiConstants.wordsDelete,
      body: RequestBuilder.withToken(
        session.token,
        data: <String, Object?>{'id': id},
      ),
      logContext: session.errorLogContext,
      wordId: id,
    );
    response.ensureSuccess();
  }

  Future<List<BatchDeleteFailure>> deleteBatch({
    required AuthSession session,
    required Iterable<int> ids,
  }) async {
    final filtered = ids.toSet().toList();
    if (filtered.isEmpty) {
      return const <BatchDeleteFailure>[];
    }

    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: ApiConstants.wordsDeleteBatch,
      body: RequestBuilder.withToken(
        session.token,
        data: <String, Object?>{
          'words': filtered.map((id) => <String, Object?>{'id': id}).toList(),
        },
      ),
      logContext: session.errorLogContext,
    );

    if (response.isSuccessful) {
      return const <BatchDeleteFailure>[];
    }
    if (response.code == ApiErrorCode.internalError) {
      final failures = BatchDeleteFailure.listFromResponseData(response.data);
      if (failures.isNotEmpty) {
        return failures;
      }
    }
    response.ensureSuccess();
    return const <BatchDeleteFailure>[];
  }
}
