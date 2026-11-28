import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../services/practice/models/practice_question.dart';
import '../../../../services/practice/models/practice_session.dart';
import '../../../handwriting/presentation/widgets/floating_handwriting_panel.dart';
import '../../../handwriting/presentation/widgets/handwriting_panel.dart';
import '../controllers/kana_input_controller.dart';
import '../controllers/practice_session_controller.dart';
import '../widgets/accent_keyboard_sheet.dart';
import '../widgets/kana_keyboard.dart';

/// Which on-screen input is shown for the current question.
enum _InputMode { keyboard, handwriting }

/// P9 practice session: answer, feedback, result.
class PracticeSessionPage extends StatefulWidget {
  const PracticeSessionPage({super.key, required this.session});

  final PracticeSession session;

  @override
  State<PracticeSessionPage> createState() => _PracticeSessionPageState();
}

class _PracticeSessionPageState extends State<PracticeSessionPage> {
  late final PracticeSessionController _controller;
  final _kana = KanaInputController();
  _InputMode _mode = _InputMode.keyboard;

  @override
  void initState() {
    super.initState();
    _controller = PracticeSessionController(session: widget.session);
    _controller.addListener(_onControllerChanged);
    _kana.addListener(_syncKana);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    _kana
      ..removeListener(_syncKana)
      ..dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  /// Pushes the kana buffer into the session controller.
  void _syncKana() {
    _controller.updateKana(_kana.text, complete: _kana.canSubmit);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _buildAppBar(context, l10n),
        body: SafeArea(
          top: false,
          bottom: false,
          child: _controller.isFinished
              ? _buildResult(context, l10n)
              : _buildQuestion(context, l10n),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    return AppBar(
      title: Text(
        l10n.practiceProgressLabel(
          _controller.currentNumber,
          _controller.total,
        ),
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      leading: IconButton(
        icon: const Icon(Icons.close_rounded),
        onPressed: () => _confirmExit(context, l10n),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(4),
        child: LinearProgressIndicator(
          value: _controller.total == 0
              ? 0
              : _controller.currentNumber / _controller.total,
          minHeight: 4,
          backgroundColor: AppColors.border,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Future<void> _confirmExit(BuildContext context, AppLocalizations l10n) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.practiceExitConfirmTitle,
      message: l10n.practiceExitConfirmMessage,
      confirmLabel: l10n.confirmAction,
      cancelLabel: l10n.cancelAction,
      isDestructive: true,
    );
    if (confirmed == true && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildQuestion(BuildContext context, AppLocalizations l10n) {
    final question = _controller.question!;
    final answered = _controller.answered;
    final showOverlay =
        !answered &&
        question.type == PracticeQuestionType.kanjiToKana &&
        _mode == _InputMode.handwriting;

    return Stack(
      children: [
        Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPrompt(context, l10n, question),
                    const SizedBox(height: AppSpacing.md),
                    if (question.isChoice) ...[
                      _buildChoices(context, question),
                      const SizedBox(height: AppSpacing.md),
                      if (answered) ...[
                        _buildFeedback(context, l10n, question),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      // One button shared by both steps: confirm first, then advance.
                      AppButton(
                        label: answered
                            ? l10n.practiceNextAction
                            : l10n.practiceConfirmAction,
                        onPressed: answered
                            ? _next
                            : (_controller.canSubmit ? _submit : null),
                      ),
                    ] else
                      _buildInputArea(context, l10n, question),
                    if (answered && !question.isChoice) ...[
                      const SizedBox(height: AppSpacing.md),
                      _buildFeedback(context, l10n, question),
                      const SizedBox(height: AppSpacing.md),
                      // Advancing past the last question reveals the result page.
                      AppButton(
                        label: l10n.practiceNextAction,
                        onPressed: _next,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (!answered && !question.isChoice && _mode == _InputMode.keyboard)
              _buildDock(context, l10n, question),
          ],
        ),
        if (showOverlay)
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: FloatingHandwritingPanel(
              onClose: () => setState(() => _mode = _InputMode.keyboard),
              child: HandwritingPanel(
                height: 260,
                kanaOnly: true,
                onCandidateSelected: _kana.appendKana,
                onDelete: _kana.backspace,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPrompt(
    BuildContext context,
    AppLocalizations l10n,
    PracticeQuestion question,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            switch (question.type) {
              PracticeQuestionType.kanjiToKana =>
                l10n.practicePromptKanjiToKana,
              PracticeQuestionType.kanaToKanji =>
                l10n.practicePromptKanaToKanji,
              PracticeQuestionType.kanaToMeaning =>
                l10n.practicePromptKanaToMeaning,
              PracticeQuestionType.meaningToKana =>
                l10n.practicePromptMeaningToKana,
            },
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            question.promptText,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 34,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoices(BuildContext context, PracticeQuestion question) {
    final selected = _controller.selectedChoiceId;
    final answered = _controller.answered;
    return Column(
      children: [
        for (final choice in question.choices)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _ChoiceTile(
              label: choice.label,
              selected: selected == choice.id,
              showCorrect: answered && choice.isCorrect,
              showWrong: answered && selected == choice.id && !choice.isCorrect,
              enabled: !answered,
              // Selecting only marks the choice; the shared button confirms it.
              onTap: () => setState(() {
                _controller.selectChoice(choice.id);
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildInputArea(
    BuildContext context,
    AppLocalizations l10n,
    PracticeQuestion question,
  ) {
    final answered = _controller.answered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (question.type == PracticeQuestionType.kanjiToKana) ...[
                Text(
                  l10n.practiceKanaLabel,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _kana.displayText.isEmpty ? ' ' : _kana.displayText,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.practiceAccentLabel,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  onTap: answered ? null : () => _editAccent(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md - 4,
                      vertical: AppSpacing.sm + 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.fieldFill,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _controller.accentAnswer.isEmpty
                                ? l10n.practiceAccentTapHint
                                : _controller.accentAnswer,
                            style: TextStyle(
                              color: _controller.accentAnswer.isEmpty
                                  ? AppColors.textTertiary
                                  : AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Text(
                  l10n.practiceKanjiLabel,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _controller.kanjiAnswer.isEmpty
                      ? l10n.practiceHandwritingHint
                      : _controller.kanjiAnswer,
                  style: TextStyle(
                    color: _controller.kanjiAnswer.isEmpty
                        ? AppColors.textTertiary
                        : AppColors.textPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (question.type == PracticeQuestionType.kanaToKanji && !answered) ...[
          const SizedBox(height: AppSpacing.md),
          HandwritingPanel(
            height: 360,
            onCandidateSelected: (text) => setState(
              () => _controller.updateKanji(_controller.kanjiAnswer + text),
            ),
            onDelete: _deleteLastKanji,
          ),
        ],
        if (!answered) ...[
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.practiceSubmitAction,
            onPressed: _controller.canSubmit ? _submit : null,
          ),
        ],
      ],
    );
  }

  /// Bottom area for kana questions: mode switch plus keyboard or canvas.
  Widget _buildDock(
    BuildContext context,
    AppLocalizations l10n,
    PracticeQuestion question,
  ) {
    if (question.type != PracticeQuestionType.kanjiToKana) {
      return const SizedBox.shrink();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SegmentedButton<_InputMode>(
          segments: [
            ButtonSegment(
              value: _InputMode.keyboard,
              label: Text(l10n.practiceInputModeKeyboard),
              icon: const Icon(Icons.keyboard_outlined),
            ),
            ButtonSegment(
              value: _InputMode.handwriting,
              label: Text(l10n.practiceInputModeHandwriting),
              icon: const Icon(Icons.draw_outlined),
            ),
          ],
          selected: {_mode},
          onSelectionChanged: (values) {
            if (values.isNotEmpty) {
              setState(() => _mode = values.first);
            }
          },
          showSelectedIcon: false,
        ),
        const SizedBox(height: AppSpacing.sm),
        KanaKeyboard(controller: _kana),
      ],
    );
  }

  /// Removes the last character of the accumulated handwritten kanji answer.
  void _deleteLastKanji() {
    final current = _controller.kanjiAnswer;
    if (current.isEmpty) {
      return;
    }
    final runes = current.runes.toList()..removeLast();
    setState(() => _controller.updateKanji(String.fromCharCodes(runes)));
  }

  Future<void> _editAccent(BuildContext context) async {
    final value = await showAccentKeyboard(
      context: context,
      initialValue: _controller.accentAnswer,
    );
    if (value == null || !mounted) {
      return;
    }
    setState(() => _controller.updateAccent(value));
  }

  Widget _buildFeedback(
    BuildContext context,
    AppLocalizations l10n,
    PracticeQuestion question,
  ) {
    final correct = _controller.lastCorrect == true;
    final showAnswer = !question.isChoice;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: correct ? AppColors.successSurface : AppColors.errorSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: correct ? AppColors.successBorder : AppColors.errorBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: correct ? AppColors.success : AppColors.error,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                correct ? l10n.practiceCorrectLabel : l10n.practiceWrongLabel,
                style: TextStyle(
                  color: correct ? AppColors.success : AppColors.error,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (showAnswer) ...[
            const SizedBox(height: AppSpacing.md - 4),
            Text(
              l10n.practiceYourAnswerLabel,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _describeGivenAnswer(question),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.practiceCorrectAnswerLabel,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              question.correctAnswerText,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _describeGivenAnswer(PracticeQuestion question) {
    switch (question.type) {
      case PracticeQuestionType.kanjiToKana:
        final accent = _controller.accentAnswer;
        return accent.isEmpty
            ? _controller.kanaAnswer
            : '${_controller.kanaAnswer}（$accent）';
      case PracticeQuestionType.kanaToKanji:
        return _controller.kanjiAnswer;
      case PracticeQuestionType.kanaToMeaning:
      case PracticeQuestionType.meaningToKana:
        return '';
    }
  }

  Widget _buildResult(BuildContext context, AppLocalizations l10n) {
    final percent = (_controller.accuracy * 100).round();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.xl),
          const Icon(
            Icons.emoji_events_outlined,
            size: 56,
            color: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.practiceResultTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppCard(
            child: Column(
              children: [
                _ResultRow(
                  label: l10n.practiceResultTotal,
                  value: '${_controller.total}',
                ),
                const SizedBox(height: AppSpacing.md),
                _ResultRow(
                  label: l10n.practiceResultCorrect,
                  value: '${_controller.correctCount}',
                  valueColor: AppColors.success,
                ),
                const SizedBox(height: AppSpacing.md),
                _ResultRow(
                  label: l10n.practiceResultWrong,
                  value: '${_controller.wrongCount}',
                  valueColor: AppColors.error,
                ),
                const SizedBox(height: AppSpacing.md),
                _ResultRow(
                  label: l10n.practiceResultAccuracy,
                  value: '$percent%',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(label: l10n.practiceAgainAction, onPressed: _restart),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size.fromHeight(54),
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
            child: Text(l10n.practiceBackHomeAction),
          ),
        ],
      ),
    );
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    _controller.submit();
  }

  void _next() {
    _controller.next();
    _kana.clear();
  }

  /// Replays the same questions in the same order.
  void _restart() {
    widget.session.reset();
    _controller.clearAnswer();
    _kana.clear();
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.showCorrect,
    required this.showWrong,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool showCorrect;
  final bool showWrong;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = showCorrect
        ? AppColors.success
        : showWrong
        ? AppColors.error
        : selected
        ? AppColors.primary
        : AppColors.border;
    final background = showCorrect
        ? AppColors.successSurface
        : showWrong
        ? AppColors.errorSurface
        : Colors.transparent;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md - 2,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 20,
                color: selected ? AppColors.primary : AppColors.textTertiary,
              ),
              const SizedBox(width: AppSpacing.md - 4),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
