import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';
import 'package:signature/signature.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../services/handwriting/handwriting_engine.dart';
import '../../../../services/handwriting/handwriting_service.dart';
import '../../../../services/handwriting/models/handwriting_candidate.dart';
import '../../../../services/handwriting/models/handwriting_stroke.dart';

/// O1 handwriting panel: a drawing area plus the recognized candidates.
///
/// Drawing is handled by the `signature` package; this widget only converts
/// its sampled points into the app's handwriting strokes for ML Kit. Results
/// are offered as candidates and are never applied automatically.
class HandwritingPanel extends ConsumerStatefulWidget {
  const HandwritingPanel({
    super.key,
    required this.onCandidateSelected,
    this.onDelete,
    this.kanaOnly = false,
    this.height = 200,
  });

  /// Called with the tapped candidate's text.
  final ValueChanged<String> onCandidateSelected;

  /// Removes the last character of the accumulated answer; when null the
  /// delete button is hidden.
  final VoidCallback? onDelete;

  /// Keeps only kana candidates, for handwriting into a kana answer.
  final bool kanaOnly;

  final double height;

  @override
  ConsumerState<HandwritingPanel> createState() => _HandwritingPanelState();
}

class _HandwritingPanelState extends ConsumerState<HandwritingPanel> {
  late final SignatureController _controller;
  List<HandwritingCandidate> _candidates = const <HandwritingCandidate>[];
  bool _noCandidates = false;
  bool _failed = false;
  bool _hadInk = false;

