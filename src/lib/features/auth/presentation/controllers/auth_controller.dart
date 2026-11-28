import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/logging/error_log_context.dart';
import '../../../../core/logging/error_reporter.dart';
import '../../../../core/logging/error_severity.dart';
import '../../../../core/logging/log_messages.dart';
import '../../../../data/models/auth/auth_session.dart';
import '../../../../data/models/auth/saved_credentials.dart';
import '../../../../data/models/server/server_config.dart';

enum AuthStatus { restoring, unauthenticated, authenticated }

/// Where the current [AuthState.error] came from.
enum AuthErrorSource { sessionCheck, login }

/// Authentication state shared by the bootstrap gate, login page and shell.
class AuthState {
  const AuthState({
    required this.status,
    this.session,
    this.isLoggingIn = false,
    this.error,
    this.errorSource,
  });

  const AuthState.restoring()
    : status = AuthStatus.restoring,
      session = null,
      isLoggingIn = false,
      error = null,
      errorSource = null;

  const AuthState.unauthenticated({this.error, this.errorSource})
    : status = AuthStatus.unauthenticated,
      session = null,
      isLoggingIn = false;

  const AuthState.authenticated(AuthSession value)
    : status = AuthStatus.authenticated,
      session = value,
      isLoggingIn = false,
      error = null,
      errorSource = null;

  final AuthStatus status;
  final AuthSession? session;
  final bool isLoggingIn;
  final AppException? error;
  final AuthErrorSource? errorSource;

  AuthState copyWith({
    bool? isLoggingIn,
    AppException? error,
    bool clearError = false,
    AuthErrorSource? errorSource,
  }) {
    return AuthState(
      status: status,
      session: session,
      isLoggingIn: isLoggingIn ?? this.isLoggingIn,
      error: clearError ? null : (error ?? this.error),
      errorSource: clearError ? null : (errorSource ?? this.errorSource),
    );
  }
}

class AuthController extends Notifier<AuthState> {
  bool _restoreStarted = false;

  @override
  AuthState build() => const AuthState.restoring();

  /// Called once by the bootstrap gate.
  Future<void> restore() async {
    if (_restoreStarted) {
      return;
    }
    _restoreStarted = true;

    try {
      final session = await ref.read(authServiceProvider).restoreSession();
      state = session == null
          ? const AuthState.unauthenticated()
          : AuthState.authenticated(session);
    } on AppException catch (error) {
      AppLogger.warning(
        '${AppLogMessages.sessionRestoreFailed}: ${error.type.name}',
      );
      state = AuthState.unauthenticated(
        error: error,
        errorSource: AuthErrorSource.sessionCheck,
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.sessionRestoreFailed,
        error: error,
        stackTrace: stackTrace,
      );
      await _reportUnexpected('auth.restore_session', error);
      state = AuthState.unauthenticated(
        error: AppException(AppErrorType.unknown, cause: error),
        errorSource: AuthErrorSource.sessionCheck,
      );
    }
  }

  Future<void> login({
    required ServerConfig config,
    required String username,
    required String password,
    required bool savePassword,
  }) async {
    if (state.isLoggingIn) {
      return;
    }

    state = state.copyWith(isLoggingIn: true, clearError: true);

    try {
      final session = await ref
          .read(authServiceProvider)
          .login(
            config: config,
            username: username,
            password: password,
            savePassword: savePassword,
          );
      AppLogger.info(AppLogMessages.loginSucceeded);
      state = AuthState.authenticated(session);
    } on AppException catch (error) {
      AppLogger.warning('${AppLogMessages.loginFailed}: ${error.type.name}');
      state = state.copyWith(
        isLoggingIn: false,
        error: error,
        errorSource: AuthErrorSource.login,
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.loginFailed,
        error: error,
        stackTrace: stackTrace,
      );
      await _reportUnexpected(
        'auth.login',
        error,
        serverIdentity: config.serverIdentity,
      );
      state = state.copyWith(
        isLoggingIn: false,
        error: AppException(AppErrorType.unknown, cause: error),
        errorSource: AuthErrorSource.login,
      );
    }
  }

