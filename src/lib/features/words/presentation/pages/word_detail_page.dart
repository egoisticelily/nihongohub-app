import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/kana_romaji.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/tag_chip.dart';
import '../../../../data/models/notebook/notebook.dart';
import '../../../../data/models/word/word.dart';
import '../utils/word_actions.dart';

/// Word detail page opened by tapping a word card.
///
/// The page intentionally avoids wrapping everything in cards: the headword,
/// accent circle, kana/romaji and a subtle note preview sit directly on the page
/// background, while the meaning is a separate highlighted block.
class WordDetailPage extends ConsumerWidget {
  const WordDetailPage({super.key, required this.word, this.currentNotebook});

  final Word word;
  final Notebook? currentNotebook;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final kannji = word.kannji?.trim() ?? '';
    final hasKannji = kannji.isNotEmpty;
    final title = hasKannji ? kannji : word.kana;
    final romaji = KanaRomaji.convert(word.kana) ?? '';
    final hasRomaji = romaji.isNotEmpty;
    final accent = word.akusennto;
    final note = word.note?.trim() ?? '';

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            l10n.wordDetailTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          actions: [
            IconButton(
              onPressed: () => _manage(context, ref),
              tooltip: l10n.moreActionsLabel,
              icon: const Icon(Icons.more_vert_rounded),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      title,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 36,
                                        fontWeight: FontWeight.w700,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                  if (accent != null) ...[
                                    const SizedBox(width: 6),
                                    _AccentCircle(accent: accent),
                                  ],
                                ],
                              ),
                              if (hasKannji) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 2,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      word.kana,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (hasRomaji)
                                      Text(
                                        romaji,
                                        style: const TextStyle(
                                          color: AppColors.textTertiary,
                                          fontSize: 13,
                                          fontStyle: FontStyle.italic,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                  ],
                                ),
                              ] else if (hasRomaji) ...[
                                const SizedBox(height: 6),
                                Text(
                                  romaji,
                                  style: const TextStyle(
                                    color: AppColors.textTertiary,
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (note.isNotEmpty) ...[
                          const SizedBox(width: AppSpacing.md),
                          Flexible(
                            flex: 2,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 160),
                              child: _NotePreview(note: note),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _MeaningBlock(meaning: word.meaning),
                    if (word.vocabularynotebooks.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.wordNotebooksLabel,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: word.vocabularynotebooks
                            .map((notebook) => TagChip(label: notebook.name))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _manage(BuildContext context, WidgetRef ref) async {
    final changed = await showAndHandleWordActions(
      context: context,
      ref: ref,
      word: word,
      currentNotebook: currentNotebook,
    );
    if (!context.mounted || !changed) {
      return;
    }
    Navigator.of(context).pop(true);
  }
}

class _AccentCircle extends StatelessWidget {
  const _AccentCircle({required this.accent});

  final int accent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Tooltip(
      message: l10n.wordAccentLabel,
      child: Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary.withValues(alpha: 0.06),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
        ),
        child: Text(
          '$accent',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
      ),
    );
  }
}

class _NotePreview extends StatelessWidget {
  const _NotePreview({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return GestureDetector(
      onTap: () => _showFullNote(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.fieldFill,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.notes_rounded,
                  size: 12,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(width: 4),
                Text(
                  l10n.wordNoteLabel,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              note,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFullNote(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.wordNoteLabel),
          content: SingleChildScrollView(child: Text(note)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.closeAction),
            ),
          ],
        );
      },
    );
  }
}

class _MeaningBlock extends StatelessWidget {
  const _MeaningBlock({required this.meaning});

  final String meaning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.wordMeaningLabel,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            meaning,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}
