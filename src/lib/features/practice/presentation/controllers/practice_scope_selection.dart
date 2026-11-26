import 'package:flutter/foundation.dart';

import '../../../../data/models/word/word.dart';

/// Selection state shared across every notebook in the scope page.
///
/// A word can live in several notebooks; its checked state is keyed by word id
/// so checking it in one notebook checks it everywhere.
class PracticeScopeSelection extends ChangeNotifier {
  PracticeScopeSelection({List<Word> initial = const <Word>[]})
    : _selected = <int, Word>{for (final word in initial) word.id: word};

  final Map<int, Word> _selected;

  /// Words of each notebook the page has loaded, keyed by notebook id.
  final Map<int, List<Word>> _notebookWords = <int, List<Word>>{};

  List<Word> get words => _selected.values.toList(growable: false);

  int get count => _selected.length;

  bool isSelected(int wordId) => _selected.containsKey(wordId);

  bool get isEmpty => _selected.isEmpty;

  /// Restores a selection previously made on this page.
  void setInitial(List<Word> words) {
    _selected
      ..clear()
      ..addEntries(words.map((word) => MapEntry(word.id, word)));
    notifyListeners();
  }

  /// Tells the selection which words a notebook contains, so that cancelling
  /// a whole notebook can keep words still covered by another whole notebook.
  void registerNotebook(int notebookId, List<Word> words) {
    _notebookWords[notebookId] = words;
  }

  void toggle(Word word) {
    if (_selected.containsKey(word.id)) {
      _selected.remove(word.id);
    } else {
      _selected[word.id] = word;
    }
    notifyListeners();
  }

  /// Selects or clears every word of one notebook.
  ///
  /// Clearing keeps a word that another fully selected notebook also contains,
  /// because cancelling this notebook does not mean cancelling that one.
  void setNotebook(int notebookId, {required bool selected}) {
    final words = _notebookWords[notebookId] ?? const <Word>[];
    if (selected) {
      for (final word in words) {
        _selected[word.id] = word;
      }
    } else {
      final keptByOthers = _wordIdsOfOtherWholeNotebooks(notebookId);
      for (final word in words) {
        if (!keptByOthers.contains(word.id)) {
          _selected.remove(word.id);
        }
      }
    }
    notifyListeners();
  }

  bool isNotebookFullySelected(int notebookId) {
    final words = _notebookWords[notebookId];
    if (words == null || words.isEmpty) {
      return false;
    }
    return words.every((word) => _selected.containsKey(word.id));
  }

  void clear() {
    if (_selected.isEmpty) {
      return;
    }
    _selected.clear();
    notifyListeners();
  }

  Set<int> _wordIdsOfOtherWholeNotebooks(int excludedNotebookId) {
    final ids = <int>{};
    for (final entry in _notebookWords.entries) {
      if (entry.key != excludedNotebookId &&
          isNotebookFullySelected(entry.key)) {
        ids.addAll(entry.value.map((word) => word.id));
      }
    }
    return ids;
  }
}
