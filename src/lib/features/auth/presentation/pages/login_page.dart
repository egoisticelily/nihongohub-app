import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/logging/log_messages.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../data/models/auth/saved_credentials.dart';
import '../../../../data/models/server/server_config.dart';
import '../../../../services/server_config/server_config_service.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../controllers/auth_controller.dart';
import '../widgets/login_form.dart';
import '../widgets/server_status_card.dart';
import '../widgets/stored_session_card.dart';

/// First application screen: NihongoHub account login.
///
/// Server settings are reachable before login. Login calls the real
/// `/api/v1/auth/login` endpoint and saves the returned token in secure storage.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  late final ServerConfigService _configService;
  late final Future<void> _loginDataLoad;
  ServerConfig? _serverConfig;
  SavedCredentials? _savedCredentials;
  bool _hasStoredSession = false;

  @override
  void initState() {
    super.initState();
    AppLogger.debug(AppLogMessages.loginPageOpened);
    _configService = ref.read(serverConfigServiceProvider);
    _loginDataLoad = _loadLoginData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authControllerProvider);
    final serverConfigured = _serverConfig?.isConfigured ?? false;
    final error = authState.error;
    final isSessionCheckError =
        authState.errorSource == AuthErrorSource.sessionCheck;
    final showFormError =
        error != null &&
        (authState.errorSource == AuthErrorSource.login ||
            error.isAuthenticationFailure);
    final showStoredSession =
        _hasStoredSession &&
        serverConfigured &&
        !(error != null && error.isAuthenticationFailure);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              onPressed: authState.isLoggingIn ? null : _openSettings,
              tooltip: l10n.serverSettingsTooltip,
              icon: const Icon(Icons.settings_outlined),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final verticalPadding =
                  kToolbarHeight + AppSpacing.sm + AppSpacing.xl;
              final minContentHeight = math.max(
                0.0,
                constraints.maxHeight - verticalPadding,
              );

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  kToolbarHeight + AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minContentHeight),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(child: AppLogo()),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            l10n.appName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.8,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.loginSubtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          ServerStatusCard(
                            isConfigured: serverConfigured,
                            serverLabel: _serverConfig?.displayUrl,
                            onSettingsPressed: _openSettings,
                            enabled: !authState.isLoggingIn,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          if (showStoredSession) ...[
                            StoredSessionCard(
                              isError:
                                  isSessionCheckError &&
                                  error != null &&
                                  !error.isAuthenticationFailure,
                              isLoading: authState.isLoggingIn,
                              errorMessage: error == null
                                  ? null
                                  : ErrorMapper.userMessage(error, l10n),
                              onContinue: _continueWithStoredSession,
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          LoginForm(
                            key: ValueKey(
                              'login-form-'
                              '${_serverConfig?.serverIdentity ?? 'unconfigured'}',
                            ),
                            serverConfigured: serverConfigured,
                            isLoading: authState.isLoggingIn,
                            initialUsername: _savedCredentials?.username,
                            initialPassword: _savedCredentials?.password,
                            errorMessage: showFormError
                                ? ErrorMapper.userMessage(error, l10n)
                                : null,
                            onLogin: _handleLogin,
                            onInputChanged: _clearAuthError,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            l10n.copyrightNotice,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textTertiary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _loadLoginData() async {
    try {
      final config = await _configService.load();
      SavedCredentials? credentials;
      var hasStoredSession = false;
      if (config != null && config.isConfigured && mounted) {
        final controller = ref.read(authControllerProvider.notifier);
        await controller.rebindStoredSessionToServer(config);
        credentials = await controller.loadSavedCredentials(config);
        hasStoredSession = await controller.hasUsableStoredSession();
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _serverConfig = config;
        _savedCredentials = credentials;
        _hasStoredSession = hasStoredSession;
      });
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.serverSettingsLoadFailed,
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      _showMessage(AppLocalizations.of(context).serverSettingsLoadFailed);
    }
  }

  Future<void> _openSettings() async {
    if (ref.read(authControllerProvider).isLoggingIn) {
      return;
    }
    await _loginDataLoad;
    if (!mounted) {
      return;
    }
    AppLogger.debug(AppLogMessages.serverSettingsOpened);
    final result = await Navigator.of(context).push<ServerConfig>(
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          initialConfig: _serverConfig,
          configService: _configService,
        ),
      ),
    );
    if (!mounted || result == null) {
      return;
    }
    final controller = ref.read(authControllerProvider.notifier);
    await controller.rebindStoredSessionToServer(result);
    final credentials = await controller.loadSavedCredentials(result);
    final hasStoredSession = await controller.hasUsableStoredSession();
    if (!mounted) {
      return;
    }
    setState(() {
      _serverConfig = result;
      _savedCredentials = credentials;
      _hasStoredSession = hasStoredSession;
    });
    _clearAuthError();
    AppLogger.debug(AppLogMessages.serverSettingsSaved);
    _showMessage(AppLocalizations.of(context).serverSettingsSaved);
  }

  Future<void> _handleLogin(String username, String password) async {
    final config = _serverConfig;
    if (config == null || !config.isConfigured) {
      AppLogger.debug(AppLogMessages.loginBlockedNoServer);
      _showMessage(AppLocalizations.of(context).serverRequired);
      return;
    }

    await ref
        .read(authControllerProvider.notifier)
        .login(config: config, username: username, password: password);
  }

  Future<void> _continueWithStoredSession() async {
    await ref.read(authControllerProvider.notifier).loginWithStoredSession();
    if (!mounted) {
      return;
    }
    final hasStoredSession = await ref
        .read(authControllerProvider.notifier)
        .hasUsableStoredSession();
    if (!mounted) {
      return;
    }
    setState(() {
      _hasStoredSession = hasStoredSession;
    });
  }

  void _clearAuthError() {
    ref.read(authControllerProvider.notifier).clearError();
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
