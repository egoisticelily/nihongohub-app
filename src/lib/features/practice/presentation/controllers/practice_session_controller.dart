import 'package:flutter/foundation.dart';

import '../../../../services/practice/answer_checker.dart';
import '../../../../services/practice/models/practice_question.dart';
import '../../../../services/practice/models/practice_session.dart';

/// Page-level state for one practice run.
class PracticeSessionController extends ChangeNotifier {
  PracticeSessionController({
    required this.session,
    PracticeAnswerChecker checker = const PracticeAnswerChecker(),
  }) : _checker = checker;

  final PracticeSession session;
  final PracticeAnswerChecker _checker;

  String _kanaAnswer = '';
  String _accentAnswer = '';
  String _kanjiAnswer = '';
  int? _selectedChoiceId;
  bool _kanaComplete = false;
  bool _answered = false;
  bool? _lastCorrect;

  PracticeQuestion? get question => session.currentQuestion;
  bool get answered => _answered;
  bool? get lastCorrect => _lastCorrect;
  bool get isFinished => session.isFinished;
  int get currentNumber => session.currentIndex + 1;
  int get total => session.total;
  int get correctCount => session.correctCount;
  int get wrongCount => session.wrongCount;
  double get accuracy => session.accuracy;
  String get kanaAnswer => _kanaAnswer;
  String get accentAnswer => _accentAnswer;
  String get kanjiAnswer => _kanjiAnswer;
  int? get selectedChoiceId => _selectedChoiceId;

  bool get canSubmit {
    final current = question;
    if (current == null || _answered) {
      return false;
    }
    switch (current.type) {
      case PracticeQuestionType.kanjiToKana:
        return _kanaComplete && _kanaAnswer.trim().isNotEmpty;
      case PracticeQuestionType.kanaToKanji:
        return _kanjiAnswer.trim().isNotEmpty;
      case PracticeQuestionType.kanaToMeaning:
      case PracticeQuestionType.meaningToKana:
        return _selectedChoiceId != null;
    }
  }

  void updateKana(String value, {required bool complete}) {
    _kanaAnswer = value;
    _kanaComplete = complete;
    notifyListeners();
  }

  void updateAccent(String value) {
    _accentAnswer = value;
    notifyListeners();
  }

  void updateKanji(String value) {
    _kanjiAnswer = value;
    notifyListeners();
  }

  void selectChoice(int id) {
    _selectedChoiceId = id;
    notifyListeners();
  }

  void submit() {
    final current = question;
    if (current == null || _answered || !canSubmit) {
      return;
    }

    final correct = current.isChoice
        ? _checker.checkChoice(question: current, choiceId: _selectedChoiceId)
        : _checker.checkInput(
            question: current,
            kana: _kanaAnswer,
            accent: _accentAnswer,
            kanji: _kanjiAnswer,
          );
    session.recordAnswer(correct: correct);
    _answered = true;
    _lastCorrect = correct;
    notifyListeners();
  }

  void next() {
    if (!_answered) {
      return;
    }
    session.advance();
    _answered = false;
    _lastCorrect = null;
    _kanaAnswer = '';
    _accentAnswer = '';
    _kanjiAnswer = '';
    _kanaComplete = false;
    _selectedChoiceId = null;
    notifyListeners();
  }

  /// Clears the per-question inputs without touching progress. Used when the
  /// page resets its own kana buffer.
  void clearAnswer() {
    _kanaAnswer = '';
    _accentAnswer = '';
    _kanjiAnswer = '';
    _kanaComplete = false;
    _selectedChoiceId = null;
    notifyListeners();
  }
}
