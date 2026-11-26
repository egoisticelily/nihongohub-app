import '../../core/constants/app_constants.dart';
import '../../data/models/auth/auth_session.dart';
import '../../data/models/word/word_search_result.dart';
import 'word_service.dart';

/// In-memory cache for notebook word lists.
///
/// - A normal notebook result is cached by its id after the first request.
/// - Once the virtual default notebook (`id: -1`) has been requested, all words
///   are considered available; other notebooks are derived from that list
///   without an extra request.
/// - A manual refresh fetches the requested notebook again.
/// - The cache belongs to one login session (token + server) and is reset when
///   either changes or [clear] is called after a mutation.
class NotebookWordsCache {
  NotebookWordsCache(this._wordService);

  final WordService _wordService;
  final Map<int, WordSearchResult> _results = <int, WordSearchResult>{};
  String? _sessionKey;
  int _generation = 0;
  bool _hasAllWords = false;

  Future<WordSearchResult> load({
    required AuthSession session,
    required int notebookId,
    bool refresh = false,
  }) async {
    _ensureSession(session);

    if (refresh) {
      final generation = _generation;
      final result = await _wordService.wordsOf(session, notebookId);
      if (generation == _generation) {
        _store(notebookId, result);
      }
      return result;
    }

    final cached = _results[notebookId];
    if (cached != null) {
      return cached;
    }

    if (notebookId != AppConstants.kDefaultNotebookId && _hasAllWords) {
      final all = _results[AppConstants.kDefaultNotebookId];
      if (all != null) {
        final derived = WordSearchResult(
          words: all.words
              .where(
                (word) => word.vocabularynotebooks.any(
                  (notebook) => notebook.id == notebookId,
                ),
              )
              .toList(),
          messages: all.messages,
        );
        _results[notebookId] = derived;
        return derived;
      }
    }

    final generation = _generation;
    final result = await _wordService.wordsOf(session, notebookId);
    if (generation == _generation) {
      _store(notebookId, result);
    }
    return result;
  }

  /// Removes all cached notebook results and the "all words" flag.
  void clear() {
    _results.clear();
    _hasAllWords = false;
    _generation++;
  }

  void _ensureSession(AuthSession session) {
    final key = '${session.token}|${session.serverIdentity}';
    if (_sessionKey != key) {
      _sessionKey = key;
      _results.clear();
      _hasAllWords = false;
      _generation++;
    }
  }

  void _store(int notebookId, WordSearchResult result) {
    if (notebookId == AppConstants.kDefaultNotebookId) {
      // The default notebook contains every word; normal notebook caches are
      // no longer needed and can be derived from this result.
      _results.removeWhere((id, _) => id != AppConstants.kDefaultNotebookId);
      _results[notebookId] = result;
      _hasAllWords = true;
      return;
    }
    _results[notebookId] = result;
  }
}
