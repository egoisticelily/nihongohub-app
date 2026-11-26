import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/logging/log_messages.dart';
import '../../../../data/models/auth/auth_session.dart';
import '../../../../data/models/auth/saved_credentials.dart';
import '../../../../data/models/server/server_config.dart';

enum AuthStatus { restoring, unauthenticated, authenticated }

/// Authentication state shared by the bootstrap gate, login page and shell.
class AuthState {
  const AuthState({
    required this.status,
    this.session,
    this.isLoggingIn = false,
    this.error,
  });

  const AuthState.restoring()
    : status = AuthStatus.restoring,
      session = null,
      isLoggingIn = false,
      error = null;

  const AuthState.unauthenticated({this.error})
    : status = AuthStatus.unauthenticated,
      session = null,
      isLoggingIn = false;

  const AuthState.authenticated(AuthSession value)
    : status = AuthStatus.authenticated,
      session = value,
      isLoggingIn = false,
      error = null;

  final AuthStatus status;
  final AuthSession? session;
  final bool isLoggingIn;
  final AppException? error;

  AuthState copyWith({
    bool? isLoggingIn,
    AppException? error,
    bool clearError = false,
  }) {
    return AuthState(
      status: status,
      session: session,
      isLoggingIn: isLoggingIn ?? this.isLoggingIn,
      error: clearError ? null : (error ?? this.error),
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
      state = AuthState.unauthenticated(error: error);
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.sessionRestoreFailed,
        error: error,
        stackTrace: stackTrace,
      );
      state = AuthState.unauthenticated(
        error: AppException(AppErrorType.unknown, cause: error),
      );
    }
  }

  Future<void> login({
    required ServerConfig config,
    required String username,
    required String password,
  }) async {
    if (state.isLoggingIn) {
      return;
    }

    state = state.copyWith(isLoggingIn: true, clearError: true);

    try {
      final session = await ref
          .read(authServiceProvider)
          .login(config: config, username: username, password: password);
      AppLogger.info(AppLogMessages.loginSucceeded);
      state = AuthState.authenticated(session);
    } on AppException catch (error) {
      AppLogger.warning('${AppLogMessages.loginFailed}: ${error.type.name}');
      state = state.copyWith(isLoggingIn: false, error: error);
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.loginFailed,
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoggingIn: false,
        error: AppException(AppErrorType.unknown, cause: error),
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

  /// Changes the current password, updates the saved credential and forces a
  /// fresh login by clearing the local token.
  Future<void> changePassword({required String newPassword}) async {
    final session = state.session;
    if (session == null) {
      throw const AppException(AppErrorType.authentication);
    }

    await ref
        .read(authServiceProvider)
        .changePassword(session: session, newPassword: newPassword);
    await logout();
  }

  Future<SavedCredentials?> loadSavedCredentialsForSession() {
    final session = state.session;
    if (session == null) {
      return Future.value(null);
    }
    return ref
        .read(authServiceProvider)
        .loadSavedCredentialsForSession(session);
  }

  Future<SavedCredentials?> loadSavedCredentials(ServerConfig config) {
    return ref.read(authServiceProvider).loadSavedCredentials(config);
  }

  Future<void> clearSavedCredentials() {
    return ref.read(authServiceProvider).clearSavedCredentials();
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
