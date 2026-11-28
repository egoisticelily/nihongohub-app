import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../services/diagnostics/batch_operation_runner.dart';
import '../../../../services/diagnostics/error_report_service.dart';

Future<void> showBatchOperationResultDialog({
  required BuildContext context,
  required BatchOperationReport report,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext);

      return AlertDialog(
        title: Text(l10n.batchOperationResultTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.batchOperationSummary(report.success, report.failed),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (report.failures.isEmpty)
                  Text(
                    l10n.batchOperationNoFailures,
                    style: const TextStyle(
                      color: AppColors.success,
                      fontSize: 12,
                    ),
                  )
                else ...[
                  Text(
                    l10n.batchOperationFailuresLabel,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...report.failures.map(
                    (failure) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.fieldFill,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusSm,
                          ),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _SeverityChip(severity: failure.severity),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    l10n.batchOperationFailedItem(
                                      failure.word.kana,
                                      failure.word.id,
                                    ),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              ErrorMapper.userMessage(failure.error, l10n),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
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

class _SeverityChip extends StatelessWidget {
  const _SeverityChip({required this.severity});

  final ErrorSeverity severity;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, color) = switch (severity) {
      ErrorSeverity.info => (
        l10n.batchOperationSeverityInfo,
        AppColors.primary,
      ),
      ErrorSeverity.warning => (
        l10n.batchOperationSeverityWarning,
        AppColors.warning,
      ),
      ErrorSeverity.error => (
        l10n.batchOperationSeverityError,
        AppColors.error,
      ),
      ErrorSeverity.critical => (
        l10n.batchOperationSeverityCritical,
        AppColors.error,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
