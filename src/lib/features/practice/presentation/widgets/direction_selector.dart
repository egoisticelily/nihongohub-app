import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

/// First-version practice directions.
enum PracticeDirection { meaningToKana, meaningToKannji }

/// Selects the answer direction for the current practice session.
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

    return SegmentedButton<PracticeDirection>(
      segments: [
        ButtonSegment(
          value: PracticeDirection.meaningToKana,
          label: Text(l10n.practiceDirectionKana),
          icon: const Icon(Icons.text_fields),
        ),
        ButtonSegment(
          value: PracticeDirection.meaningToKannji,
          label: Text(l10n.practiceDirectionKannji),
          icon: const Icon(Icons.translate),
        ),
      ],
      selected: {selected},
      onSelectionChanged: (values) {
        if (values.isNotEmpty) {
          onChanged(values.first);
        }
      },
      showSelectedIcon: false,
    );
  }
}
