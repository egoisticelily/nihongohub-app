import 'package:google_mlkit_digital_ink_recognition/google_mlkit_digital_ink_recognition.dart';

import '../../core/logging/app_logger.dart';
import '../../core/logging/log_messages.dart';
import 'handwriting_engine.dart';
import 'models/handwriting_candidate.dart';
import 'models/handwriting_stroke.dart';

/// [HandwritingEngine] backed by Google ML Kit Digital Ink Recognition.
///
/// ML Kit only runs on Android and iOS; every call crosses a platform channel
/// and performs no recognition in Dart.
class MlKitHandwritingEngine implements HandwritingEngine {
  MlKitHandwritingEngine({
    this.languageCode = 'ja',
    DigitalInkRecognizerModelManager? modelManager,
  }) : _modelManager = modelManager ?? DigitalInkRecognizerModelManager();

  @override
  final String languageCode;

  final DigitalInkRecognizerModelManager _modelManager;
  DigitalInkRecognizer? _recognizer;

  @override
  Future<HandwritingModelStatus> modelStatus() async {
    try {
      final downloaded = await _modelManager.isModelDownloaded(languageCode);
      return downloaded
          ? HandwritingModelStatus.ready
          : HandwritingModelStatus.notDownloaded;
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.handwritingModelCheckFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return HandwritingModelStatus.unknown;
    }
  }

  @override
  Future<bool> downloadModel() async {
    try {
      return await _modelManager.downloadModel(
        languageCode,
        isWifiRequired: false,
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.handwritingModelDownloadFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  @override
  Future<List<HandwritingCandidate>> recognize(
    List<HandwritingStroke> strokes,
  ) {
    if (strokes.isEmpty) {
      return Future.value(const <HandwritingCandidate>[]);
    }
    final recognizer = _recognizer ??= DigitalInkRecognizer(
      languageCode: languageCode,
    );
    return recognizer.recognize(_toInk(strokes)).then((candidates) {
      return candidates
          .map((candidate) => HandwritingCandidate(text: candidate.text))
          .toList(growable: false);
    });
  }

  @override
  Future<void> close() async {
    final recognizer = _recognizer;
    _recognizer = null;
    if (recognizer != null) {
      await recognizer.close();
    }
  }

  Ink _toInk(List<HandwritingStroke> strokes) {
    return Ink()
      ..strokes = strokes
          .map(
            (stroke) => Stroke()
              ..points = stroke.points
                  .map(
                    (point) => StrokePoint(x: point.x, y: point.y, t: point.t),
                  )
                  .toList(),
          )
          .toList();
  }
}
