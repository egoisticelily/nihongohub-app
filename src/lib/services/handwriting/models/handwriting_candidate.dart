/// One recognition result returned by the handwriting engine.
class HandwritingCandidate {
  const HandwritingCandidate({required this.text, this.score});

  final String text;

  /// Engine-specific confidence; may be null when the engine reports none.
  final double? score;
}
