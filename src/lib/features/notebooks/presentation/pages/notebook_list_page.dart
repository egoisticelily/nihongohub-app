import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/widgets/batch_failure_dialog.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/loading_state_view.dart';
import '../../../../data/models/notebook/notebook.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/utils/auth_failure_handler.dart';
import 'notebook_edit_page.dart';
import '../widgets/notebook_card.dart';
import '../widgets/tag_filter_bar.dart';

/// P5 notebook list, the home tab.
///
/// Data comes from `/notebooks/list`; a selected tag uses `/search-by-tag`.
/// The virtual default notebook is never injected before a response and is
/// always rendered read-only when the response includes it.
class NotebookListPage extends ConsumerStatefulWidget {
  const NotebookListPage({super.key, this.onOpenNotebook});

  final ValueChanged<Notebook>? onOpenNotebook;

  @override
  ConsumerState<NotebookListPage> createState() => _NotebookListPageState();
}

class _NotebookListPageState extends ConsumerState<NotebookListPage> {
  bool _isLoading = true;
  AppException? _error;
  List<Notebook> _notebooks = const <Notebook>[];
  List<String> _allTags = const <String>[];
  String? _selectedTag;
  bool _selectionMode = false;
  final Set<int> _selectedIds = <int>{};
  int _loadSequence = 0;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() => _load(clearData: true));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasSelectable = _notebooks.any((notebook) => !notebook.isVirtual);

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          _selectionMode
              ? l10n.notebooksSelectedCount(_selectedIds.length)
              : l10n.notebooksPageTitle,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        actions: _buildActions(l10n, hasSelectable),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: _buildBody(context, l10n),
      ),
    );
  }

  List<Widget> _buildActions(AppLocalizations l10n, bool hasSelectable) {
    if (_selectionMode) {
      return [
        IconButton(
          onPressed: _selectAll,
          tooltip: l10n.selectAllAction,
          icon: const Icon(Icons.select_all_rounded),
        ),
        IconButton(
          onPressed: _selectedIds.isEmpty ? null : _deleteSelected,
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
        onPressed: hasSelectable ? _enterSelection : null,
        tooltip: l10n.batchSelectAction,
        icon: const Icon(Icons.checklist_rounded),
      ),
      IconButton(
        onPressed: _openCreate,
        tooltip: l10n.newNotebookAction,
        icon: const Icon(Icons.add),
      ),
      const SizedBox(width: AppSpacing.sm),
    ];
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_isLoading && _notebooks.isEmpty) {
      return const LoadingStateView();
    }

    final error = _error;
    if (error != null && _notebooks.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ErrorStateView(
              message: ErrorMapper.userMessage(error, l10n),
              onRetry: () => _load(tag: _selectedTag, clearData: true),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(tag: _selectedTag),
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
          Text(
            l10n.tagFilterTitle,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TagFilterBar(
            tags: _allTags,
            selectedTag: _selectedTag,
            onTagSelected: _selectTag,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_notebooks.isEmpty)
            _buildEmptyState(context, l10n)
          else
            ..._notebooks.map(
              (notebook) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: NotebookCard(
                  notebook: notebook,
                  selectionMode: _selectionMode,
                  selected: _selectedIds.contains(notebook.id),
                  onSelectionChanged: (selected) =>
                      _toggleSelection(notebook.id, selected),
                  onTap: widget.onOpenNotebook == null
                      ? null
                      : () => widget.onOpenNotebook!(notebook),
                  onEditNotebook: notebook.isVirtual
                      ? null
                      : () => _editNotebook(notebook),
                  onDelete: notebook.isVirtual
                      ? null
                      : () => _deleteNotebook(notebook),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    if (_selectedTag != null) {
      return EmptyStateView(
        icon: Icons.filter_alt_off_outlined,
        title: l10n.notebookFilterEmptyTitle,
        description: l10n.notebookFilterEmptyDescription,
        actionLabel: l10n.clearFilterAction,
        onAction: () => _selectTag(null),
      );
    }

    return EmptyStateView(
      icon: Icons.collections_bookmark_outlined,
      title: l10n.notebooksEmptyTitle,
      description: l10n.notebooksEmptyDescription,
      actionLabel: l10n.newNotebookAction,
      onAction: _openCreate,
    );
  }

  Future<void> _load({String? tag, bool clearData = false}) async {
    if (!mounted) {
      return;
    }
    final session = ref.read(authControllerProvider).session;
    if (session == null) {
      return;
    }
    final requestId = ++_loadSequence;

    setState(() {
      if (clearData) {
        _notebooks = const <Notebook>[];
        _selectionMode = false;
        _selectedIds.clear();
      }
      _isLoading = true;
      _error = null;
      _selectedTag = tag;
    });

    try {
      final service = ref.read(vocabularyNotebookServiceProvider);
      final notebooks = tag == null
          ? await service.list(session)
          : await service.searchByTag(session, tag);
      if (!mounted || requestId != _loadSequence) {
        return;
      }
      setState(() {
        _notebooks = notebooks;
        if (tag == null) {
          _allTags = _collectTags(notebooks);
        }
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
      _handleLoadError(error, l10n: AppLocalizations.of(context));
    } catch (error) {
      if (!mounted || requestId != _loadSequence) {
        return;
      }
      _handleLoadError(
        AppException(AppErrorType.unknown, cause: error),
        l10n: AppLocalizations.of(context),
      );
    }
  }

  void _handleLoadError(AppException error, {required AppLocalizations l10n}) {
    if (_notebooks.isEmpty) {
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

  List<String> _collectTags(List<Notebook> notebooks) {
    final tags = <String>{};
    for (final notebook in notebooks) {
      tags.addAll(notebook.tags);
    }
    final result = tags.toList()..sort();
    return result;
  }

  void _selectTag(String? tag) {
    if (tag == _selectedTag) {
      return;
    }
    _load(tag: tag, clearData: true);
  }

  Future<void> _openCreate() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const NotebookEditPage.create()),
    );
    if (!mounted || created != true) {
      return;
    }
    await _load(tag: null, clearData: true);
  }

  Future<void> _editNotebook(Notebook notebook) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NotebookEditPage.edit(notebook: notebook),
      ),
    );
    if (!mounted || updated != true) {
      return;
    }
    await _load(tag: _selectedTag);
  }

  Future<void> _deleteNotebook(Notebook notebook) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.notebookDeleteConfirmTitle,
      message: l10n.notebookDeleteConfirmMessage,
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
      await ref
          .read(vocabularyNotebookServiceProvider)
          .delete(session: session, notebook: notebook);
      if (!mounted) {
        return;
      }
      _showMessage(l10n.notebookDeleted);
      await _load(tag: _selectedTag);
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
    final hasSelectable = _notebooks.any((notebook) => !notebook.isVirtual);
    if (!hasSelectable) {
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

  void _toggleSelection(int id, bool selected) {
    setState(() {
      if (selected) {
        _selectedIds.add(id);
      } else {
        _selectedIds.remove(id);
      }
    });
  }

  void _selectAll() {
    setState(() {
      _selectedIds
        ..clear()
        ..addAll(
          _notebooks
              .where((notebook) => !notebook.isVirtual)
              .map((notebook) => notebook.id),
        );
    });
  }

  Future<void> _deleteSelected() async {
    final l10n = AppLocalizations.of(context);
    final ids = _selectedIds.toList();
    if (ids.isEmpty) {
      return;
    }

    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.deleteSelectedNotebooksTitle,
      message: l10n.deleteSelectedNotebooksMessage(ids.length),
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
          .read(vocabularyNotebookServiceProvider)
          .deleteBatch(session: session, ids: ids);
      if (!mounted) {
        return;
      }
      if (failures.isEmpty) {
        _exitSelection();
        _showMessage(l10n.notebooksDeleted);
        await _load(tag: _selectedTag);
        return;
      }

      await _load(tag: _selectedTag);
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
