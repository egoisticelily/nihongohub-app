import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../data/models/auth/auth_session.dart';
import '../../../../data/models/notebook/notebook.dart';
import '../../../../data/models/word/word.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/utils/auth_failure_handler.dart';
import '../controllers/practice_scope_selection.dart';

/// Per-notebook word loading state inside the scope page.
class _NotebookWords {
  _NotebookWords({required this.notebook});

  final Notebook notebook;
  bool isLoading = true;
  bool isExpanded = false;
  AppException? error;
  List<Word> words = const <Word>[];
}

/// Lets the user pick whole notebooks or individual words across notebooks.
///
/// Returns the selected [Word] list through [Navigator.pop].
class PracticeScopePage extends ConsumerStatefulWidget {
  const PracticeScopePage({super.key, this.initialSelection = const <Word>[]});

  final List<Word> initialSelection;

  @override
  ConsumerState<PracticeScopePage> createState() => _PracticeScopePageState();
}

class _PracticeScopePageState extends ConsumerState<PracticeScopePage> {
  final _selection = PracticeScopeSelection();
  final List<_NotebookWords> _notebooks = <_NotebookWords>[];
  bool _isLoadingNotebooks = true;
  AppException? _notebooksError;

  @override
  void initState() {
    super.initState();
    _selection.setInitial(widget.initialSelection);
    _selection.addListener(_onSelectionChanged);
    Future<void>.microtask(_loadNotebooks);
  }

  @override
  void dispose() {
    _selection
      ..removeListener(_onSelectionChanged)
      ..dispose();
    super.dispose();
  }

  void _onSelectionChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadNotebooks() async {
    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      return;
    }
    setState(() {
      _isLoadingNotebooks = true;
      _notebooksError = null;
    });

    try {
      final notebooks = await ref
          .read(vocabularyNotebookServiceProvider)
          .list(session);
      if (!mounted) {
        return;
      }
      setState(() {
        _notebooks
          ..clear()
          ..addAll(
            notebooks.map((notebook) => _NotebookWords(notebook: notebook)),
          );
        _isLoadingNotebooks = false;
      });
      for (final entry in _notebooks) {
        await _loadWords(entry, session);
      }
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      if (error.isAuthenticationFailure) {
        await handleAuthFailure(context, ref);
        return;
      }
      setState(() {
        _isLoadingNotebooks = false;
        _notebooksError = error;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoadingNotebooks = false;
        _notebooksError = AppException(AppErrorType.unknown, cause: error);
      });
    }
  }

  Future<void> _loadWords(_NotebookWords entry, AuthSession session) async {
    if (!mounted) {
      return;
    }
    setState(() {
      entry.isLoading = true;
      entry.error = null;
    });

    try {
      final result = await ref
          .read(notebookWordsCacheProvider)
          .load(session: session, notebookId: entry.notebook.id);
      if (!mounted) {
        return;
      }
      setState(() {
        entry.words = result.words;
        entry.isLoading = false;
      });
      _selection.registerNotebook(entry.notebook.id, result.words);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      if (error.isAuthenticationFailure) {
        await handleAuthFailure(context, ref);
        return;
      }
      setState(() {
        entry.isLoading = false;
        entry.error = error;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        entry.isLoading = false;
        entry.error = AppException(AppErrorType.unknown, cause: error);
      });
    }
  }

  void _confirm() {
    Navigator.of(context).pop(_selection.words);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            l10n.practiceScopeTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(child: _buildBody(context, l10n)),
              _buildFooter(context, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_isLoadingNotebooks) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = _notebooksError;
    if (error != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.practiceScopeLoadFailed,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ErrorMapper.userMessage(error, l10n),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: l10n.retryAction, onPressed: _loadNotebooks),
              ],
            ),
          ),
        ),
      );
    }

    if (_notebooks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.collections_bookmark_outlined,
                color: AppColors.textTertiary,
                size: 40,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.practiceScopeEmptyTitle,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      itemCount: _notebooks.length,
      itemBuilder: (context, index) =>
          _buildNotebook(context, l10n, _notebooks[index]),
    );
  }

  Widget _buildNotebook(
    BuildContext context,
    AppLocalizations l10n,
    _NotebookWords entry,
  ) {
    final notebook = entry.notebook;
    final allSelected = _selection.isNotebookFullySelected(notebook.id);
    final hasWords = entry.words.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() {
                      entry.isExpanded = !entry.isExpanded;
                    }),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notebook.isVirtual
                              ? l10n.defaultNotebookTitle
                              : notebook.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        if (entry.isLoading)
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Text(
                            l10n.practiceScopeNotebookWords(entry.words.length),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (hasWords)
                  TextButton(
                    onPressed: () => _selection.setNotebook(
                      notebook.id,
                      selected: !allSelected,
                    ),
                    child: Text(
                      allSelected
                          ? l10n.practiceScopeDeselectNotebook
                          : l10n.practiceScopeSelectNotebook,
                    ),
                  ),
                IconButton(
                  onPressed: () => setState(() {
                    entry.isExpanded = !entry.isExpanded;
                  }),
                  tooltip: l10n.practiceScopeExpandTooltip,
                  icon: Icon(
                    entry.isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          if (entry.isExpanded) ...[
            const Divider(height: 1),
            _buildWords(context, l10n, entry),
          ],
        ],
      ),
    );
  }

  Widget _buildWords(
    BuildContext context,
    AppLocalizations l10n,
    _NotebookWords entry,
  ) {
    if (entry.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final error = entry.error;
    if (error != null) {
      final session = ref.read(authControllerProvider).session;
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.practiceScopeWordsLoadFailed,
                style: const TextStyle(color: AppColors.error, fontSize: 13),
              ),
            ),
            TextButton(
              onPressed: session == null
                  ? null
                  : () => _loadWords(entry, session),
              child: Text(l10n.retryAction),
            ),
          ],
        ),
      );
    }

    if (entry.words.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(
          l10n.practiceScopeEmptyDescription,
          style: const TextStyle(
            color: AppColors.textTertiary,
            fontSize: 12,
            height: 1.5,
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final word in entry.words)
          CheckboxListTile(
            value: _selection.isSelected(word.id),
            onChanged: (_) => setState(() => _selection.toggle(word)),
            title: Text(
              word.kannji?.trim().isNotEmpty == true
                  ? '${word.kannji}（${word.kana}）'
                  : word.kana,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              word.meaning,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
            ),
          ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context, AppLocalizations l10n) {
    final count = _selection.count;
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.practiceScopeSelectedCount(count),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (count > 0)
              TextButton(
                onPressed: () => setState(_selection.clear),
                child: Text(l10n.practiceScopeClearAction),
              ),
            FilledButton(
              onPressed: count > 0 ? _confirm : null,
              child: Text(l10n.practiceScopeApplyAction),
            ),
          ],
        ),
      ),
    );
  }
}
