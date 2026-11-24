import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../data/models/auth/auth_session.dart';

/// Read-only account and token rows shown inside the account settings card.
class AccountInfoSection extends StatelessWidget {
  const AccountInfoSection({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        _InfoRow(
          label: l10n.accountUserIdLabel,
          value: session.userId.toString(),
        ),
        const Divider(height: 1, color: AppColors.border),
        _InfoRow(
          label: l10n.accountUserTypeLabel,
          value: _userTypeLabel(session.userType, l10n),
        ),
        const Divider(height: 1, color: AppColors.border),
        _InfoRow(
          label: l10n.accountTokenExpiresLabel,
          value: DateTimeUtils.formatLocalDateTime(session.expiresAt),
        ),
      ],
    );
  }

  String _userTypeLabel(String userType, AppLocalizations l10n) {
    return switch (userType) {
      'admin' => l10n.userTypeAdmin,
      'user' => l10n.userTypeUser,
      _ => l10n.userTypeUnknown,
    };
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
