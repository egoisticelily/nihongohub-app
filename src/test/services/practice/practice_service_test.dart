import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/data/models/word/word.dart';
import 'package:nihongohub_app/services/practice/models/practice_direction.dart';
import 'package:nihongohub_app/services/practice/models/practice_question.dart';
import 'package:nihongohub_app/services/practice/models/practice_scope.dart';
import 'package:nihongohub_app/services/practice/practice_service.dart';

Word _word(int id) => Word(id: id, kana: 'あ$id', meaning: 'm$id');

void main() {
  final service = PracticeService();

  test('createSession builds questions from the scope', () {
    final scope = PracticeScope(
      words: [for (var id = 0; id < 6; id++) _word(id)],
    );

    final session = service.createSession(
      scope: scope,
      direction: PracticeDirection.meaningKana,
      limit: null,
    );

    expect(session.total, 6);
    expect(session.currentIndex, 0);
    expect(session.isFinished, isFalse);
  });

  test('session counts correct and wrong answers and advances', () {
    final session = service.createSession(
      scope: PracticeScope(words: [for (var id = 0; id < 3; id++) _word(id)]),
      direction: PracticeDirection.meaningKana,
      limit: null,
    );

    session.recordAnswer(correct: true);
    session.advance();
    expect(session.currentIndex, 1);
    expect(session.correctCount, 1);

    session.recordAnswer(correct: false);
    session.advance();
    session.recordAnswer(correct: true);
    session.advance();

    expect(session.isFinished, isTrue);
    expect(session.currentQuestion, isNull);
    expect(session.correctCount, 2);
    expect(session.wrongCount, 1);
    expect(session.answeredCount, 3);
    expect(session.accuracy, closeTo(2 / 3, 1e-9));
  });

  test('accuracy is zero before any answer', () {
    final session = service.createSession(
      scope: PracticeScope(words: [_word(1)]),
      direction: PracticeDirection.meaningKana,
      limit: null,
    );

    expect(session.accuracy, 0);
  });

  test('reset replays the same questions with cleared counters', () {
    final session = service.createSession(
      scope: PracticeScope(words: [for (var id = 0; id < 3; id++) _word(id)]),
      direction: PracticeDirection.meaningKana,
      limit: null,
    );

    session.recordAnswer(correct: true);
    session.advance();
    session.recordAnswer(correct: false);
    session.advance();
    session.recordAnswer(correct: false);
    session.advance();
    expect(session.isFinished, isTrue);

    final replay = List<PracticeQuestion>.of(session.questions);
    session.reset();

    expect(session.isFinished, isFalse);
    expect(session.currentIndex, 0);
    expect(session.correctCount, 0);
    expect(session.wrongCount, 0);
    expect(session.currentQuestion, same(replay.first));
    expect(session.questions, orderedEquals(replay));
  });

  test('advance does not move past the last question', () {
    final session = service.createSession(
      scope: PracticeScope(words: [for (var id = 0; id < 4; id++) _word(id)]),
      direction: PracticeDirection.meaningKana,
      limit: 1,
    );

    expect(session.total, 1);
    session.advance();
    session.advance();

    expect(session.currentIndex, 1);
    expect(session.isFinished, isTrue);
  });

  test('a single word cannot make a choice question', () {
    // A choice needs at least one distractor, which needs another word.
    final session = service.createSession(
      scope: PracticeScope(words: [_word(1)]),
      direction: PracticeDirection.meaningKana,
      limit: null,
    );

    expect(session.total, 0);
  });

  test('a scope with no eligible word yields an empty session', () {
    final session = service.createSession(
      scope: PracticeScope(words: [_word(1)]),
      direction: PracticeDirection.kanaKanji,
      limit: null,
    );

    expect(session.total, 0);
    expect(session.isFinished, isTrue);
  });
}
