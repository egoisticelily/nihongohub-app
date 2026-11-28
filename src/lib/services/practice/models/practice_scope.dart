import '../../../data/models/word/word.dart';

/// Immutable set of words selected for one practice session.
///
/// Words are de-duplicated by id when the scope page builds this object.
class PracticeScope {
  const PracticeScope({required this.words});

  final List<Word> words;

  int get wordCount => words.length;

  bool get isEmpty => words.isEmpty;
}
