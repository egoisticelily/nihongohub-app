import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/tag_chip.dart';

/// Tag filter built from tags returned by the backend.
///
/// Tags are system-maintained; this bar only selects an existing filter value.
class TagFilterBar extends StatelessWidget {
  const TagFilterBar({
    super.key,
    required this.tags,
    this.selectedTag,
    this.onTagSelected,
  });

  final List<String> tags;
  final String? selectedTag;
  final ValueChanged<String?>? onTagSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (tags.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.sell_outlined,
              color: AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Expanded(
              child: Text(
                l10n.tagFilterEmptyHint,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        TagChip(
          label: l10n.allTagsLabel,
          selected: selectedTag == null,
          onTap: onTagSelected == null ? null : () => onTagSelected!(null),
        ),
        ...tags.map(
          (tag) => TagChip(
            label: tag,
            selected: selectedTag == tag,
            onTap: onTagSelected == null ? null : () => onTagSelected!(tag),
          ),
        ),
      ],
    );
  }
}
