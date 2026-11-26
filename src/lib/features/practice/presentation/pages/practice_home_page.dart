import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../data/models/word/word.dart';
import '../../../../services/practice/models/practice_direction.dart';
import '../../../../services/practice/models/practice_scope.dart';
import '../../../../services/practice/models/practice_question.dart';
import 'practice_scope_page.dart';
import 'practice_session_page.dart';
import '../widgets/direction_selector.dart';

/// Question count presets offered before a session. `null` means "all".
const List<int?> _countOptions = <int?>[10, 20, 50, null];
const int _defaultCount = 20;

/// P8 practice home: pick a scope, a direction and a question count, then
/// start a local session.
class PracticeHomePage extends ConsumerStatefulWidget {
  const PracticeHomePage({super.key});

  @override
  ConsumerState<PracticeHomePage> createState() => _PracticeHomePageState();
}

class _PracticeHomePageState extends ConsumerState<PracticeHomePage> {
  PracticeDirection _direction = PracticeDirection.kanaKanji;
  int? _count = _defaultCount;
  List<Word> _selectedWords = const <Word>[];
  bool _isStarting = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          l10n.practicePageTitle,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          children: [
            _buildIntro(context, l10n),
            const SizedBox(height: AppSpacing.lg),
            _buildScope(context, l10n),
            const SizedBox(height: AppSpacing.lg),
            _buildDirection(context, l10n),
            const SizedBox(height: AppSpacing.lg),
            _buildCount(context, l10n),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: l10n.startPracticeAction,
              isLoading: _isStarting,
              onPressed: _start,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntro(BuildContext context, AppLocalizations l10n) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.assignment_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.practiceIntroTitle,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.practiceIntroDescription,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScope(BuildContext context, AppLocalizations l10n) {
    final hasSelection = _selectedWords.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitle(l10n.practiceScopeLabel),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            onTap: _pickScope,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.collections_bookmark_outlined,
                      color: AppColors.primary,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasSelection
                              ? l10n.practiceScopeWordCount(
                                  _selectedWords.length,
                                )
                              : l10n.practiceScopePlaceholder,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.practiceScopeHint,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.expand_more_rounded,
                    color: AppColors.textTertiary,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDirection(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitle(l10n.practiceDirectionLabel),
        const SizedBox(height: AppSpacing.sm),
        DirectionSelector(
          selected: _direction,
          onChanged: (value) => setState(() => _direction = value),
        ),
      ],
    );
  }

  Widget _buildCount(BuildContext context, AppLocalizations l10n) {
    final eligible = _eligibleCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitle(l10n.practiceCountLabel),
        if (_selectedWords.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            l10n.practiceCountAvailable(eligible),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final option in _countOptions)
              ChoiceChip(
                label: Text(option == null ? l10n.practiceCountAll : '$option'),
                selected: _count == option,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _count = option);
                  }
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  /// Words in the current scope that the selected direction can ask about.
  int get _eligibleCount {
    if (_direction == PracticeDirection.kanaKanji) {
      return _selectedWords.where(wordHasKanji).length;
    }
    return _selectedWords.length;
  }

  Future<void> _pickScope() async {
    final result = await Navigator.of(context).push<List<Word>>(
      MaterialPageRoute(
        builder: (_) => PracticeScopePage(initialSelection: _selectedWords),
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() => _selectedWords = result);
  }

  Future<void> _start() async {
    final l10n = AppLocalizations.of(context);
    if (_eligibleCount == 0) {
      _showMessage(
        _selectedWords.isEmpty
            ? l10n.practiceScopePlaceholder
            : l10n.practiceNoEligibleWords,
      );
      return;
    }

    if (_direction == PracticeDirection.kanaKanji) {
      final excluded = _selectedWords.length - _eligibleCount;
      if (excluded > 0) {
        final proceed = await showConfirmDialog(
          context: context,
          title: l10n.practiceExcludeNoKanjiTitle,
          message: l10n.practiceExcludeNoKanjiMessage(excluded),
          confirmLabel: l10n.practiceContinueAction,
          cancelLabel: l10n.cancelAction,
        );
        if (proceed != true || !mounted) {
          return;
        }
      }
    }

    setState(() => _isStarting = true);
    try {
      final session = ref
          .read(practiceServiceProvider)
          .createSession(
            scope: PracticeScope(words: _selectedWords),
            direction: _direction,
            limit: _count,
          );
      if (!mounted) {
        return;
      }
      if (session.questions.isEmpty) {
        _showMessage(l10n.practiceNoQuestions);
        return;
      }
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => PracticeSessionPage(session: session),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isStarting = false);
      }
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