  @override
  void initState() {
    super.initState();
    _controller = SignatureController(
      penStrokeWidth: 4.5,
      penColor: AppColors.textPrimary,
      strokeCap: StrokeCap.round,
      strokeJoin: StrokeJoin.round,
      exportBackgroundColor: AppColors.surface,
      onDrawStart: _onDrawStart,
    )..addListener(_onInkChanged);
    Future<void>.microtask(
      () => ref.read(handwritingServiceProvider.notifier).ensureStatusLoaded(),
    );
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onInkChanged)
      ..dispose();
    super.dispose();
  }

  bool get _hasInk => _controller.value.isNotEmpty;

  /// Rebuild only when the canvas transitions between empty and non-empty; the
  /// signature widget repaints itself while drawing.
  void _onInkChanged() {
    final hasInk = _hasInk;
    if (hasInk == _hadInk || !mounted) {
      return;
    }
    setState(() => _hadInk = hasInk);
  }

  void _onDrawStart() {
    if (!mounted) {
      return;
    }
    setState(() {
      _candidates = const <HandwritingCandidate>[];
      _noCandidates = false;
      _failed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final service = ref.watch(handwritingServiceProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCanvas(),
        const SizedBox(height: AppSpacing.sm),
        _buildToolbar(context, l10n, service),
        if (_buildModelNotice(l10n, service) case final notice?) ...[
          const SizedBox(height: AppSpacing.sm),
          notice,
        ],
        ..._buildFeedback(context, l10n),
      ],
    );
  }

  Widget _buildCanvas() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: Signature(
            controller: _controller,
            backgroundColor: AppColors.surface,
            dynamicPressureSupported: false,
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar(
    BuildContext context,
    AppLocalizations l10n,
    HandwritingState service,
  ) {
    final canRecognize = _hasInk && service.isReady && !service.isRecognizing;
    final onDelete = widget.onDelete;
    return Row(
      children: [
        TextButton.icon(
          onPressed: _hasInk ? _clear : null,
          icon: const Icon(Icons.cleaning_services_outlined, size: 18),
          label: Text(l10n.practiceHandwritingClear),
        ),
        if (onDelete != null)
          TextButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.backspace_outlined, size: 18),
            label: Text(l10n.deleteAction),
          ),
        const Spacer(),
        FilledButton.icon(
          onPressed: canRecognize ? _recognize : null,
          icon: service.isRecognizing
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.search_rounded, size: 18),
          label: Text(l10n.practiceHandwritingRecognize),
        ),
      ],
    );
  }

  /// Model download prompt, or null when the model is already usable.
  Widget? _buildModelNotice(AppLocalizations l10n, HandwritingState service) {
    if (service.isReady) {
      return null;
    }
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warningSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.warningBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.download_outlined,
            color: AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.md - 4),
          Expanded(
            child: Text(
              service.status == HandwritingModelStatus.notDownloaded
                  ? l10n.practiceHandwritingModelHint
                  : l10n.practiceHandwritingUnavailable,
              style: const TextStyle(
                color: AppColors.warning,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          TextButton(
            onPressed: service.isDownloading
                ? null
                : () => ref
                      .read(handwritingServiceProvider.notifier)
                      .downloadModel(),
            child: Text(
              service.isDownloading
                  ? l10n.practiceHandwritingModelDownloading
                  : l10n.practiceHandwritingModelDownload,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFeedback(BuildContext context, AppLocalizations l10n) {
    if (_failed) {
      return <Widget>[
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.practiceHandwritingUnavailable,
          style: const TextStyle(color: AppColors.error, fontSize: 12),
        ),
      ];
    }
    if (_noCandidates) {
      return <Widget>[
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.practiceHandwritingNoCandidates,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ];
    }
    if (_candidates.isEmpty) {
      return const <Widget>[];
    }
    return <Widget>[
      const SizedBox(height: AppSpacing.sm),
      Text(
        l10n.practiceHandwritingCandidates,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final candidate in _candidates)
            ActionChip(
              label: Text(candidate.text),
              onPressed: () {
                widget.onCandidateSelected(candidate.text);
                // Consume the recognized ink so the next character can be
                // written on a fresh canvas.
                _clearCanvasAndCandidates();
              },
            ),
        ],
      ),
    ];
  }

  void _clear() {
    _clearCanvasAndCandidates();
  }

  void _clearCanvasAndCandidates() {
    _controller.clear();
    if (!mounted) {
      return;
    }
    setState(() {
      _candidates = const <HandwritingCandidate>[];
      _noCandidates = false;
      _failed = false;
    });
  }

  Future<void> _recognize() async {
    if (!_hasInk) {
      return;
    }
    final strokes = _toWritingStrokes();
    if (strokes.isEmpty) {
      return;
    }
    final (outcome, candidates) = await ref
        .read(handwritingServiceProvider.notifier)
        .recognize(strokes);
    if (!mounted) {
      return;
    }
    final visibleCandidates = widget.kanaOnly
        ? candidates.where((candidate) => _isKanaOnly(candidate.text)).toList()
        : candidates;
    setState(() {
      _failed = outcome == HandwritingOutcome.failed;
      _noCandidates =
          outcome == HandwritingOutcome.noCandidates ||
          (outcome == HandwritingOutcome.recognized &&
              visibleCandidates.isEmpty);
      _candidates = visibleCandidates;
    });
  }

  static bool _isKanaOnly(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return false;
    }
    for (final rune in trimmed.runes) {
      final isHiragana = rune >= 0x3041 && rune <= 0x3096;
      final isKatakana = rune >= 0x30A1 && rune <= 0x30FA;
      final isLongVowel = rune == 0x30FC;
      if (!isHiragana && !isKatakana && !isLongVowel) {
        return false;
      }
    }
    return true;
  }

  /// Groups the canvas points into strokes for ML Kit.
  ///
  /// The canvas stores no timestamps, so increasing ones are assigned in
  /// sampling order; recognition depends on stroke order far more than on
  /// exact timing.
  List<HandwritingStroke> _toWritingStrokes() {
    final now = DateTime.now().millisecondsSinceEpoch;
    var timestamp = now;
    final result = <HandwritingStroke>[];
    for (final stroke in _controller.pointsToStrokes(2.5)) {
      final points = <HandwritingPoint>[];
      for (final point in stroke) {
        points.add(
          HandwritingPoint(
            x: point.offset.dx,
            y: point.offset.dy,
            t: timestamp,
          ),
        );
        timestamp += 12;
      }
      if (points.length > 1) {
        result.add(HandwritingStroke(points: points));
      }
    }
    return result;
  }
}
