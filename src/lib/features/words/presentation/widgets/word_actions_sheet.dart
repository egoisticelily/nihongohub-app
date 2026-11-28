import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/models/word/word.dart';

/// Actions available from a word card's long-press or overflow menu.
enum WordAction { editContent, addToNotebook, removeFromNotebook, delete }

/// Shows the word action panel.
///
/// The default notebook is only a source: it never offers "remove from current
/// notebook" because the container has no real association.
Future<WordAction?> showWordActionsSheet({
  required BuildContext context,
  required Word word,
  required bool isVirtualNotebook,
}) {
  return showModalBottomSheet<WordAction>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final kannji = word.kannji?.trim() ?? '';
      final title = kannji.isNotEmpty ? kannji : word.kana;

      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.wordActionsSheetTitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (kannji.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        word.kana,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      word.meaning,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              _WordActionTile(
                icon: Icons.edit_outlined,
                label: l10n.editWordContentAction,
                onTap: () =>
                    Navigator.of(sheetContext).pop(WordAction.editContent),
              ),
              _WordActionTile(
                icon: Icons.playlist_add_rounded,
                label: l10n.addToOtherNotebookAction,
                onTap: () =>
                    Navigator.of(sheetContext).pop(WordAction.addToNotebook),
              ),
              if (!isVirtualNotebook)
                _WordActionTile(
                  icon: Icons.link_off_rounded,
                  label: l10n.removeFromCurrentNotebookAction,
                  onTap: () =>
                      Navigator.of(sheetContext)
                          .pop(WordAction.removeFromNotebook),
                ),
              _WordActionTile(
                icon: Icons.delete_outline_rounded,
                label: l10n.deleteAction,
                isDestructive: true,
                onTap: () => Navigator.of(sheetContext).pop(WordAction.delete),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      );
    },
  );
}

class _WordActionTile extends StatelessWidget {
  const _WordActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : AppColors.textPrimary;

    return ListTile(
      leading: Icon(icon, color: color, size: 21),
      title: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}
