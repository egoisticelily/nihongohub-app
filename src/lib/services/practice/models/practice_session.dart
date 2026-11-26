import 'practice_question.dart';

/// Mutable state for one practice run.
class PracticeSession {
  PracticeSession({required this.questions});

  final List<PracticeQuestion> questions;
  int _currentIndex = 0;
  int _correctCount = 0;
  int _wrongCount = 0;

  int get currentIndex => _currentIndex;
  int get total => questions.length;
  int get correctCount => _correctCount;
  int get wrongCount => _wrongCount;
  int get answeredCount => _correctCount + _wrongCount;

  bool get isFinished => _currentIndex >= questions.length;

  PracticeQuestion? get currentQuestion =>
      isFinished ? null : questions[_currentIndex];

  double get accuracy => answeredCount == 0 ? 0 : _correctCount / answeredCount;

  void recordAnswer({required bool correct}) {
    if (correct) {
      _correctCount++;
    } else {
      _wrongCount++;
    }
  }

  void advance() {
    if (!isFinished) {
      _currentIndex++;
    }
  }

  /// Replays the same questions in the same order.
  void reset() {
    _currentIndex = 0;
    _correctCount = 0;
    _wrongCount = 0;
  }
}
