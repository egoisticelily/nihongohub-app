import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../data/models/notebook/notebook.dart';
import '../../../../data/models/word/word.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/utils/auth_failure_handler.dart';

/// Bottom sheet that lets the user associate a word with another real
/// notebook. The default notebook, the current notebook and already associated
/// notebooks are not listed.
class AddToNotebookSheet extends ConsumerStatefulWidget {
  const AddToNotebookSheet({
    super.key,
    required this.word,
    this.currentNotebookId,
  });

  final Word word;
  final int? currentNotebookId;

  @override
  ConsumerState<AddToNotebookSheet> createState() => _AddToNotebookSheetState();
}

class _AddToNotebookSheetState extends ConsumerState<AddToNotebookSheet> {
  bool _isLoading = true;
  AppException? _error;
  List<Notebook> _notebooks = const <Notebook>[];
  int _loadSequence = 0;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kannji = widget.word.kannji?.trim() ?? '';
    final wordTitle = kannji.isNotEmpty ? kannji : widget.word.kana;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.addToNotebookSheetTitle,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              wordTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.addToNotebookHint,
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 11,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.5,
              ),
              child: _buildBody(context, l10n),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_isLoading) {
      return const SizedBox(
        height: 132,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final error = _error;
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ErrorMapper.userMessage(error, l10n),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(onPressed: _load, child: Text(l10n.retryAction)),
          ],
        ),
      );
    }

    if (_notebooks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.playlist_add_check_rounded,
              color: AppColors.textTertiary,
              size: 36,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.addToNotebookEmptyTitle,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.addToNotebookEmptyDescription,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: _notebooks.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final notebook = _notebooks[index];
        final note = notebook.note?.trim() ?? '';
        final subtitle = note.isNotEmpty ? note : notebook.tags.join(' · ');

        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.collections_bookmark_outlined,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          title: Text(
            notebook.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: subtitle.isEmpty
              ? null
              : Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
          trailing: const Icon(
            Icons.add_rounded,
            color: AppColors.textTertiary,
            size: 20,
          ),
          onTap: () => Navigator.of(context).pop(notebook),
        );
      },
    );
  }

  Future<void> _load() async {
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
    });

    try {
      final notebooks = await ref
          .read(vocabularyNotebookServiceProvider)
          .list(session);
      if (!mounted || requestId != _loadSequence) {
        return;
      }
      final associatedIds = widget.word.vocabularynotebooks
          .map((notebook) => notebook.id)
          .toSet();
      final available = notebooks.where((notebook) {
        return !notebook.isVirtual &&
            notebook.id != widget.currentNotebookId &&
            !associatedIds.contains(notebook.id);
      }).toList();
      setState(() {
        _notebooks = available;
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
      setState(() {
        _isLoading = false;
        _error = error;
      });
    } catch (error) {
      if (!mounted || requestId != _loadSequence) {
        return;
      }
      setState(() {
        _isLoading = false;
        _error = AppException(AppErrorType.unknown, cause: error);
      });
    }
  }
}
