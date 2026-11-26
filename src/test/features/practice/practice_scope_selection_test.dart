import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/data/models/word/word.dart';
import 'package:nihongohub_app/features/practice/presentation/controllers/practice_scope_selection.dart';

Word _word(int id) => Word(id: id, kana: 'あ$id', meaning: 'm$id');

const _notebookA = 1;
const _notebookB = 2;

void main() {
  late PracticeScopeSelection selection;

  setUp(() => selection = PracticeScopeSelection());

  test('starts empty', () {
    expect(selection.isEmpty, isTrue);
    expect(selection.count, 0);
  });

  test('toggle selects and deselects a word', () {
    final word = _word(1);

    selection.toggle(word);
    expect(selection.isSelected(1), isTrue);
    expect(selection.words, [word]);

    selection.toggle(word);
    expect(selection.isSelected(1), isFalse);
    expect(selection.isEmpty, isTrue);
  });

  test('a word shared by two notebooks is selected only once', () {
    selection
      ..registerNotebook(_notebookA, [_word(1), _word(2)])
      ..registerNotebook(_notebookB, [_word(2), _word(3)]);

    selection
      ..setNotebook(_notebookA, selected: true)
      ..setNotebook(_notebookB, selected: true);

    expect(selection.count, 3);
    expect(selection.words.map((w) => w.id), unorderedEquals([1, 2, 3]));
    expect(selection.isNotebookFullySelected(_notebookA), isTrue);
    expect(selection.isNotebookFullySelected(_notebookB), isTrue);
  });

  test(
    'cancelling a whole notebook keeps words covered by another whole one',
    () {
      selection
        ..registerNotebook(_notebookA, [_word(1), _word(2)])
        ..registerNotebook(_notebookB, [_word(2), _word(3)]);

      selection
        ..setNotebook(_notebookA, selected: true)
        ..setNotebook(_notebookB, selected: true)
        ..setNotebook(_notebookA, selected: false);

      // Word 2 stays because notebook B is still fully selected.
      expect(selection.words.map((w) => w.id), unorderedEquals([2, 3]));
      expect(selection.isNotebookFullySelected(_notebookB), isTrue);
      expect(selection.isNotebookFullySelected(_notebookA), isFalse);
    },
  );

  test(
    'cancelling a whole notebook removes words no other notebook covers',
    () {
      selection.registerNotebook(_notebookA, [_word(1), _word(2)]);

      selection
        ..setNotebook(_notebookA, selected: true)
        ..setNotebook(_notebookA, selected: false);

      expect(selection.isEmpty, isTrue);
    },
  );

  test('a notebook is fully selected only when every word is chosen', () {
    selection.registerNotebook(_notebookA, [_word(1), _word(2)]);

    expect(selection.isNotebookFullySelected(_notebookA), isFalse);

    selection.toggle(_word(1));
    expect(selection.isNotebookFullySelected(_notebookA), isFalse);

    selection.toggle(_word(2));
    expect(selection.isNotebookFullySelected(_notebookA), isTrue);
  });

  test('an empty or unregistered notebook is never fully selected', () {
    selection.registerNotebook(_notebookA, []);
    expect(selection.isNotebookFullySelected(_notebookA), isFalse);
    expect(selection.isNotebookFullySelected(99), isFalse);
  });

  test('setInitial restores a previous selection', () {
    selection.toggle(_word(9));
    selection.setInitial([_word(1), _word(2)]);

    expect(selection.words.map((w) => w.id), unorderedEquals([1, 2]));
  });

  test('clear removes everything', () {
    selection
      ..registerNotebook(_notebookA, [_word(1), _word(2)])
      ..setNotebook(_notebookA, selected: true)
      ..clear();

    expect(selection.isEmpty, isTrue);
    expect(selection.isNotebookFullySelected(_notebookA), isFalse);
  });

  test('notifies listeners on changes', () {
    var notifications = 0;
    selection.addListener(() => notifications++);
    selection.registerNotebook(_notebookA, [_word(2)]);

    selection.toggle(_word(1));
    selection.setNotebook(_notebookA, selected: true);
    selection.clear();

    expect(notifications, 3);
  });
}
