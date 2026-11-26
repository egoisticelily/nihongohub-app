import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/api_error_code.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/loading_state_view.dart';
import '../../../../data/models/auth/auth_session.dart';
import '../../../../data/models/common/api_message.dart';
import '../../../../data/models/notebook/notebook.dart';
import '../../../../data/models/word/word.dart';
import '../../../../services/diagnostics/batch_operation_runner.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/utils/auth_failure_handler.dart';
import '../../../words/presentation/pages/word_detail_page.dart';
import '../../../words/presentation/pages/word_edit_page.dart';
import '../../../words/presentation/utils/word_actions.dart';
import '../../../words/presentation/widgets/batch_add_to_notebook_sheet.dart';
import '../../../words/presentation/widgets/batch_operation_result_dialog.dart';
import '../../../words/presentation/widgets/batch_word_actions_sheet.dart';
import '../../../words/presentation/widgets/word_card.dart';

/// P7 notebook detail and word list.
///
/// Every notebook, including `id: -1`, loads its words through
/// `search-by-notebook(id)`. Normal notebooks can create a word and associate
/// it with the current notebook, and both notebook types expose the word action
/// panel. The virtual default notebook is only a source: it can never be an
/// association target and does not offer "remove from current notebook".
class NotebookDetailPage extends ConsumerStatefulWidget {
  const NotebookDetailPage({super.key, required this.notebook});

  final Notebook notebook;

  @override
  ConsumerState<NotebookDetailPage> createState() => _NotebookDetailPageState();
}

class _NotebookDetailPageState extends ConsumerState<NotebookDetailPage> {
  bool _isLoading = true;
  AppException? _error;
  List<Word> _words = const <Word>[];
  List<ApiMessage> _messages = const <ApiMessage>[];
  bool _selectionMode = false;
  final Set<int> _selectedIds = <int>{};
  bool _isBatchProcessing = false;
  int _loadSequence = 0;

