import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/data/models/word/word.dart';
import 'package:nihongohub_app/services/practice/models/practice_direction.dart';
import 'package:nihongohub_app/services/practice/models/practice_question.dart';
import 'package:nihongohub_app/services/practice/question_generator.dart';

Word _word(int id, {String? kannji, String meaning = 'meaning'}) {
  return Word(id: id, kannji: kannji, kana: 'あ$id', meaning: meaning);
}

void main() {
  late QuestionGenerator generator;

  setUp(() => generator = QuestionGenerator());

  group('kanaKanji direction', () {
    test('only uses words that have a kanji spelling', () {
      final questions = generator.generate(
        words: [
          _word(1, kannji: '日本'),
          _word(2),
          _word(3, kannji: '   '),
          _word(4, kannji: '学校'),
        ],
        direction: PracticeDirection.kanaKanji,
        limit: null,
      );

      expect(questions.map((q) => q.word.id), unorderedEquals([1, 4]));
      expect(questions.every((q) => q.type.requiresKanji), isTrue);
      expect(questions.every((q) => q.isChoice), isFalse);
    });

    test('every question is one of the two input layouts', () {
      final words = [for (var id = 0; id < 40; id++) _word(id, kannji: '字$id')];
      final questions = generator.generate(
        words: words,
        direction: PracticeDirection.kanaKanji,
        limit: null,
      );

      expect(
        questions.every(
          (q) =>
              q.type == PracticeQuestionType.kanjiToKana ||
              q.type == PracticeQuestionType.kanaToKanji,
        ),
        isTrue,
      );
    });

    test('returns nothing when no word has a kanji', () {
      expect(
        generator.generate(
          words: [_word(1), _word(2)],
          direction: PracticeDirection.kanaKanji,
          limit: null,
        ),
        isEmpty,
      );
    });
  });

  group('meaningKana direction', () {
    test('uses every word and always builds choices', () {
      final questions = generator.generate(
        words: [
          _word(1, kannji: '日本'),
          _word(2),
        ],
        direction: PracticeDirection.meaningKana,
        limit: null,
      );

      expect(questions, hasLength(2));
      expect(questions.every((q) => q.isChoice), isTrue);
    });

    test('every question is one of the two choice layouts', () {
      final words = [for (var id = 0; id < 40; id++) _word(id)];
      final questions = generator.generate(
        words: words,
        direction: PracticeDirection.meaningKana,
        limit: null,
      );

      expect(
        questions.every(
          (q) =>
              q.type == PracticeQuestionType.kanaToMeaning ||
              q.type == PracticeQuestionType.meaningToKana,
        ),
        isTrue,
      );
    });

    test(
      'each question has exactly one correct choice and no duplicate labels',
      () {
        final words = [for (var id = 0; id < 8; id++) _word(id)];
        final questions = generator.generate(
          words: words,
          direction: PracticeDirection.meaningKana,
          limit: null,
        );

        for (final question in questions) {
          expect(question.choices.where((c) => c.isCorrect), hasLength(1));
          expect(question.choices.length, inInclusiveRange(2, 4));
          final labels = question.choices.map((c) => c.label).toList();
          expect(labels.toSet(), hasLength(labels.length));
          final ids = question.choices.map((c) => c.id).toList();
          expect(ids.toSet(), hasLength(ids.length));
          expect(
            question.choices.singleWhere((c) => c.isCorrect).label,
            question.correctAnswerText,
          );
        }
      },
    );

    test('excludes the answer from the distractors', () {
      final words = [
        _word(1, meaning: 'same'),
        _word(2, meaning: 'same'),
        _word(3, meaning: 'other'),
      ];
      final questions = generator.generate(
        words: words,
        direction: PracticeDirection.meaningKana,
        limit: null,
      );

      for (final question in questions) {
        if (question.type == PracticeQuestionType.kanaToMeaning) {
          final distractors = question.choices.where((c) => !c.isCorrect);
          expect(
            distractors.every((c) => c.label != question.word.meaning),
            isTrue,
          );
        }
      }
    });
  });

  group('scope handling', () {
    test('de-duplicates words by id', () {
      final questions = generator.generate(
        words: [
          _word(7, kannji: 'x'),
          _word(7, kannji: 'x'),
          _word(7, kannji: 'x'),
        ],
        direction: PracticeDirection.kanaKanji,
        limit: null,
      );

      expect(questions, hasLength(1));
    });

    test('limit caps the question count', () {
      final words = [for (var id = 0; id < 30; id++) _word(id)];
      expect(
        generator.generate(
          words: words,
          direction: PracticeDirection.meaningKana,
          limit: 10,
        ),
        hasLength(10),
      );
    });

    test('a limit above the pool uses every word', () {
      expect(
        generator.generate(
          words: [_word(1), _word(2)],
          direction: PracticeDirection.meaningKana,
          limit: 50,
        ),
        hasLength(2),
      );
    });

    test('handles an empty scope', () {
      expect(
        generator.generate(
          words: [],
          direction: PracticeDirection.meaningKana,
          limit: null,
        ),
        isEmpty,
      );
    });
  });

  test('kanaWithAccent omits the bracket when the accent is empty', () {
    expect(kanaWithAccent(_word(1)), 'あ1');
    expect(
      kanaWithAccent(Word(id: 1, kana: 'にほん', meaning: 'm', akusennto: 2)),
      'にほん（2）',
    );
  });

  group('PracticeQuestion.promptText', () {
    final word = Word(
      id: 1,
      kannji: '日本',
      kana: 'にほん',
      meaning: 'm',
      akusennto: 2,
    );

    test('kanaToKanji shows kana and accent, not the kanji', () {
      final question = PracticeQuestion(
        word: word,
        type: PracticeQuestionType.kanaToKanji,
      );
      expect(question.promptText, 'にほん（2）');
      expect(question.correctAnswerText, '日本');
    });

    test('kanjiToKana shows the kanji', () {
      final question = PracticeQuestion(
        word: word,
        type: PracticeQuestionType.kanjiToKana,
      );
      expect(question.promptText, '日本');
    });

    test('kanaToKanji without an accent shows plain kana', () {
      final question = PracticeQuestion(
        word: Word(id: 2, kannji: '日本', kana: 'にほん', meaning: 'm'),
        type: PracticeQuestionType.kanaToKanji,
      );
      expect(question.promptText, 'にほん');
    });
  });
}
