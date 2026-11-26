import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';

/// Offers token-based sign-in on the login page.
///
/// When the last heartbeat/session check failed for a non-token reason, the
/// card switches to a warning style and offers a retry instead of claiming the
/// token is invalid.
class StoredSessionCard extends StatelessWidget {
  const StoredSessionCard({
    super.key,
    required this.isError,
    required this.isLoading,
    required this.onContinue,
    this.errorMessage,
  });

  final bool isError;
  final bool isLoading;
  final VoidCallback onContinue;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = isError ? AppColors.warning : AppColors.primary;
    final title = isError
        ? l10n.sessionCheckFailedTitle
        : l10n.storedSessionTitle;
    final description = isError
        ? [
            if (errorMessage != null && errorMessage!.isNotEmpty) errorMessage!,
            l10n.sessionCheckFailedHint,
          ].join('\n\n')
        : l10n.storedSessionDescription;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isError
                      ? Icons.warning_amber_rounded
                      : Icons.lock_person_outlined,
                  color: accent,
                  size: 21,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 44,
            child: FilledButton.icon(
              onPressed: isLoading ? null : onContinue,
              icon: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      isError ? Icons.refresh_rounded : Icons.login_rounded,
                      size: 18,
                    ),
              label: Text(
                isError ? l10n.retryAction : l10n.continueWithTokenAction,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