  /// Re-validates the locally stored token with the heartbeat API and logs in
  /// when it succeeds. Only an explicit token failure clears the token; other
  /// failures keep it and are reported to the login page.
  Future<void> loginWithStoredSession() async {
    if (state.isLoggingIn) {
      return;
    }

    state = state.copyWith(isLoggingIn: true, clearError: true);

    try {
      final session = await ref.read(authServiceProvider).restoreSession();
      state = session == null
          ? const AuthState.unauthenticated()
          : AuthState.authenticated(session);
    } on AppException catch (error) {
      AppLogger.warning(
        '${AppLogMessages.sessionRestoreFailed}: ${error.type.name}',
      );
      state = AuthState.unauthenticated(
        error: error,
        errorSource: AuthErrorSource.sessionCheck,
      );
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.sessionRestoreFailed,
        error: error,
        stackTrace: stackTrace,
      );
      await _reportUnexpected('auth.restore_session', error);
      state = AuthState.unauthenticated(
        error: AppException(AppErrorType.unknown, cause: error),
        errorSource: AuthErrorSource.sessionCheck,
      );
    }
  }

  Future<void> logout() async {
    try {
      await ref.read(authServiceProvider).logout();
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.logoutFailed,
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      ref.read(notebookWordsCacheProvider).clear();
      state = const AuthState.unauthenticated();
    }
  }

  /// Clears the local session after a protected API reports an expired token.
  Future<void> handleUnauthorized() async {
    await ref.read(authServiceProvider).clearSession();
    ref.read(notebookWordsCacheProvider).clear();
    state = AuthState.unauthenticated(
      error: const AppException(AppErrorType.authentication),
    );
  }

  void clearError() {
    if (state.error != null) {
      state = state.copyWith(clearError: true);
    }
  }

  /// Changes the current password and forces a fresh login by clearing the
  /// local token. Saved credentials are updated only when auto-save is on.
  Future<void> changePassword({required String newPassword}) async {
    final session = state.session;
    if (session == null) {
      throw const AppException(AppErrorType.authentication);
    }

    final savePassword = await _readAutoSavePassword();

    await ref
        .read(authServiceProvider)
        .changePassword(
          session: session,
          newPassword: newPassword,
          savePassword: savePassword,
        );
    await logout();
  }

  Future<SavedCredentials?> loadSavedCredentialsForSession() async {
    final session = state.session;
    if (session == null || !await _readAutoSavePassword()) {
      return null;
    }
    return ref
        .read(authServiceProvider)
        .loadSavedCredentialsForSession(session);
  }

  Future<SavedCredentials?> loadSavedCredentials(ServerConfig config) async {
    if (!await _readAutoSavePassword()) {
      return null;
    }
    return ref.read(authServiceProvider).loadSavedCredentials(config);
  }

  Future<bool> hasUsableStoredSession() {
    return ref.read(authServiceProvider).hasUsableStoredSession();
  }

  /// Clears the token and cache after the user changes the server.
  ///
  /// Tokens are bound to one server and are never rebound, so the user must
  /// sign in again against the new address.
  Future<void> clearSessionAfterServerChange() async {
    await ref.read(authServiceProvider).clearSession();
    ref.read(notebookWordsCacheProvider).clear();
    state = const AuthState.unauthenticated();
  }

  Future<void> clearSavedCredentials() {
    return ref.read(authServiceProvider).clearSavedCredentials();
  }

  Future<void> clearSavedCredentialsQuietly() async {
    try {
      await ref.read(authServiceProvider).clearSavedCredentials();
    } catch (_) {
      // Already logged by AuthService; this is a best-effort cleanup.
    }
  }

  Future<bool> _readAutoSavePassword() async {
    try {
      return await ref.read(localConfigStorageProvider).readAutoSavePassword();
    } catch (_) {
      return false;
    }
  }

  Future<void> _reportUnexpected(
    String operation,
    Object error, {
    String? serverIdentity,
  }) {
    final context = serverIdentity == null
        ? null
        : ErrorLogContext(serverIdentity: serverIdentity);
    return ref
        .read(errorReportServiceProvider)
        .recordAppError(
          operation: operation,
          error: error,
          severity: ErrorSeverity.error,
          context: context,
        );
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
