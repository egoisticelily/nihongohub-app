import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import '../../../../app/providers.dart';
import '../../../../app/router/route_paths.dart';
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
  bool _autoSavePassword = false;
  bool _loginDataLoaded = false;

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
              tooltip: l10n.settingsTitle,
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
                            autoSavePassword: _autoSavePassword,
                            initialUsername: _savedCredentials?.username,
                            initialPassword: _savedCredentials?.password,
                            errorMessage: showFormError
                                ? ErrorMapper.userMessage(error, l10n)
                                : null,
                            onLogin: _handleLogin,
                            onAutoSaveChanged: _loginDataLoaded
                                ? (enabled) {
                                    unawaited(_setAutoSavePassword(enabled));
                                  }
                                : null,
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
      if (!mounted) {
        return;
      }
      var autoSavePassword = false;
      try {
        autoSavePassword = await ref
            .read(localConfigStorageProvider)
            .readAutoSavePassword();
      } catch (error, stackTrace) {
        AppLogger.error(
          AppLogMessages.autoSavePasswordPreferenceReadFailed,
          error: error,
          stackTrace: stackTrace,
        );
      }
      if (!mounted) {
        return;
      }

      final controller = ref.read(authControllerProvider.notifier);
      SavedCredentials? credentials;
      var hasStoredSession = false;
      if (!autoSavePassword) {
        // The preference is the source of truth: stale credentials from an
        // older version or a previous enabled state must not be used.
        await controller.clearSavedCredentialsQuietly();
      }
      if (config != null && config.isConfigured) {
        if (autoSavePassword) {
          credentials = await controller.loadSavedCredentials(config);
        }
        hasStoredSession = await controller.hasUsableStoredSession();
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _serverConfig = config;
        _savedCredentials = credentials;
        _hasStoredSession = hasStoredSession;
        _autoSavePassword = autoSavePassword;
        _loginDataLoaded = true;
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
      setState(() {
        _loginDataLoaded = true;
      });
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
    final previousIdentity = _serverConfig?.serverIdentity;
    final result = await context.push<ServerConfig>(
      RoutePaths.setupServer,
      extra: _serverConfig,
    );
    if (!mounted || result == null) {
      return;
    }
    final controller = ref.read(authControllerProvider.notifier);
    final serverChanged =
        previousIdentity != null && previousIdentity != result.serverIdentity;
    if (serverChanged) {
      await controller.clearSessionAfterServerChange();
    }
    final credentials = _autoSavePassword
        ? await controller.loadSavedCredentials(result)
        : null;
    final hasStoredSession = serverChanged
        ? false
        : await controller.hasUsableStoredSession();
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
    _showMessage(
      serverChanged
          ? AppLocalizations.of(context).serverChangedRelogin
          : AppLocalizations.of(context).serverSettingsSaved,
    );
  }

  Future<void> _handleLogin(
    String username,
    String password,
    bool savePassword,
  ) async {
    final config = _serverConfig;
    if (config == null || !config.isConfigured) {
      AppLogger.debug(AppLogMessages.loginBlockedNoServer);
      _showMessage(AppLocalizations.of(context).serverRequired);
      return;
    }

    await ref
        .read(authControllerProvider.notifier)
        .login(
          config: config,
          username: username,
          password: password,
          savePassword: savePassword,
        );
  }

  Future<void> _setAutoSavePassword(bool enabled) async {
    if (_autoSavePassword == enabled) {
      return;
    }

    final previousValue = _autoSavePassword;
    final previousCredentials = _savedCredentials;
    final controller = ref.read(authControllerProvider.notifier);

    setState(() {
      _autoSavePassword = enabled;
      if (!enabled) {
        _savedCredentials = null;
      }
    });

    if (!enabled) {
      try {
        await controller.clearSavedCredentials();
      } catch (_) {
        if (!mounted) {
          return;
        }
        setState(() {
          _autoSavePassword = previousValue;
          _savedCredentials = previousCredentials;
        });
        _showMessage(AppLocalizations.of(context).credentialsClearFailed);
        return;
      }
    }

    if (!mounted) {
      return;
    }
    try {
      await ref.read(localConfigStorageProvider).writeAutoSavePassword(enabled);
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.autoSavePasswordPreferenceSaveFailed,
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      _showMessage(
        AppLocalizations.of(context).autoSavePasswordPreferenceFailed,
      );
    }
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
