import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../data/models/auth/auth_session.dart';
import 'settings_info_row.dart';

/// Read-only account and token rows shown inside the account settings card.
class AccountInfoSection extends StatelessWidget {
  const AccountInfoSection({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        SettingsInfoRow(
          label: l10n.accountUserIdLabel,
          value: session.userId.toString(),
        ),
        const Divider(height: 1, color: AppColors.border),
        SettingsInfoRow(
          label: l10n.accountUserTypeLabel,
          value: _userTypeLabel(session.userType, l10n),
        ),
        const Divider(height: 1, color: AppColors.border),
        SettingsInfoRow(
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
