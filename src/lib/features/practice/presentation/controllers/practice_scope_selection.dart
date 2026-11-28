import 'package:flutter/foundation.dart';

import '../../../../data/models/word/word.dart';

/// Selection state shared across every notebook in the scope page.
///
/// Whole-notebook selection is tracked explicitly, separately from individual
/// words. This matters when one notebook happens to contain every word: the
/// default notebook must not appear "selected as a whole" just because another
/// notebook's selection covered its words.
class PracticeScopeSelection extends ChangeNotifier {
  PracticeScopeSelection({List<Word> initial = const <Word>[]})
    : _individualWords = <int, Word>{for (final word in initial) word.id: word};

  /// Words explicitly checked by the user.
  final Map<int, Word> _individualWords;

  /// Notebooks explicitly selected with "select whole notebook".
  final Set<int> _wholeNotebooks = <int>{};

  /// Words excluded from a whole-notebook selection by unchecking them.
  final Set<int> _excludedWords = <int>{};

  /// Words of each notebook the page has loaded, keyed by notebook id.
  final Map<int, List<Word>> _notebookWords = <int, List<Word>>{};

  List<Word> get words => _effectiveWords().values.toList(growable: false);

  int get count => _effectiveWords().length;

  bool get isEmpty => count == 0;

  bool isSelected(int wordId) {
    if (_excludedWords.contains(wordId)) {
      return false;
    }
    if (_individualWords.containsKey(wordId)) {
      return true;
    }
    for (final notebookId in _wholeNotebooks) {
      final words = _notebookWords[notebookId];
      if (words != null && words.any((word) => word.id == wordId)) {
        return true;
      }
    }
    return false;
  }

  /// True only when the user explicitly selected the whole notebook.
  ///
  /// It is deliberately not derived from every word being checked, so selecting
  /// a notebook that contains all words does not mark other notebooks as
  /// selected.
  bool isNotebookFullySelected(int notebookId) =>
      _wholeNotebooks.contains(notebookId);

  /// Restores a previous selection as individual words.
  void setInitial(List<Word> words) {
    _individualWords
      ..clear()
      ..addEntries(words.map((word) => MapEntry(word.id, word)));
    _wholeNotebooks.clear();
    _excludedWords.clear();
    notifyListeners();
  }

  /// Tells the selection which words a notebook contains.
  void registerNotebook(int notebookId, List<Word> words) {
    _notebookWords[notebookId] = words;
  }

  void toggle(Word word) {
    if (isSelected(word.id)) {
      _individualWords.remove(word.id);
      _excludedWords.add(word.id);
    } else {
      _excludedWords.remove(word.id);
      _individualWords[word.id] = word;
    }
    notifyListeners();
  }

  /// Selects or clears one notebook as a whole.
  ///
  /// Selecting clears exclusions for that notebook's words. Clearing only drops
  /// the whole-notebook flag: individually selected words stay, and words
  /// covered by another whole notebook stay.
  void setNotebook(int notebookId, {required bool selected}) {
    if (selected) {
      _wholeNotebooks.add(notebookId);
      final words = _notebookWords[notebookId] ?? const <Word>[];
      for (final word in words) {
        _excludedWords.remove(word.id);
      }
    } else {
      _wholeNotebooks.remove(notebookId);
    }
    notifyListeners();
  }

  void clear() {
    if (isEmpty && _wholeNotebooks.isEmpty && _individualWords.isEmpty) {
      return;
    }
    _individualWords.clear();
    _wholeNotebooks.clear();
    _excludedWords.clear();
    notifyListeners();
  }

  Map<int, Word> _effectiveWords() {
    final result = <int, Word>{};
    for (final notebookId in _wholeNotebooks) {
      for (final word in _notebookWords[notebookId] ?? const <Word>[]) {
        if (!_excludedWords.contains(word.id)) {
          result[word.id] = word;
        }
      }
    }
    for (final entry in _individualWords.entries) {
      if (!_excludedWords.contains(entry.key)) {
        result[entry.key] = entry.value;
      }
    }
    return result;
  }
}
