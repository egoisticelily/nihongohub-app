import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/router/route_paths.dart';
import '../../../../core/errors/api_error_code.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../data/models/notebook/notebook.dart';
import '../../../../data/models/word/word.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../auth/presentation/utils/auth_failure_handler.dart';
import '../widgets/add_to_notebook_sheet.dart';
import '../widgets/word_actions_sheet.dart';

/// Shows the word action panel and performs the selected action.
///
/// Returns true when the notebook/word data may have changed, so the caller
/// should reload its list/detail.
Future<bool> showAndHandleWordActions({
  required BuildContext context,
  required WidgetRef ref,
  required Word word,
  Notebook? currentNotebook,
}) async {
  final action = await showWordActionsSheet(
    context: context,
    word: word,
    isVirtualNotebook: currentNotebook?.isVirtual ?? true,
  );
  if (!context.mounted || action == null) {
    return false;
  }

  switch (action) {
    case WordAction.editContent:
      return _markChanged(ref, await _editWord(context, word));
    case WordAction.addToNotebook:
      return _markChanged(
        ref,
        await _addToNotebook(context, ref, word, currentNotebook),
      );
    case WordAction.removeFromNotebook:
      return _markChanged(
        ref,
        await _removeFromNotebook(context, ref, word, currentNotebook),
      );
    case WordAction.delete:
      return _markChanged(ref, await _deleteWord(context, ref, word));
  }
}

bool _markChanged(WidgetRef ref, bool changed) {
  if (changed) {
    ref.read(notebookWordsCacheProvider).clear();
  }
  return changed;
}

Future<bool> _editWord(BuildContext context, Word word) async {
  final updated = await context.push<bool>(
    RoutePaths.wordEdit(word.id),
    extra: word,
  );
  return updated == true;
}

Future<bool> _addToNotebook(
  BuildContext context,
  WidgetRef ref,
  Word word,
  Notebook? currentNotebook,
) async {
  final l10n = AppLocalizations.of(context);
  final target = await showModalBottomSheet<Notebook>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => AddToNotebookSheet(
      word: word,
      currentNotebookId: currentNotebook != null && !currentNotebook.isVirtual
          ? currentNotebook.id
          : null,
    ),
  );
  if (!context.mounted || target == null) {
    return false;
  }

  final session = ref.read(authControllerProvider).session;
  if (session == null) {
    return false;
  }

  try {
    await ref
        .read(vocabularyNotebookServiceProvider)
        .addWord(session: session, wordId: word.id, notebookId: target.id);
    if (!context.mounted) {
      return false;
    }
    _showMessage(context, l10n.wordAddedToNotebook(target.name));
    return true;
  } on AppException catch (error) {
    if (!context.mounted) {
      return false;
    }
    if (error.isAuthenticationFailure) {
      await handleAuthFailure(context, ref);
      return false;
    }
    _showMessage(
      context,
      error.apiCode == ApiErrorCode.invalidParameter
          ? l10n.wordAssociationRejected
          : ErrorMapper.userMessage(error, l10n),
    );
    return true;
  } catch (error) {
    if (!context.mounted) {
      return false;
    }
    _showMessage(
      context,
      ErrorMapper.userMessage(
        AppException(AppErrorType.unknown, cause: error),
        l10n,
      ),
    );
    return true;
  }
}

Future<bool> _removeFromNotebook(
  BuildContext context,
  WidgetRef ref,
  Word word,
  Notebook? currentNotebook,
) async {
  if (currentNotebook == null || currentNotebook.isVirtual) {
    return false;
  }
  final notebook = currentNotebook;
  final l10n = AppLocalizations.of(context);
  final confirmed = await showConfirmDialog(
    context: context,
    title: l10n.removeWordFromNotebookTitle,
    message: l10n.removeWordFromNotebookMessage(notebook.name),
    confirmLabel: l10n.removeFromCurrentNotebookAction,
    cancelLabel: l10n.cancelAction,
    isDestructive: true,
  );
  if (confirmed != true || !context.mounted) {
    return false;
  }

  final session = ref.read(authControllerProvider).session;
  if (session == null) {
    return false;
  }

  try {
    await ref
        .read(vocabularyNotebookServiceProvider)
        .removeWord(session: session, wordId: word.id, notebookId: notebook.id);
    if (!context.mounted) {
      return false;
    }
    _showMessage(context, l10n.wordRemovedFromNotebook);
    return true;
  } on AppException catch (error) {
    if (!context.mounted) {
      return false;
    }
    if (error.isAuthenticationFailure) {
      await handleAuthFailure(context, ref);
      return false;
    }
    _showMessage(context, ErrorMapper.userMessage(error, l10n));
    return false;
  } catch (error) {
    if (!context.mounted) {
      return false;
    }
    _showMessage(
      context,
      ErrorMapper.userMessage(
        AppException(AppErrorType.unknown, cause: error),
        l10n,
      ),
    );
    return false;
  }
}

Future<bool> _deleteWord(BuildContext context, WidgetRef ref, Word word) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showConfirmDialog(
    context: context,
    title: l10n.deleteWordConfirmTitle,
    message: l10n.deleteWordConfirmMessage,
    confirmLabel: l10n.confirmAction,
    cancelLabel: l10n.cancelAction,
    isDestructive: true,
  );
  if (confirmed != true || !context.mounted) {
    return false;
  }

  final session = ref.read(authControllerProvider).session;
  if (session == null) {
    return false;
  }

  try {
    await ref.read(wordServiceProvider).delete(session: session, id: word.id);
    if (!context.mounted) {
      return false;
    }
    _showMessage(context, l10n.wordDeleted);
    return true;
  } on AppException catch (error) {
    if (!context.mounted) {
      return false;
    }
    if (error.isAuthenticationFailure) {
      await handleAuthFailure(context, ref);
      return false;
    }
    _showMessage(context, ErrorMapper.userMessage(error, l10n));
    return false;
  } catch (error) {
    if (!context.mounted) {
      return false;
    }
    _showMessage(
      context,
      ErrorMapper.userMessage(
        AppException(AppErrorType.unknown, cause: error),
        l10n,
      ),
    );
    return false;
  }
}

void _showMessage(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
