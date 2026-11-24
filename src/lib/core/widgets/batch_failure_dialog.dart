import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../app/theme/app_spacing.dart';
import '../../data/models/common/batch_delete_failure.dart';

/// Shows per-item failures for a non-atomic batch delete.
Future<void> showBatchDeleteFailuresDialog({
  required BuildContext context,
  required List<BatchDeleteFailure> failures,
}) {
  final l10n = AppLocalizations.of(context);

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(l10n.batchDeleteFailedTitle),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(l10n.batchDeleteFailedDescription(failures.length)),
              const SizedBox(height: AppSpacing.sm),
              ...failures.map((failure) {
                final id = failure.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    id == null
                        ? l10n.batchDeleteFailedUnknownItem
                        : l10n.batchDeleteFailedItem(id),
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.confirmAction),
          ),
        ],
      );
    },
  );
}
