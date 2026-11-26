import 'models/handwriting_candidate.dart';
import 'models/handwriting_stroke.dart';

/// Current availability of the recognition model.
enum HandwritingModelStatus { unknown, notDownloaded, ready }

/// Platform boundary for handwriting recognition.
///
/// The UI and practice flow only depend on this interface, so the engine can be
/// replaced or faked in tests without touching ML Kit directly.
abstract interface class HandwritingEngine {
  /// BCP-47 tag of the model this engine recognizes, e.g. `ja`.
  String get languageCode;

  Future<HandwritingModelStatus> modelStatus();

  /// Downloads the model. Returns false when the download fails.
  Future<bool> downloadModel();

  Future<List<HandwritingCandidate>> recognize(List<HandwritingStroke> strokes);

  Future<void> close();
}
