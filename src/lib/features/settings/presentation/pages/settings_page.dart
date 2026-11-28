import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/router/route_args.dart';
import '../../../../app/router/route_paths.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../data/models/auth/auth_session.dart';
import '../../../../data/models/server/server_config.dart';
import '../../../../services/server_config/server_config_service.dart';
import '../widgets/about_section.dart';
import '../widgets/account_info_section.dart';
import '../widgets/language_section.dart';
import '../widgets/server_config_form.dart';
import '../widgets/settings_action_row.dart';
import '../widgets/settings_info_row.dart';
import '../widgets/settings_section_card.dart';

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
                  ? _buildPreLogin(context, l10n)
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

  Widget _buildPreLogin(BuildContext context, AppLocalizations l10n) {
    final initial = initialConfig;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.serverSectionDescription,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SettingsSectionCard(
          icon: Icons.dns_outlined,
          title: l10n.serverSectionTitle,
          summary: initial != null && initial.isConfigured
              ? initial.displayUrl
              : l10n.serverNotConfigured,
          child: ServerConfigForm(
            initialConfig: initial,
            configService: configService!,
            showCard: false,
            confirmSave: (config) =>
                _confirmPreLoginServerChange(context, l10n, initial, config),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const LanguageSection(),
        const SizedBox(height: AppSpacing.md),
        const AboutSection(),
      ],
    );
  }

  Future<bool> _confirmPreLoginServerChange(
    BuildContext context,
    AppLocalizations l10n,
    ServerConfig? current,
    ServerConfig next,
  ) async {
    if (current == null || current.serverIdentity == next.serverIdentity) {
      return true;
    }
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
          child: _buildAccountContent(context, l10n),
        ),
        const SizedBox(height: AppSpacing.md),
        SettingsSectionCard(
          icon: Icons.dns_outlined,
          title: l10n.serverSectionTitle,
          summary: _serverSummary(widget.session),
          child: _buildServerContent(context, l10n),
        ),
        const SizedBox(height: AppSpacing.md),
        const LanguageSection(),
        const SizedBox(height: AppSpacing.md),
        SettingsSectionCard(
          icon: Icons.storage_rounded,
          title: l10n.storageSectionTitle,
          summary: l10n.storageSectionHint,
          child: SettingsActionRow(
            icon: Icons.description_outlined,
            title: l10n.storageLogsLabel,
            subtitle: l10n.storageSectionHint,
            onTap: () {
              context.push<void>(RoutePaths.settingsStorage);
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const AboutSection(),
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
        const Divider(height: 1, color: AppColors.border),
        SettingsActionRow(
          icon: Icons.password_rounded,
          title: l10n.changePasswordAction,
          subtitle: l10n.passwordChangeRowHint,
          onTap: () {
            context.push<void>(RoutePaths.settingsPassword);
          },
        ),
        if (widget.onClearSavedCredentials != null) ...[
          const Divider(height: 1, color: AppColors.border),
          SettingsActionRow(
            icon: Icons.key_off_outlined,
            title: l10n.clearSavedCredentialsAction,
            subtitle: l10n.clearSavedCredentialsHint,
            isDestructive: true,
            showChevron: false,
            onTap: () => _confirmClearCredentials(context, l10n),
          ),
        ],
      ],
    );
  }

  Widget _buildServerContent(BuildContext context, AppLocalizations l10n) {
    final identity = Uri.parse(widget.session.serverIdentity);
    final port = identity.hasPort
        ? identity.port
        : (identity.scheme == 'https' ? 443 : 80);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsInfoRow(
          label: l10n.serverHostSummaryLabel,
          value: identity.host,
        ),
        const Divider(height: 1, color: AppColors.border),
        SettingsInfoRow(
          label: l10n.serverPortSummaryLabel,
          value: port.toString(),
        ),
        const Divider(height: 1, color: AppColors.border),
        SettingsInfoRow(
          label: l10n.serverProtocolSummaryLabel,
          value: identity.scheme.toUpperCase(),
        ),
        const Divider(height: 1, color: AppColors.border),
        SettingsActionRow(
          icon: Icons.settings_ethernet_rounded,
          title: l10n.serverSettingsPageTitle,
          subtitle: l10n.serverSettingsHint,
          onTap: () => _changeServer(context, l10n),
        ),
      ],
    );
  }

  String _serverSummary(AuthSession session) {
    final identity = Uri.parse(session.serverIdentity);
    final port = identity.hasPort
        ? identity.port
        : (identity.scheme == 'https' ? 443 : 80);
    return '${identity.host}:$port';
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

    final result = await context.push<ServerConfig>(
      RoutePaths.settingsServer,
      extra: ServerSettingsRouteArgs(
        configService: configService,
        initialConfig: currentConfig,
        currentServerIdentity: widget.session.serverIdentity,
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
      _showMessage(context, l10n.serverChangedRelogin);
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
