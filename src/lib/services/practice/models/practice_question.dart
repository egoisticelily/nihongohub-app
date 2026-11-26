import '../../../data/models/word/word.dart';

/// The four concrete question layouts used by the two practice directions.
enum PracticeQuestionType {
  kanjiToKana,
  kanaToKanji,
  kanaToMeaning,
  meaningToKana,
}

extension PracticeQuestionTypeX on PracticeQuestionType {
  bool get isChoice =>
      this == PracticeQuestionType.kanaToMeaning ||
      this == PracticeQuestionType.meaningToKana;

  bool get requiresKanji =>
      this == PracticeQuestionType.kanjiToKana ||
      this == PracticeQuestionType.kanaToKanji;
}

class PracticeChoice {
  const PracticeChoice({
    required this.id,
    required this.label,
    required this.isCorrect,
  });

  final int id;
  final String label;
  final bool isCorrect;
}

class PracticeQuestion {
  const PracticeQuestion({
    required this.word,
    required this.type,
    this.choices = const <PracticeChoice>[],
  });

  final Word word;
  final PracticeQuestionType type;
  final List<PracticeChoice> choices;

  bool get isChoice => type.isChoice;

  String get promptText {
    switch (type) {
      case PracticeQuestionType.kanjiToKana:
        return word.kannji?.trim() ?? '';
      case PracticeQuestionType.kanaToKanji:
        return kanaWithAccent(word);
      case PracticeQuestionType.kanaToMeaning:
        return kanaWithAccent(word);
      case PracticeQuestionType.meaningToKana:
        return word.meaning;
    }
  }

  String get correctAnswerText {
    switch (type) {
      case PracticeQuestionType.kanjiToKana:
      case PracticeQuestionType.kanaToMeaning:
      case PracticeQuestionType.meaningToKana:
        return kanaWithAccent(word);
      case PracticeQuestionType.kanaToKanji:
        return word.kannji?.trim() ?? '';
    }
  }
}

bool wordHasKanji(Word word) => (word.kannji ?? '').trim().isNotEmpty;

/// Practice display format: `にほん（2）`, or just `にほん` when accent is empty.
String kanaWithAccent(Word word) {
  final accent = word.akusennto;
  return accent == null ? word.kana : '${word.kana}（$accent）';
}
