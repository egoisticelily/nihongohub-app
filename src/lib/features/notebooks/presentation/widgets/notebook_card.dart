import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/tag_chip.dart';
import '../../../../data/models/notebook/notebook.dart';

/// Notebook list card. Rendered only for notebooks returned by the backend.
///
/// The virtual default notebook is not special-cased before data arrives; if it
/// is present in the response, [Notebook.isVirtual] adds the read-only marker
/// and hides edit/delete/selection affordances.
class NotebookCard extends StatelessWidget {
  const NotebookCard({
    super.key,
    required this.notebook,
    this.onTap,
    this.selectionMode = false,
    this.selected = false,
    this.onSelectionChanged,
    this.onEditNotebook,
    this.onDelete,
  });

  final Notebook notebook;
  final VoidCallback? onTap;
  final bool selectionMode;
  final bool selected;
  final ValueChanged<bool>? onSelectionChanged;
  final VoidCallback? onEditNotebook;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = notebook.isVirtual
        ? l10n.defaultNotebookTitle
        : notebook.name;
    final note = notebook.note?.trim() ?? '';
    final selectable = !notebook.isVirtual;
    final hasActions =
        !notebook.isVirtual && (onEditNotebook != null || onDelete != null);

    return GestureDetector(
      onTap: () {
        if (selectionMode) {
          if (selectable) {
            onSelectionChanged?.call(!selected);
          }
          return;
        }
        onTap?.call();
      },
      behavior: HitTestBehavior.opaque,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (notebook.isReadOnly) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            l10n.readOnlyLabel,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (note.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                  if (notebook.tags.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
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
            ),
            const SizedBox(width: AppSpacing.sm),
            if (selectionMode && selectable)
              Checkbox(
                value: selected,
                onChanged: (value) => onSelectionChanged?.call(value ?? false),
              )
            else if (!selectionMode && hasActions)
              PopupMenuButton<String>(
                tooltip: l10n.moreActionsLabel,
                onSelected: (value) {
                  if (value == 'edit') {
                    onEditNotebook?.call();
                  } else if (value == 'delete') {
                    onDelete?.call();
                  }
                },
                itemBuilder: (context) => [
                  if (onEditNotebook != null)
                    PopupMenuItem<String>(
                      value: 'edit',
                      child: Text(l10n.editNotebookAction),
                    ),
                  if (onDelete != null)
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Text(l10n.deleteAction),
                    ),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.more_vert_rounded,
                    color: AppColors.textTertiary,
                    size: 22,
                  ),
                ),
              )
            else
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textTertiary,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
