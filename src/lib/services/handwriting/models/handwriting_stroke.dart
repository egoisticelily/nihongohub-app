/// One sampled point of handwriting ink.
class HandwritingPoint {
  const HandwritingPoint({required this.x, required this.y, required this.t});

  final double x;
  final double y;

  /// Milliseconds since epoch.
  final int t;
}

/// A stroke between pointer-down and pointer-up.
class HandwritingStroke {
  const HandwritingStroke({required this.points});

  final List<HandwritingPoint> points;
}
