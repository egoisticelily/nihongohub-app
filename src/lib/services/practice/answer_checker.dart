import 'models/practice_question.dart';

/// Local answer comparison for practice questions.
class PracticeAnswerChecker {
  const PracticeAnswerChecker();

  bool checkInput({
    required PracticeQuestion question,
    required String kana,
    required String accent,
    required String kanji,
  }) {
    switch (question.type) {
      case PracticeQuestionType.kanjiToKana:
        if (normalizeKana(kana).isEmpty) {
          return false;
        }
        if (normalizeKana(kana) != normalizeKana(question.word.kana)) {
          return false;
        }
        // A word without an accent must be answered with an empty accent.
        final expectedAccent = question.word.akusennto;
        final givenAccent = accent.trim();
        if (expectedAccent == null) {
          return givenAccent.isEmpty;
        }
        return int.tryParse(givenAccent) == expectedAccent;
      case PracticeQuestionType.kanaToKanji:
        final expected = question.word.kannji?.trim() ?? '';
        return expected.isNotEmpty && kanji.trim() == expected;
      case PracticeQuestionType.kanaToMeaning:
      case PracticeQuestionType.meaningToKana:
        return false;
    }
  }

  bool checkChoice({
    required PracticeQuestion question,
    required int? choiceId,
  }) {
    if (choiceId == null) {
      return false;
    }
    for (final choice in question.choices) {
      if (choice.id == choiceId) {
        return choice.isCorrect;
      }
    }
    return false;
  }

  /// Converts katakana to hiragana and trims outer whitespace.
  static String normalizeKana(String value) {
    final buffer = StringBuffer();
    for (final rune in value.trim().runes) {
      if (rune >= 0x30A1 && rune <= 0x30F6) {
        buffer.writeCharCode(rune - 0x60);
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }
}
