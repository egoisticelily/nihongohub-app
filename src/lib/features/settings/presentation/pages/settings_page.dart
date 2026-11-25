import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../data/models/auth/auth_session.dart';
import '../../../../data/models/server/server_config.dart';
import '../../../../services/server_config/server_config_service.dart';
import '../widgets/account_info_section.dart';
import '../widgets/language_section.dart';
import '../widgets/server_config_form.dart';
import '../widgets/settings_section_card.dart';
import 'password_change_page.dart';

/// P10 settings page shared by two modes:
///
/// - pre-login: server configuration only, pushed from the login page;
/// - authenticated: collapsed account/server cards, a compact language card and
///   logout, used as the fourth tab.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    this.initialConfig,
    this.configService,
    this.session,
    this.onLogout,
    this.onClearSavedCredentials,
    this.onServerChanged,
    this.showBackButton = true,
    this.embedded = false,
  }) : assert(
         session != null || configService != null,
         'SettingsPage requires configService in pre-login mode.',
       );

  final ServerConfig? initialConfig;
  final ServerConfigService? configService;
  final AuthSession? session;
  final Future<void> Function()? onLogout;
  final Future<void> Function()? onClearSavedCredentials;
  final Future<void> Function()? onServerChanged;
  final bool showBackButton;

  /// When embedded in the tab shell, the shell already paints the shared
  /// background, so this page only renders a transparent Scaffold.
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = this.session;

    final content = Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: !embedded,
      appBar: AppBar(
        automaticallyImplyLeading: showBackButton,
        centerTitle: !embedded,
        title: Text(
          l10n.settingsTitle,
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
              child: session == null
                  ? _buildPreLogin(l10n)
                  : _AuthenticatedSettingsBody(
                      session: session,
                      configService: configService,
                      onLogout: onLogout,
                      onClearSavedCredentials: onClearSavedCredentials,
                      onServerChanged: onServerChanged,
                    ),
            ),
          ),
        ),
      ),
    );

    return embedded ? content : AppBackground(child: content);
  }

  Widget _buildPreLogin(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          icon: Icons.dns_outlined,
          title: l10n.serverSectionTitle,
          description: l10n.serverSectionDescription,
        ),
        const SizedBox(height: AppSpacing.lg),
        ServerConfigForm(
          initialConfig: initialConfig,
          configService: configService!,
        ),
        const SizedBox(height: AppSpacing.lg),
        const LanguageSection(),
      ],
    );
  }
}

class _AuthenticatedSettingsBody extends StatefulWidget {
  const _AuthenticatedSettingsBody({
    required this.session,
    this.configService,
    this.onLogout,
    this.onClearSavedCredentials,
    this.onServerChanged,
  });

  final AuthSession session;
  final ServerConfigService? configService;
  final Future<void> Function()? onLogout;
  final Future<void> Function()? onClearSavedCredentials;
  final Future<void> Function()? onServerChanged;

  @override
  State<_AuthenticatedSettingsBody> createState() =>
      _AuthenticatedSettingsBodyState();
}

class _AuthenticatedSettingsBodyState
    extends State<_AuthenticatedSettingsBody> {
  bool _accountExpanded = false;
  bool _serverExpanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSectionCard(
          icon: Icons.person_outline_rounded,
          title: l10n.settingsAccountSectionTitle,
          summary: _userTypeLabel(widget.session.userType, l10n),
          expanded: _accountExpanded,
          onToggle: () {
            setState(() {
              _accountExpanded = !_accountExpanded;
            });
          },
          child: _buildAccountContent(context, l10n),
        ),
        const SizedBox(height: AppSpacing.md),
        SettingsSectionCard(
          icon: Icons.dns_outlined,
          title: l10n.serverSectionTitle,
          summary: widget.session.serverIdentity,
          expanded: _serverExpanded,
          onToggle: () {
            setState(() {
              _serverExpanded = !_serverExpanded;
            });
          },
          child: _buildServerContent(context, l10n),
        ),
        const SizedBox(height: AppSpacing.md),
        const LanguageSection(),
        if (widget.onLogout != null) ...[
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context, l10n),
            icon: const Icon(Icons.logout_rounded, size: 20),
            label: Text(l10n.logoutButton),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.errorBorder),
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAccountContent(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountInfoSection(session: widget.session),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const PasswordChangePage()),
              );
            },
            icon: const Icon(Icons.password_rounded, size: 18),
            label: Text(l10n.changePasswordAction),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.savedCredentialsDescription,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.5,
          ),
        ),
        if (widget.onClearSavedCredentials != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _confirmClearCredentials(context, l10n),
              icon: const Icon(Icons.key_off_outlined, size: 18),
              label: Text(l10n.clearSavedCredentialsAction),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.error,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildServerContent(BuildContext context, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.apiBaseUrlLabel,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.session.apiBaseUrl,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.warningSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            border: Border.all(color: AppColors.warningBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.warning,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.changeServerWarning,
                  style: const TextStyle(
                    color: AppColors.warning,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => _changeServer(context, l10n),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(l10n.changeServerAction),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmLogout(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.logoutConfirmTitle,
      message: l10n.logoutConfirmMessage,
      confirmLabel: l10n.confirmAction,
      cancelLabel: l10n.cancelAction,
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final logout = widget.onLogout;
    if (logout != null) {
      await logout();
    }
  }

  Future<void> _confirmClearCredentials(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.clearSavedCredentialsConfirmTitle,
      message: l10n.clearSavedCredentialsConfirmMessage,
      confirmLabel: l10n.confirmAction,
      cancelLabel: l10n.cancelAction,
      isDestructive: true,
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final clear = widget.onClearSavedCredentials;
    if (clear == null) {
      return;
    }
    try {
      await clear();
      if (!context.mounted) {
        return;
      }
      _showMessage(context, l10n.credentialsCleared);
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      _showMessage(context, l10n.credentialsClearFailed);
    }
  }

  Future<void> _changeServer(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final configService = widget.configService;
    if (configService == null) {
      return;
    }

    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.changeServerAction,
      message: l10n.changeServerWarning,
      confirmLabel: l10n.confirmAction,
      cancelLabel: l10n.cancelAction,
      isDestructive: true,
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    ServerConfig? currentConfig;
    try {
      currentConfig = await configService.load();
    } on AppException catch (error) {
      if (!context.mounted) {
        return;
      }
      _showMessage(context, ErrorMapper.userMessage(error, l10n));
      return;
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      _showMessage(context, l10n.serverSettingsLoadFailed);
      return;
    }
    if (!context.mounted) {
      return;
    }

    final result = await Navigator.of(context).push<ServerConfig>(
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          initialConfig: currentConfig,
          configService: configService,
        ),
      ),
    );
    if (result == null || !context.mounted) {
      return;
    }
    if (result.serverIdentity == widget.session.serverIdentity) {
      _showMessage(context, l10n.serverSettingsSaved);
      return;
    }

    final onServerChanged = widget.onServerChanged;
    if (onServerChanged != null) {
      _showMessage(context, l10n.serverChangedPleaseLogin);
      await onServerChanged();
    }
  }

  void _showMessage(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _userTypeLabel(String userType, AppLocalizations l10n) {
    return switch (userType) {
      'admin' => l10n.userTypeAdmin,
      'user' => l10n.userTypeUser,
      _ => l10n.userTypeUnknown,
    };
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
