import 'models/practice_direction.dart';
import 'models/practice_scope.dart';
import 'models/practice_session.dart';
import 'question_generator.dart';

/// Creates local practice sessions. No server call is made after the scope
/// words have been loaded.
class PracticeService {
  PracticeService({QuestionGenerator? generator})
    : _generator = generator ?? QuestionGenerator();

  final QuestionGenerator _generator;

  PracticeSession createSession({
    required PracticeScope scope,
    required PracticeDirection direction,
    required int? limit,
  }) {
    final questions = _generator.generate(
      words: scope.words,
      direction: direction,
      limit: limit,
    );
    return PracticeSession(questions: questions);
  }
}
