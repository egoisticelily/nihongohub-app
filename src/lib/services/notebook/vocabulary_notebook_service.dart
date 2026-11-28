import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../data/models/auth/auth_session.dart';
import '../../data/models/common/batch_delete_failure.dart';
import '../../data/models/notebook/notebook.dart';
import '../../data/repositories/vocabulary_notebook_repository.dart';

/// Notebook business rules, including the virtual default notebook guard.
class VocabularyNotebookService {
  VocabularyNotebookService({required VocabularyNotebookRepository repository})
    : _repository = repository;

  final VocabularyNotebookRepository _repository;

  Future<List<Notebook>> list(AuthSession session) {
    return _repository.list(session);
  }

  Future<List<Notebook>> searchByTag(AuthSession session, String tag) {
    return _repository.searchByTag(session, tag.trim());
  }

  Future<void> create({
    required AuthSession session,
    required String name,
    String? note,
    List<String> tags = const <String>[],
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const AppException(
        AppErrorType.api,
        message: 'Notebook name is empty',
      );
    }
    return _repository.create(
      session: session,
      name: trimmedName,
      note: _normalizeOptional(note),
      tags: tags,
    );
  }

  /// Updates the user-editable name and note. Tags are system-maintained and
  /// preserved from [notebook].
  Future<void> update({
    required AuthSession session,
    required Notebook notebook,
    required String name,
    required String? note,
  }) {
    _ensureEditable(notebook);
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const AppException(
        AppErrorType.api,
        message: 'Notebook name is empty',
      );
    }
    return _repository.update(
      session: session,
      notebook: notebook,
      name: trimmedName,
      note: _normalizeOptional(note),
    );
  }

  Future<void> delete({
    required AuthSession session,
    required Notebook notebook,
  }) {
    _ensureEditable(notebook);
    return _repository.delete(session: session, notebook: notebook);
  }

  Future<List<BatchDeleteFailure>> deleteBatch({
    required AuthSession session,
    required Iterable<int> ids,
  }) {
    final filtered = ids
        .where((id) => id != AppConstants.kDefaultNotebookId)
        .toSet()
        .toList();
    if (filtered.isEmpty) {
      return Future.value(const <BatchDeleteFailure>[]);
    }
    return _repository.deleteBatch(session: session, ids: filtered);
  }

  /// Adds an existing word to a real notebook. The default notebook cannot be
  /// a target, so it is rejected before any request is sent.
  Future<void> addWord({
    required AuthSession session,
    required int wordId,
    required int notebookId,
  }) async {
    _ensureAssociationTarget(notebookId);
    await _repository.addWord(
      session: session,
      wordId: wordId,
      notebookId: notebookId,
    );
  }

  /// Removes a word association from a real notebook without deleting the
  /// word itself.
  Future<void> removeWord({
    required AuthSession session,
    required int wordId,
    required int notebookId,
  }) async {
    _ensureAssociationTarget(notebookId);
    await _repository.removeWord(
      session: session,
      wordId: wordId,
      notebookId: notebookId,
    );
  }

  void _ensureAssociationTarget(int notebookId) {
    if (notebookId == AppConstants.kDefaultNotebookId) {
      throw const AppException(
        AppErrorType.api,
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

  String? _normalizeOptional(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
