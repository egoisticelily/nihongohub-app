import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../data/models/server/server_config.dart';
import '../../../../services/server_config/server_config_service.dart';
import '../widgets/server_config_form.dart';

/// Dedicated server settings page used after login.
///
/// The warning is shown when the user saves a different server, immediately
/// before the change is applied, not when the entry row is tapped.
class ServerSettingsPage extends StatelessWidget {
  const ServerSettingsPage({
    super.key,
    required this.configService,
    this.initialConfig,
    this.currentServerIdentity,
  });

  final ServerConfigService configService;
  final ServerConfig? initialConfig;
  final String? currentServerIdentity;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            l10n.serverSettingsPageTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.serverSettingsPageDescription,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ServerConfigForm(
                      initialConfig: initialConfig,
                      configService: configService,
                      confirmSave: (config) => _confirmSave(context, config),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmSave(BuildContext context, ServerConfig config) async {
    final current = currentServerIdentity;
    if (current == null || config.serverIdentity == current) {
      return true;
    }

    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.serverSettingsPageTitle,
      message: l10n.changeServerWarning,
      confirmLabel: l10n.confirmAction,
      cancelLabel: l10n.cancelAction,
      isDestructive: true,
    );
    return confirmed == true;
  }
}
