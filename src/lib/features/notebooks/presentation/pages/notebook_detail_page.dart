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
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/batch_failure_dialog.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/loading_state_view.dart';
import '../../../../core/widgets/tag_chip.dart';
import '../../../../data/models/common/api_message.dart';
import '../../../../data/models/notebook/notebook.dart';
import '../../../../data/models/word/word.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/utils/auth_failure_handler.dart';
import '../../../words/presentation/pages/word_edit_page.dart';
import '../../../words/presentation/widgets/add_to_notebook_sheet.dart';
import '../../../words/presentation/widgets/word_actions_sheet.dart';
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
  final _searchController = TextEditingController();
  bool _isLoading = true;
  AppException? _error;
  List<Word> _words = const <Word>[];
  List<ApiMessage> _messages = const <ApiMessage>[];
  String? _searchQuery;
  bool _selectionMode = false;
  final Set<int> _selectedIds = <int>{};
  int _loadSequence = 0;

  bool get _isVirtual => widget.notebook.isVirtual;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() => _loadWords());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    if (_selectionMode) {
      return [
        IconButton(
          onPressed: _selectAllWords,
          tooltip: l10n.selectAllAction,
          icon: const Icon(Icons.select_all_rounded),
        ),
        IconButton(
          onPressed: _selectedIds.isEmpty ? null : _deleteSelectedWords,
          tooltip: l10n.deleteAction,
          icon: const Icon(Icons.delete_outline_rounded),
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
      if (_isVirtual)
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
              onRetry: () => _loadWords(query: _searchQuery),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadWords(query: _searchQuery),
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
          if (_isVirtual) ...[
            _ReadOnlyNotebookBanner(message: l10n.virtualNotebookReadOnlyHint),
            const SizedBox(height: AppSpacing.md),
          ],
          _NotebookHeader(notebook: widget.notebook),
          if (_isVirtual) ...[
            const SizedBox(height: AppSpacing.md),
            if (!_selectionMode) ...[
              AppTextField(
                label: l10n.wordGlobalSearchLabel,
                hint: l10n.wordSearchHint,
                prefixIcon: Icons.search,
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onFieldSubmitted: (_) => _submitSearch(),
                suffixIcon: IconButton(
                  onPressed: _submitSearch,
                  tooltip: l10n.wordGlobalSearchLabel,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                ),
              ),
              if (_searchQuery != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text(l10n.clearSearchAction),
                  ),
                ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.wordGlobalEffectHint,
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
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
                  selectable: _isVirtual,
                  onSelectionChanged: (selected) =>
                      _toggleWordSelection(word.id, selected),
                  onTap: () => _editWord(word),
                  onManage: () => _manageWord(word),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyWords(BuildContext context, AppLocalizations l10n) {
    if (_searchQuery != null) {
      return EmptyStateView(
        icon: Icons.search_off_rounded,
        title: l10n.wordSearchEmptyTitle,
        description: l10n.wordSearchEmptyDescription,
        actionLabel: l10n.clearSearchAction,
        onAction: _clearSearch,
      );
    }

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

  Future<void> _loadWords({String? query}) async {
    if (!mounted) {
      return;
    }
    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      return;
    }
    final requestId = ++_loadSequence;

    final normalizedQuery = query?.trim();
    final effectiveQuery = normalizedQuery == null || normalizedQuery.isEmpty
        ? null
        : normalizedQuery;
    final queryChanged = effectiveQuery != _searchQuery;

    setState(() {
      if (queryChanged) {
        _words = const <Word>[];
        _messages = const <ApiMessage>[];
      }
      _isLoading = true;
      _error = null;
      _searchQuery = effectiveQuery;
      _selectionMode = false;
      _selectedIds.clear();
    });

    try {
      final service = ref.read(wordServiceProvider);
      final result = effectiveQuery == null
          ? await service.wordsOf(session, widget.notebook.id)
          : await service.search(session, effectiveQuery);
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

  void _submitSearch() {
    _loadWords(query: _searchController.text);
  }

  void _clearSearch() {
    _searchController.clear();
    _loadWords();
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
    _searchController.clear();
    await _loadWords();
  }

  Future<void> _editWord(Word word) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => WordEditPage.edit(word: word)),
    );
    if (!mounted || updated != true) {
      return;
    }
    await _loadWords(query: _searchQuery);
  }

  Future<void> _manageWord(Word word) async {
    final action = await showWordActionsSheet(
      context: context,
      word: word,
      isVirtualNotebook: _isVirtual,
    );
    if (!mounted || action == null) {
      return;
    }

    if (action == WordAction.editContent) {
      await _editWord(word);
      return;
    }
    if (action == WordAction.addToNotebook) {
      await _addWordToOtherNotebook(word);
      return;
    }
    if (action == WordAction.removeFromNotebook) {
      await _removeWordFromCurrentNotebook(word);
      return;
    }
    await _deleteWord(word);
  }

  Future<void> _addWordToOtherNotebook(Word word) async {
    final l10n = AppLocalizations.of(context);
    final target = await showModalBottomSheet<Notebook>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddToNotebookSheet(
        word: word,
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

    try {
      await ref
          .read(vocabularyNotebookServiceProvider)
          .addWord(session: session, wordId: word.id, notebookId: target.id);
      if (!mounted) {
        return;
      }
      _showMessage(l10n.wordAddedToNotebook(target.name));
      await _loadWords(query: _searchQuery);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      if (error.isAuthenticationFailure) {
        await handleAuthFailure(context, ref);
        return;
      }
      _showMessage(
        error.apiCode == ApiErrorCode.invalidParameter
            ? l10n.wordAssociationRejected
            : ErrorMapper.userMessage(error, l10n),
      );
      await _loadWords(query: _searchQuery);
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
      await _loadWords(query: _searchQuery);
    }
  }

  Future<void> _removeWordFromCurrentNotebook(Word word) async {
    if (_isVirtual) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.removeWordFromNotebookTitle,
      message: l10n.removeWordFromNotebookMessage(widget.notebook.name),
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

    try {
      await ref
          .read(vocabularyNotebookServiceProvider)
          .removeWord(
            session: session,
            wordId: word.id,
            notebookId: widget.notebook.id,
          );
      if (!mounted) {
        return;
      }
      _showMessage(l10n.wordRemovedFromNotebook);
      await _loadWords(query: _searchQuery);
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
    }
  }

  Future<void> _deleteWord(Word word) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.deleteWordConfirmTitle,
      message: l10n.deleteWordConfirmMessage,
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

    try {
      await ref.read(wordServiceProvider).delete(session: session, id: word.id);
      if (!mounted) {
        return;
      }
      _showMessage(l10n.wordDeleted);
      await _loadWords(query: _searchQuery);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      if (error.isAuthenticationFailure) {
        await handleAuthFailure(context, ref);
        return;
      }
      if (!mounted) {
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
    }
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

  Future<void> _deleteSelectedWords() async {
    final l10n = AppLocalizations.of(context);
    final ids = _selectedIds.toList();
    if (ids.isEmpty) {
      return;
    }

    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.deleteSelectedWordsTitle,
      message: l10n.deleteSelectedWordsMessage(ids.length),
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

    try {
      final failures = await ref
          .read(wordServiceProvider)
          .deleteBatch(session: session, ids: ids);
      if (!mounted) {
        return;
      }
      if (failures.isEmpty) {
        _exitSelection();
        _showMessage(l10n.wordsDeleted);
        await _loadWords(query: _searchQuery);
        return;
      }

      await _loadWords(query: _searchQuery);
      if (!mounted) {
        return;
      }
      final failedIds = failures
          .map((failure) => failure.id)
          .whereType<int>()
          .toSet();
      setState(() {
        _selectionMode = failedIds.isNotEmpty;
        _selectedIds
          ..clear()
          ..addAll(failedIds);
      });
      await showBatchDeleteFailuresDialog(context: context, failures: failures);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      if (error.isAuthenticationFailure) {
        await handleAuthFailure(context, ref);
        return;
      }
      if (!mounted) {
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
          if (notebook.tags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.tagsLabel,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: notebook.tags
                  .map((tag) => TagChip(label: tag))
                  .toList(),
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
