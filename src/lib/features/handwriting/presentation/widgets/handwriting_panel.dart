import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../services/handwriting/handwriting_engine.dart';
import '../../../../services/handwriting/handwriting_service.dart';
import '../../../../services/handwriting/models/handwriting_candidate.dart';
import '../../../../services/handwriting/models/handwriting_stroke.dart';

/// O1 handwriting panel: a drawing area plus the recognized candidates.
///
/// Recognition results are offered as choices only. Nothing here converts or
/// predicts text on the user's behalf; a candidate is used only when tapped.
class HandwritingPanel extends ConsumerStatefulWidget {
  const HandwritingPanel({
    super.key,
    required this.onCandidateSelected,
    this.onDelete,
    this.height = 200,
  });

  /// Called with the tapped candidate's text.
  final ValueChanged<String> onCandidateSelected;

  /// Removes the last character of the accumulated answer; when null the
  /// delete button is hidden.
  final VoidCallback? onDelete;

  final double height;

  @override
  ConsumerState<HandwritingPanel> createState() => _HandwritingPanelState();
}

class _HandwritingPanelState extends ConsumerState<HandwritingPanel> {
  final List<List<HandwritingPoint>> _strokes = <List<HandwritingPoint>>[];
  final List<HandwritingPoint> _currentStroke = <HandwritingPoint>[];
  List<HandwritingCandidate> _candidates = const <HandwritingCandidate>[];
  bool _noCandidates = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(
      () => ref.read(handwritingServiceProvider.notifier).ensureStatusLoaded(),
    );
  }

  bool get _hasInk => _strokes.isNotEmpty || _currentStroke.isNotEmpty;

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
      child: Material(
        color: AppColors.surface,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) => setState(() {
            _candidates = const <HandwritingCandidate>[];
            _noCandidates = false;
            _failed = false;
            _currentStroke.add(_pointOf(event.localPosition));
          }),
          onPointerMove: (event) => setState(() {
            _currentStroke.add(_pointOf(event.localPosition));
          }),
          onPointerUp: (_) => _finishStroke(),
          onPointerCancel: (_) => _finishStroke(),
          child: SizedBox(
            height: widget.height,
            width: double.infinity,
            child: CustomPaint(
              painter: _InkPainter(
                strokes: _strokes,
                currentStroke: _currentStroke,
                color: AppColors.textPrimary,
              ),
            ),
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
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final candidate in _candidates)
            ActionChip(
              label: Text(candidate.text),
              onPressed: () {
                widget.onCandidateSelected(candidate.text);
                // The recognized ink is consumed; clear the canvas so the
                // next character can be written on a fresh area.
                setState(() {
                  _strokes.clear();
                  _currentStroke.clear();
                  _candidates = const <HandwritingCandidate>[];
                  _noCandidates = false;
                });
              },
            ),
        ],
      ),
    ];
  }

  HandwritingPoint _pointOf(Offset position) {
    return HandwritingPoint(
      x: position.dx,
      y: position.dy,
      t: DateTime.now().millisecondsSinceEpoch,
    );
  }

  void _finishStroke() {
    if (_currentStroke.isEmpty) {
      return;
    }
    setState(() {
      _strokes.add(List<HandwritingPoint>.of(_currentStroke));
      _currentStroke.clear();
    });
  }

  void _clear() {
    setState(() {
      _strokes.clear();
      _currentStroke.clear();
      _candidates = const <HandwritingCandidate>[];
      _noCandidates = false;
      _failed = false;
    });
  }

  Future<void> _recognize() async {
    if (!_hasInk) {
      return;
    }
    final ink = List<HandwritingStroke>.unmodifiable([
      for (final stroke in _strokes)
        if (stroke.length > 1) HandwritingStroke(points: stroke),
    ]);
    if (ink.isEmpty) {
      return;
    }
    final (outcome, candidates) = await ref
        .read(handwritingServiceProvider.notifier)
        .recognize(ink);
    if (!mounted) {
      return;
    }
    setState(() {
      _failed = outcome == HandwritingOutcome.failed;
      _noCandidates = outcome == HandwritingOutcome.noCandidates;
      _candidates = candidates;
    });
  }
}

class _InkPainter extends CustomPainter {
  const _InkPainter({
    required this.strokes,
    required this.currentStroke,
    required this.color,
  });

  final List<List<HandwritingPoint>> strokes;
  final List<HandwritingPoint> currentStroke;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    for (final stroke in strokes) {
      _drawStroke(canvas, stroke, paint);
    }
    _drawStroke(canvas, currentStroke, paint);
  }

  void _drawStroke(Canvas canvas, List<HandwritingPoint> stroke, Paint paint) {
    if (stroke.length < 2) {
      return;
    }
    final path = Path()..moveTo(stroke.first.x, stroke.first.y);
    for (var index = 1; index < stroke.length; index++) {
      path.lineTo(stroke[index].x, stroke[index].y);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_InkPainter oldDelegate) {
    // Strokes are mutated in place, so identity comparison would never see a
    // change; repaint on every rebuild to keep the ink in sync with the input.
    return true;
  }
}
