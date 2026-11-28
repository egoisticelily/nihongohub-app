import 'dart:math';

import '../../data/models/word/word.dart';
import 'models/practice_direction.dart';
import 'models/practice_question.dart';

/// Builds mixed questions from a word set.
///
/// - Input direction: only words with kanji; each question is randomly
///   kanji → kana/accent or kana/accent → kanji.
/// - Choice direction: each question is randomly kana/accent → meaning or
///   meaning → kana/accent.
class QuestionGenerator {
  QuestionGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<PracticeQuestion> generate({
    required List<Word> words,
    required PracticeDirection direction,
    required int? limit,
  }) {
    final unique = <int, Word>{};
    for (final word in words) {
      unique.putIfAbsent(word.id, () => word);
    }

    final pool = unique.values.toList();
    final eligible = pool
        .where(
          (word) => direction == PracticeDirection.kanaKanji
              ? wordHasKanji(word)
              : true,
        )
        .toList();
    if (eligible.isEmpty) {
      return const <PracticeQuestion>[];
    }

    eligible.shuffle(_random);

    // Questions are built for every eligible word before the limit is applied,
    // because a choice question is skipped when its distractors do not fit.
    final questions = eligible
        .map(
          (word) =>
              _buildQuestion(word: word, direction: direction, pool: pool),
        )
        .nonNulls;
    return List<PracticeQuestion>.unmodifiable(
      limit == null ? questions : questions.take(limit),
    );
  }

  PracticeQuestion? _buildQuestion({
    required Word word,
    required PracticeDirection direction,
    required List<Word> pool,
  }) {
    if (direction == PracticeDirection.kanaKanji) {
      final type = _random.nextBool()
          ? PracticeQuestionType.kanjiToKana
          : PracticeQuestionType.kanaToKanji;
      return PracticeQuestion(word: word, type: type);
    }

    // Try the randomly chosen layout first. A choice question is only usable
    // with at least one distractor, so fall back to the other layout when the
    // pool cannot provide one (e.g. every word shares the same meaning).
    final preferred = _random.nextBool()
        ? PracticeQuestionType.kanaToMeaning
        : PracticeQuestionType.meaningToKana;
    final alternative = preferred == PracticeQuestionType.kanaToMeaning
        ? PracticeQuestionType.meaningToKana
        : PracticeQuestionType.kanaToMeaning;

    for (final type in [preferred, alternative]) {
      final choices = _buildChoices(word: word, type: type, pool: pool);
      if (choices.length >= 2) {
        return PracticeQuestion(word: word, type: type, choices: choices);
      }
    }
    return null;
  }

  List<PracticeChoice> _buildChoices({
    required Word word,
    required PracticeQuestionType type,
    required List<Word> pool,
  }) {
    final correctLabel = type == PracticeQuestionType.kanaToMeaning
        ? word.meaning
        : kanaWithAccent(word);
    final distractorLabels = <String>{};
    for (final candidate in pool) {
      if (candidate.id == word.id) {
        continue;
      }
      final label = type == PracticeQuestionType.kanaToMeaning
          ? candidate.meaning
          : kanaWithAccent(candidate);
      if (label.trim().isEmpty || label == correctLabel) {
        continue;
      }
      distractorLabels.add(label);
    }

    final labels = distractorLabels.toList()..shuffle(_random);
    final entries = <(String, bool)>[
      (correctLabel, true),
      for (final label in labels.take(3)) (label, false),
    ]..shuffle(_random);

    return List<PracticeChoice>.unmodifiable([
      for (var index = 0; index < entries.length; index++)
        PracticeChoice(
          id: index,
          label: entries[index].$1,
          isCorrect: entries[index].$2,
        ),
    ]);
  }
}
