import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/logging/error_reporter.dart';
import '../../../core/logging/error_severity.dart';
import '../../../core/logging/log_messages.dart';
import '../../app/providers.dart';
import 'handwriting_engine.dart';
import 'models/handwriting_candidate.dart';
import 'models/handwriting_stroke.dart';

/// Current model/download state observed by the UI.
class HandwritingState {
  const HandwritingState({
    this.status = HandwritingModelStatus.unknown,
    this.isDownloading = false,
    this.isRecognizing = false,
  });

  final HandwritingModelStatus status;
  final bool isDownloading;
  final bool isRecognizing;

  bool get isReady => status == HandwritingModelStatus.ready;
}

/// Result of one recognition attempt.
enum HandwritingOutcome { recognized, noCandidates, failed }

/// Handwriting business flow: model state, download and recognition.
///
/// This is the only place that decides what an engine failure means for the
/// UI. Recognition errors become [HandwritingOutcome.failed] so the caller can
/// fall back to the on-screen kana keyboard.
class HandwritingService extends Notifier<HandwritingState> {
  ErrorReporter? _errorReporter;

  @override
  HandwritingState build() {
    final engine = ref.watch(handwritingEngineProvider);
    _errorReporter = ref.read(errorReportServiceProvider);
    ref.onDispose(engine.close);
    return const HandwritingState();
  }

  /// Refreshes the model status once per service lifetime unless forced.
  Future<HandwritingModelStatus> ensureStatusLoaded({
    bool force = false,
  }) async {
    if (!force && state.status != HandwritingModelStatus.unknown) {
      return state.status;
    }
    final status = await _engine.modelStatus();
    _setStatus(status);
    return status;
  }

  Future<bool> downloadModel() async {
    if (state.isDownloading) {
      return false;
    }
    state = state.copyWith(isDownloading: true);
    try {
      final ok = await _engine.downloadModel();
      final status = ok
          ? HandwritingModelStatus.ready
          : await _engine.modelStatus();
      if (ok) {
        AppLogger.info(AppLogMessages.handwritingModelDownloaded);
      }
      _setStatus(status);
      return ok && status == HandwritingModelStatus.ready;
    } finally {
      state = state.copyWith(isDownloading: false);
    }
  }

  Future<(HandwritingOutcome, List<HandwritingCandidate>)> recognize(
    List<HandwritingStroke> strokes,
  ) async {
    if (state.isRecognizing) {
      return (HandwritingOutcome.failed, const <HandwritingCandidate>[]);
    }
    state = state.copyWith(isRecognizing: true);
    try {
      final candidates = await _engine.recognize(strokes);
      return candidates.isEmpty
          ? (HandwritingOutcome.noCandidates, candidates)
          : (HandwritingOutcome.recognized, candidates);
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.handwritingRecognizeFailed,
        error: error,
        stackTrace: stackTrace,
      );
      await _errorReporter?.recordAppError(
        operation: 'handwriting.recognize',
        error: error,
        severity: ErrorSeverity.error,
        detail: 'Handwriting recognition failed',
      );
      _setStatus(HandwritingModelStatus.unknown);
      return (HandwritingOutcome.failed, const <HandwritingCandidate>[]);
    } finally {
      state = state.copyWith(isRecognizing: false);
    }
  }

  HandwritingEngine get _engine => ref.read(handwritingEngineProvider);

  void _setStatus(HandwritingModelStatus status) {
    if (state.status == status) {
      return;
    }
    state = state.copyWith(status: status);
  }
}

extension on HandwritingState {
  HandwritingState copyWith({
    HandwritingModelStatus? status,
    bool? isDownloading,
    bool? isRecognizing,
  }) {
    return HandwritingState(
      status: status ?? this.status,
      isDownloading: isDownloading ?? this.isDownloading,
      isRecognizing: isRecognizing ?? this.isRecognizing,
    );
  }
}
