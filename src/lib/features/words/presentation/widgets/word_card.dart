import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/tag_chip.dart';
import '../../../../data/models/word/word.dart';

/// Word card used inside a notebook detail.
///
/// Tapping the card opens the word edit page. Long-pressing it or pressing the
/// overflow button opens the word action panel supplied by [onManage].
class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.word,
    this.showNotInNotebookHint = true,
    this.selectionMode = false,
    this.selected = false,
    this.selectable = false,
    this.onSelectionChanged,
    this.onTap,
    this.onManage,
  });

  final Word word;

  /// Shows "not in a normal notebook" only when the word has no real notebook
  /// associations. Normal notebook details pass false because membership is
  /// implied by the page itself.
  final bool showNotInNotebookHint;
  final bool selectionMode;
  final bool selected;
  final bool selectable;
  final ValueChanged<bool>? onSelectionChanged;
  final VoidCallback? onTap;
  final VoidCallback? onManage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kannji = word.kannji?.trim() ?? '';
    final showKannji = kannji.isNotEmpty;
    final title = showKannji ? kannji : word.kana;
    final note = word.note?.trim() ?? '';
    final accent = word.akusennto;
    final notebookTagsSet = <String>{};
    for (final notebook in word.vocabularynotebooks) {
      notebookTagsSet.addAll(notebook.tags);
    }
    final notebookTags = notebookTagsSet.toList()..sort();
    final showNotInNotebook =
        showNotInNotebookHint && word.vocabularynotebooks.isEmpty;
    final hasActions = !selectionMode && onManage != null;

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
      onLongPress: selectionMode ? null : onManage,
      behavior: HitTestBehavior.opaque,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (accent != null) ...[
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
                            l10n.wordAccentChip(accent),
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
                  if (showKannji) ...[
                    const SizedBox(height: 2),
                    Text(
                      word.kana,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    word.meaning,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.4,
                    ),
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
                  const SizedBox(height: AppSpacing.sm),
                  if (showNotInNotebook)
                    Text(
                      l10n.wordNotInNotebook,
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                      ),
                    )
                  else if (notebookTags.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: notebookTags
                          .map((tag) => TagChip(label: tag))
                          .toList(),
                    ),
                ],
              ),
            ),
            if (selectionMode && selectable) ...[
              const SizedBox(width: AppSpacing.sm),
              Checkbox(
                value: selected,
                onChanged: (value) => onSelectionChanged?.call(value ?? false),
              ),
            ] else if (hasActions) ...[
              const SizedBox(width: AppSpacing.xs),
              IconButton(
                tooltip: l10n.moreActionsLabel,
                onPressed: onManage,
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textTertiary,
                  size: 22,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
