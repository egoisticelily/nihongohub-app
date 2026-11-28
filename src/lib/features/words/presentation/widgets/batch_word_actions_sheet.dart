import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Batch actions available from the word list selection mode.
enum BatchWordAction { delete, addToNotebook, removeFromNotebook }

Future<BatchWordAction?> showBatchWordActionsSheet({
  required BuildContext context,
  required int count,
  required bool canRemoveFromCurrentNotebook,
}) {
  return showModalBottomSheet<BatchWordAction>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);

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
                      l10n.batchWordActionsTitle(count),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.batchWordActionsHint,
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
              _BatchActionTile(
                icon: Icons.delete_outline_rounded,
                label: l10n.deleteAction,
                isDestructive: true,
                onTap: () =>
                    Navigator.of(sheetContext).pop(BatchWordAction.delete),
              ),
              _BatchActionTile(
                icon: Icons.playlist_add_rounded,
                label: l10n.addToOtherNotebookAction,
                onTap: () =>
                    Navigator.of(sheetContext)
                        .pop(BatchWordAction.addToNotebook),
              ),
              if (canRemoveFromCurrentNotebook)
                _BatchActionTile(
                  icon: Icons.link_off_rounded,
                  label: l10n.removeFromCurrentNotebookAction,
                  onTap: () =>
                      Navigator.of(sheetContext)
                          .pop(BatchWordAction.removeFromNotebook),
                ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      );
    },
  );
}

class _BatchActionTile extends StatelessWidget {
  const _BatchActionTile({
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
