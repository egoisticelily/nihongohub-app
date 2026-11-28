import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/data/models/word/word.dart';
import 'package:nihongohub_app/services/practice/answer_checker.dart';
import 'package:nihongohub_app/services/practice/models/practice_question.dart';

Word _word({String? kannji, int? akusennto, String kana = 'にほん'}) {
  return Word(
    id: 1,
    kannji: kannji,
    kana: kana,
    akusennto: akusennto,
    meaning: 'meaning',
  );
}

PracticeQuestion _question(PracticeQuestionType type, Word word) =>
    PracticeQuestion(word: word, type: type);

void main() {
  const checker = PracticeAnswerChecker();

  group('kanjiToKana', () {
    final question = _question(
      PracticeQuestionType.kanjiToKana,
      _word(kannji: '日本', akusennto: 2),
    );

    test('accepts matching kana and accent', () {
      expect(
        checker.checkInput(
          question: question,
          kana: 'にほん',
          accent: '2',
          kanji: '',
        ),
        isTrue,
      );
    });

    test('rejects a wrong accent', () {
      expect(
        checker.checkInput(
          question: question,
          kana: 'にほん',
          accent: '1',
          kanji: '',
        ),
        isFalse,
      );
    });

    test('rejects an empty accent when the word has one', () {
      expect(
        checker.checkInput(
          question: question,
          kana: 'にほん',
          accent: '',
          kanji: '',
        ),
        isFalse,
      );
    });

    test('rejects wrong kana', () {
      expect(
        checker.checkInput(
          question: question,
          kana: 'にほんご',
          accent: '2',
          kanji: '',
        ),
        isFalse,
      );
    });

    test('rejects empty kana', () {
      expect(
        checker.checkInput(
          question: question,
          kana: '',
          accent: '2',
          kanji: '',
        ),
        isFalse,
      );
    });

    test('tolerates katakana and surrounding whitespace', () {
      expect(
        checker.checkInput(
          question: question,
          kana: ' ニホン ',
          accent: '2',
          kanji: '',
        ),
        isTrue,
      );
    });
  });

  group('kanjiToKana without an accent', () {
    final question = _question(
      PracticeQuestionType.kanjiToKana,
      _word(kannji: '日本'),
    );

    test('accepts an empty accent', () {
      expect(
        checker.checkInput(
          question: question,
          kana: 'にほん',
          accent: '',
          kanji: '',
        ),
        isTrue,
      );
    });

    test('rejects an accent the word does not have', () {
      expect(
        checker.checkInput(
          question: question,
          kana: 'にほん',
          accent: '1',
          kanji: '',
        ),
        isFalse,
      );
    });
  });

  group('kanaToKanji', () {
    final question = _question(
      PracticeQuestionType.kanaToKanji,
      _word(kannji: '日本'),
    );

    test('accepts the exact kanji', () {
      expect(
        checker.checkInput(
          question: question,
          kana: '',
          accent: '',
          kanji: '日本',
        ),
        isTrue,
      );
    });

    test('trims the handwritten kanji', () {
      expect(
        checker.checkInput(
          question: question,
          kana: '',
          accent: '',
          kanji: ' 日本 ',
        ),
        isTrue,
      );
    });

    test('rejects a different string', () {
      expect(
        checker.checkInput(
          question: question,
          kana: '',
          accent: '',
          kanji: '日本語',
        ),
        isFalse,
      );
    });

    test('rejects an empty answer', () {
      expect(
        checker.checkInput(question: question, kana: '', accent: '', kanji: ''),
        isFalse,
      );
    });
  });

  group('checkChoice', () {
    final question = PracticeQuestion(
      word: _word(kannji: '日本'),
      type: PracticeQuestionType.meaningToKana,
      choices: const [
        PracticeChoice(id: 0, label: 'a', isCorrect: false),
        PracticeChoice(id: 1, label: 'b', isCorrect: true),
      ],
    );

    test('accepts the flagged correct choice', () {
      expect(checker.checkChoice(question: question, choiceId: 1), isTrue);
    });

    test('rejects a wrong choice', () {
      expect(checker.checkChoice(question: question, choiceId: 0), isFalse);
    });

    test('rejects no selection and unknown ids', () {
      expect(checker.checkChoice(question: question, choiceId: null), isFalse);
      expect(checker.checkChoice(question: question, choiceId: 99), isFalse);
    });
  });

  group('normalizeKana', () {
    test('converts katakana to hiragana and trims', () {
      expect(PracticeAnswerChecker.normalizeKana(' ニホン '), 'にほん');
    });

    test('leaves hiragana and other characters unchanged', () {
      expect(PracticeAnswerChecker.normalizeKana('がっこう'), 'がっこう');
    });
  });
}