  bool get _isVirtual => widget.notebook.isVirtual;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() => _loadWords());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = _isVirtual ? l10n.defaultNotebookTitle : widget.notebook.name;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            _selectionMode
                ? l10n.wordsSelectedCount(_selectedIds.length)
                : title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          actions: _buildActions(l10n),
        ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: _buildBody(context, l10n),
        ),
      ),
    );
  }

  List<Widget> _buildActions(AppLocalizations l10n) {
    if (_isBatchProcessing) {
      return const <Widget>[];
    }
    if (_selectionMode) {
      return [
        IconButton(
          onPressed: _selectAllWords,
          tooltip: l10n.selectAllAction,
          icon: const Icon(Icons.select_all_rounded),
        ),
        IconButton(
          onPressed: _selectedIds.isEmpty ? null : _openBatchWordActions,
          tooltip: l10n.batchWordActionsLabel,
          icon: const Icon(Icons.more_horiz_rounded),
        ),
        IconButton(
          onPressed: _exitSelection,
          tooltip: l10n.exitSelectionAction,
          icon: const Icon(Icons.close_rounded),
        ),
        const SizedBox(width: AppSpacing.sm),
      ];
    }

    return [
      IconButton(
        onPressed: _createWord,
        tooltip: _isVirtual ? l10n.newWordAction : l10n.addWordAction,
        icon: const Icon(Icons.add),
      ),
      IconButton(
        onPressed: _words.isEmpty ? null : _enterSelection,
        tooltip: l10n.batchSelectAction,
        icon: const Icon(Icons.checklist_rounded),
      ),
      const SizedBox(width: AppSpacing.sm),
    ];
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_isLoading && _words.isEmpty) {
      return const LoadingStateView();
    }

    final error = _error;
    if (error != null && _words.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ErrorStateView(
              message: ErrorMapper.userMessage(error, l10n),
              onRetry: () => _loadWords(refresh: true),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadWords(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: [
          if (_isLoading) ...[
            const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_isBatchProcessing) ...[
            const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.batchOperationInProgress,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_isVirtual) ...[
            _ReadOnlyNotebookBanner(message: l10n.virtualNotebookReadOnlyHint),
            const SizedBox(height: AppSpacing.md),
          ],
          _NotebookHeader(notebook: widget.notebook),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.notebookWordsSectionTitle,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            l10n.wordManagementHint,
            style: const TextStyle(
              color: AppColors.textTertiary,
              fontSize: 11,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_messages.isNotEmpty) ...[
            _PartialLoadBanner(
              message: l10n.wordPartialLoadWarning(_messages.length),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (_words.isEmpty)
            _buildEmptyWords(context, l10n)
          else
            ..._words.map(
              (word) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: WordCard(
                  word: word,
                  showNotInNotebookHint: _isVirtual,
                  selectionMode: _selectionMode,
                  selected: _selectedIds.contains(word.id),
                  selectable: true,
                  onSelectionChanged: (selected) =>
                      _toggleWordSelection(word.id, selected),
                  onTap: () => _openWordDetail(word),
                  onManage: () => _manageWord(word),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyWords(BuildContext context, AppLocalizations l10n) {
    if (_isVirtual) {
      return EmptyStateView(
        icon: Icons.menu_book_outlined,
        title: l10n.wordsEmptyTitle,
        description: l10n.wordsEmptyDescription,
        actionLabel: l10n.newWordAction,
        onAction: _createWord,
      );
    }

    return EmptyStateView(
      icon: Icons.menu_book_outlined,
      title: l10n.notebookWordsEmptyTitle,
      description: l10n.notebookWordsEmptyDescription,
      actionLabel: l10n.addWordAction,
      onAction: _createWord,
    );
  }

  Future<void> _loadWords({bool refresh = false}) async {
    if (!mounted) {
      return;
    }
    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      return;
    }
    final requestId = ++_loadSequence;

    setState(() {
      _isLoading = true;
      _error = null;
      _selectionMode = false;
      _selectedIds.clear();
    });

    try {
      final result = await ref
          .read(notebookWordsCacheProvider)
          .load(
            session: session,
            notebookId: widget.notebook.id,
            refresh: refresh,
          );
      if (!mounted || requestId != _loadSequence) {
        return;
      }
      setState(() {
        _words = result.words;
        _messages = result.messages;
        _isLoading = false;
      });
    } on AppException catch (error) {
      if (!mounted || requestId != _loadSequence) {
        return;
      }
      if (error.isAuthenticationFailure) {
        await handleAuthFailure(context, ref);
        return;
      }
      _handleWordLoadError(error, l10n: AppLocalizations.of(context));
    } catch (error) {
      if (!mounted || requestId != _loadSequence) {
        return;
      }
      _handleWordLoadError(
        AppException(AppErrorType.unknown, cause: error),
        l10n: AppLocalizations.of(context),
      );
    }
  }

  void _handleWordLoadError(
    AppException error, {
    required AppLocalizations l10n,
  }) {
    if (_words.isEmpty) {
      setState(() {
        _isLoading = false;
        _error = error;
      });
      return;
    }
    setState(() {
      _isLoading = false;
    });
    _showMessage(ErrorMapper.userMessage(error, l10n));
  }

  Future<void> _reloadAfterMutation() async {
    ref.read(notebookWordsCacheProvider).clear();
    await _loadWords(refresh: true);
  }

  Future<void> _createWord() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _isVirtual
            ? const WordEditPage.create()
            : WordEditPage.create(addToNotebook: widget.notebook),
      ),
    );
    if (!mounted || created != true) {
      return;
    }
    await _reloadAfterMutation();
  }

  Future<void> _openWordDetail(Word word) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            WordDetailPage(word: word, currentNotebook: widget.notebook),
      ),
    );
    if (!mounted || changed != true) {
      return;
    }
    await _reloadAfterMutation();
  }

  Future<void> _manageWord(Word word) async {
    final changed = await showAndHandleWordActions(
      context: context,
      ref: ref,
      word: word,
      currentNotebook: widget.notebook,
    );
    if (!mounted || !changed) {
      return;
    }
    await _reloadAfterMutation();
  }

  void _enterSelection() {
    if (_words.isEmpty) {
      return;
    }
    setState(() {
      _selectionMode = true;
      _selectedIds.clear();
    });
  }

  void _exitSelection() {
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  void _toggleWordSelection(int id, bool selected) {
    setState(() {
      if (selected) {
        _selectedIds.add(id);
      } else {
        _selectedIds.remove(id);
      }
    });
  }

  void _selectAllWords() {
    setState(() {
      _selectedIds
        ..clear()
        ..addAll(_words.map((word) => word.id));
    });
  }

  List<Word> _selectedWords() {
    return _words.where((word) => _selectedIds.contains(word.id)).toList();
  }

  Future<void> _openBatchWordActions() async {
    final words = _selectedWords();
    if (words.isEmpty || _isBatchProcessing) {
      return;
    }

    final action = await showBatchWordActionsSheet(
      context: context,
      count: words.length,
      canRemoveFromCurrentNotebook: !_isVirtual,
    );
    if (!mounted || action == null) {
      return;
    }

    if (action == BatchWordAction.delete) {
      await _confirmBatchDelete(words);
      return;
    }
    if (action == BatchWordAction.addToNotebook) {
      await _batchAddToNotebook(words);
      return;
    }
    await _confirmBatchRemove(words);
  }

  Future<void> _confirmBatchDelete(List<Word> words) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.deleteSelectedWordsTitle,
      message: l10n.deleteSelectedWordsMessage(words.length),
      confirmLabel: l10n.confirmAction,
      cancelLabel: l10n.cancelAction,
      isDestructive: true,
    );
    if (confirmed != true || !mounted) {
      return;
    }

    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      return;
    }
    await _runBatch(
      session: session,
      operation: BatchOperationKind.deleteWords,
      words: words,
      notebookId: _isVirtual ? null : widget.notebook.id,
      action: (word) =>
          ref.read(wordServiceProvider).delete(session: session, id: word.id),
    );
  }

  Future<void> _batchAddToNotebook(List<Word> words) async {
    final target = await showModalBottomSheet<Notebook>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BatchAddToNotebookSheet(
        count: words.length,
        currentNotebookId: _isVirtual ? null : widget.notebook.id,
      ),
    );
    if (!mounted || target == null) {
      return;
    }

    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      return;
    }
    final notebookService = ref.read(vocabularyNotebookServiceProvider);
    await _runBatch(
      session: session,
      operation: BatchOperationKind.addToNotebook,
      words: words,
      notebookId: target.id,
      action: (word) async {
        try {
          await notebookService.addWord(
            session: session,
            wordId: word.id,
            notebookId: target.id,
          );
        } on AppException catch (error) {
          // 1004 means the association already exists; the desired state is
          // already reached for a batch add.
          if (error.apiCode == ApiErrorCode.invalidParameter) {
            return;
          }
          rethrow;
        }
      },
    );
  }

  Future<void> _confirmBatchRemove(List<Word> words) async {
    if (_isVirtual) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.removeSelectedWordsTitle,
      message: l10n.removeSelectedWordsMessage(words.length),
      confirmLabel: l10n.removeFromCurrentNotebookAction,
      cancelLabel: l10n.cancelAction,
      isDestructive: true,
    );
    if (confirmed != true || !mounted) {
      return;
    }

    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      return;
    }
    final notebookService = ref.read(vocabularyNotebookServiceProvider);
    await _runBatch(
      session: session,
      operation: BatchOperationKind.removeFromNotebook,
      words: words,
      notebookId: widget.notebook.id,
      action: (word) async {
        await notebookService.removeWord(
          session: session,
          wordId: word.id,
          notebookId: widget.notebook.id,
        );
      },
    );
  }

  Future<void> _runBatch({
    required AuthSession session,
    required BatchOperationKind operation,
    required List<Word> words,
    required Future<void> Function(Word word) action,
    int? notebookId,
  }) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _isBatchProcessing = true;
    });

    try {
      final report = await ref
          .read(batchOperationRunnerProvider)
          .run(
            session: session,
            operation: operation,
            words: words,
            action: action,
            notebookId: notebookId,
          );
      if (!mounted) {
        return;
      }
      ref.read(notebookWordsCacheProvider).clear();
      await _loadWords(refresh: true);
      if (!mounted) {
        return;
      }
      _exitSelection();
      await showBatchOperationResultDialog(context: context, report: report);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      if (error.isAuthenticationFailure) {
        await handleAuthFailure(context, ref);
        return;
      }
      _showMessage(ErrorMapper.userMessage(error, l10n));
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(
        ErrorMapper.userMessage(
          AppException(AppErrorType.unknown, cause: error),
          l10n,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isBatchProcessing = false;
        });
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

class _NotebookHeader extends StatelessWidget {
  const _NotebookHeader({required this.notebook});

  final Notebook notebook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = notebook.isVirtual
        ? l10n.defaultNotebookTitle
        : notebook.name;
    final note = notebook.note?.trim() ?? '';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.collections_bookmark_outlined,
                  color: AppColors.primary,
                  size: 23,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notebook.isReadOnly
                          ? l10n.readOnlyLabel
                          : l10n.notebookWordsSectionTitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.notebookNoteLabel,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              note,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReadOnlyNotebookBanner extends StatelessWidget {
  const _ReadOnlyNotebookBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warningSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.warningBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.warning,
            size: 18,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.warning,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PartialLoadBanner extends StatelessWidget {
  const _PartialLoadBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.warningSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.warningBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.warning,
            size: 18,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.warning,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
