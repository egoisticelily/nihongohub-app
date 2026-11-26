import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../services/practice/models/practice_direction.dart';

/// Selects the answer direction for the current practice session.
///
/// Each direction mixes two question layouts; the choice questions use taps
/// only, so handwriting is never required there.
class DirectionSelector extends StatelessWidget {
  const DirectionSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final PracticeDirection selected;
  final ValueChanged<PracticeDirection> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<PracticeDirection>(
          segments: [
            ButtonSegment(
              value: PracticeDirection.kanaKanji,
              label: Text(l10n.practiceDirectionKanaKanji),
              icon: const Icon(Icons.edit_outlined),
            ),
            ButtonSegment(
              value: PracticeDirection.meaningKana,
              label: Text(l10n.practiceDirectionMeaningKana),
              icon: const Icon(Icons.rule_outlined),
            ),
          ],
          selected: {selected},
          onSelectionChanged: (values) {
            if (values.isNotEmpty) {
              onChanged(values.first);
            }
          },
          showSelectedIcon: false,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          selected == PracticeDirection.kanaKanji
              ? l10n.practiceDirectionKanaKanjiHint
              : l10n.practiceDirectionMeaningKanaHint,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
