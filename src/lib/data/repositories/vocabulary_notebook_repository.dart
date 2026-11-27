import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/api_error_code.dart';
import '../../core/errors/app_exception.dart';
import '../../core/logging/error_reporter.dart';
import '../../core/network/api_client.dart';
import '../../core/network/request_builder.dart';
import '../models/auth/auth_session.dart';
import '../models/common/batch_delete_failure.dart';
import '../models/notebook/notebook.dart';

/// Calls the NihongoHub vocabulary-notebook endpoints.
class VocabularyNotebookRepository {
  VocabularyNotebookRepository({
    required ApiClient client,
    ErrorReporter? errorReporter,
  }) : _client = client,
       _errorReporter = errorReporter;

  final ApiClient _client;
  final ErrorReporter? _errorReporter;

  Future<List<Notebook>> list(AuthSession session) {
    return _fetchNotebooks(
      session: session,
      path: ApiConstants.notebooksList,
      data: const <String, Object?>{},
    );
  }

  Future<List<Notebook>> searchByTag(AuthSession session, String tag) {
    return _fetchNotebooks(
      session: session,
      path: ApiConstants.notebooksSearchByTag,
      data: <String, Object?>{'tag': tag},
    );
  }

  Future<List<Notebook>> _fetchNotebooks({
    required AuthSession session,
    required String path,
    required Map<String, Object?> data,
  }) async {
    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: path,
      body: RequestBuilder.withToken(session.token, data: data),
      logContext: session.errorLogContext,
    );
    try {
      response.ensureSuccess();

      final rawList = response.requireDataMap()['vocabularyNotebookList'];
      if (rawList is! List) {
        throw const AppException(
          AppErrorType.invalidResponse,
          message: 'Notebook list response is missing vocabularyNotebookList',
        );
      }

      return rawList.map((raw) {
        if (raw is! Map) {
          throw const AppException(
            AppErrorType.invalidResponse,
            message: 'Notebook list contains a non-object item',
          );
        }
        return Notebook.fromJson(Map<String, dynamic>.from(raw));
      }).toList();
    } on AppException catch (error) {
      throw await logApiFailure(
        reporter: _errorReporter,
        error: error,
        operation: 'notebooks.fetch',
        endpoint: path,
        context: session.errorLogContext,
      );
    }
  }

  Future<void> create({
    required AuthSession session,
    required String name,
    String? note,
    List<String> tags = const <String>[],
  }) async {
    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: ApiConstants.notebooksCreate,
      body: RequestBuilder.withToken(
        session.token,
        data: <String, Object?>{'name': name, 'note': note, 'tags': tags},
      ),
      logContext: session.errorLogContext,
    );
    response.ensureSuccess();
  }

  Future<void> update({
    required AuthSession session,
    required Notebook notebook,
    required String name,
    required String? note,
  }) async {
    _ensureEditable(notebook);
    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: ApiConstants.notebooksUpdate,
      body: RequestBuilder.withToken(
        session.token,
        data: <String, Object?>{
          'id': notebook.id,
          'name': name,
          'note': note,
          'tags': notebook.tags,
        },
      ),
      logContext: session.errorLogContext,
      notebookId: notebook.id,
    );
    response.ensureSuccess();
  }

  Future<void> delete({
    required AuthSession session,
    required Notebook notebook,
  }) async {
    _ensureEditable(notebook);
    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: ApiConstants.notebooksDelete,
      body: RequestBuilder.withToken(
        session.token,
        data: <String, Object?>{'id': notebook.id},
      ),
      logContext: session.errorLogContext,
      notebookId: notebook.id,
    );
    response.ensureSuccess();
  }

  Future<List<BatchDeleteFailure>> deleteBatch({
    required AuthSession session,
    required Iterable<int> ids,
  }) async {
    final filtered = ids
        .where((id) => id != AppConstants.kDefaultNotebookId)
        .toSet()
        .toList();
    if (filtered.isEmpty) {
      return const <BatchDeleteFailure>[];
    }

    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: ApiConstants.notebooksDeleteBatch,
      body: RequestBuilder.withToken(
        session.token,
        data: <String, Object?>{
          'notebooks': filtered
              .map((id) => <String, Object?>{'id': id})
              .toList(),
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

  /// Associates an existing word with a real notebook.
  ///
  /// The backend returns `1004` when the association already exists. The
  /// virtual default notebook (`id: -1`) is never a valid target.
  Future<void> addWord({
    required AuthSession session,
    required int wordId,
    required int notebookId,
  }) {
    _ensureAssociationTarget(notebookId);
    return _postAssociation(
      session: session,
      path: ApiConstants.notebooksAddWord,
      wordId: wordId,
      notebookId: notebookId,
    );
  }

  /// Removes the association only; the word itself is not deleted.
  ///
  /// The backend treats a missing association as success (idempotent).
  Future<void> removeWord({
    required AuthSession session,
    required int wordId,
    required int notebookId,
  }) {
    _ensureAssociationTarget(notebookId);
    return _postAssociation(
      session: session,
      path: ApiConstants.notebooksRemoveWord,
      wordId: wordId,
      notebookId: notebookId,
    );
  }

  Future<void> _postAssociation({
    required AuthSession session,
    required String path,
    required int wordId,
    required int notebookId,
  }) async {
    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: path,
      body: RequestBuilder.withToken(
        session.token,
        data: <String, Object?>{
          'wordid': wordId,
          'vocabularynotebookid': notebookId,
        },
      ),
      logContext: session.errorLogContext,
      wordId: wordId,
      notebookId: notebookId,
    );
    response.ensureSuccess();
  }

  void _ensureAssociationTarget(int notebookId) {
    if (notebookId == AppConstants.kDefaultNotebookId) {
      throw const AppException(
        AppErrorType.api,
        apiCode: ApiErrorCode.invalidParameter,
        message: 'Virtual default notebook cannot be an association target',
      );
    }
  }

  void _ensureEditable(Notebook notebook) {
    if (notebook.isVirtual) {
      throw const AppException(
        AppErrorType.api,
        message: 'Virtual default notebook is read-only',
      );
    }
  }
}
