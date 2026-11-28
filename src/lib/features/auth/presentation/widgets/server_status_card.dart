import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';

/// Shows the current server state and opens server settings.
class ServerStatusCard extends StatelessWidget {
  const ServerStatusCard({
    super.key,
    required this.isConfigured,
    required this.onSettingsPressed,
    this.serverLabel,
    this.enabled = true,
  });

  final bool isConfigured;
  final VoidCallback onSettingsPressed;
  final String? serverLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = isConfigured ? AppColors.success : AppColors.warning;
    final background = isConfigured
        ? AppColors.successSurface
        : AppColors.warningSurface;
    final border = isConfigured
        ? AppColors.successBorder
        : AppColors.warningBorder;
    final icon = isConfigured
        ? Icons.cloud_done_outlined
        : Icons.cloud_off_outlined;
    final title = isConfigured
        ? l10n.serverConfigured
        : l10n.serverNotConfigured;
    final subtitle = isConfigured
        ? (serverLabel ?? l10n.serverSettingsHint)
        : l10n.serverSetupHint;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          TextButton(
            onPressed: enabled ? onSettingsPressed : null,
            style: TextButton.styleFrom(
              foregroundColor: accent,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(
              isConfigured ? l10n.settingsAction : l10n.goToSettingsAction,
            ),
          ),
        ],
      ),
    );
  }
}
