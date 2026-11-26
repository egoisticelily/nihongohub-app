import '../../core/errors/api_error_code.dart';
import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';
import '../../core/logging/log_messages.dart';
import '../../core/storage/secure_credential_storage.dart';
import '../../core/storage/secure_token_storage.dart';
import '../../data/models/auth/auth_session.dart';
import '../../data/models/auth/saved_credentials.dart';
import '../../data/models/server/server_config.dart';
import '../../data/repositories/auth_repository.dart';
import '../server_config/server_config_service.dart';

/// Owns login, session restoration and local logout.
class AuthService {
  AuthService({
    required AuthRepository repository,
    required TokenStorage tokenStorage,
    required CredentialStorage credentialStorage,
    required ServerConfigService configService,
  }) : _repository = repository,
       _tokenStorage = tokenStorage,
       _credentialStorage = credentialStorage,
       _configService = configService;

  final AuthRepository _repository;
  final TokenStorage _tokenStorage;
  final CredentialStorage _credentialStorage;
  final ServerConfigService _configService;

  /// Returns a usable session or `null`.
  ///
  /// A stored session is rebound to the current server when the saved address
  /// no longer matches; only an expired token is discarded locally. When no
  /// server is configured the token is neither read nor used.
  Future<AuthSession?> restoreSession() async {
    ServerConfig? config;
    try {
      config = await _configService.load();
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.serverSettingsLoadFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }

    if (config == null || !config.isConfigured) {
      AppLogger.debug(AppLogMessages.sessionRestoreSkippedNoServer);
      return null;
    }

    AuthSession? session;
    try {
      session = await _tokenStorage.read();
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.sessionStorageReadFailed,
        error: error,
        stackTrace: stackTrace,
      );
      await _clearQuietly();
      return null;
    }

    if (session == null) {
      AppLogger.debug(AppLogMessages.sessionNotStored);
      return null;
    }

    if (session.isExpired) {
      AppLogger.info(AppLogMessages.sessionClearedExpired);
      await _clearQuietly();
      return null;
    }

    if (!session.matchesServer(config)) {
      AppLogger.warning(AppLogMessages.sessionServerMismatchRebound);
      session = await rebindSessionToServer(session: session, config: config);
    }

    // Every app start validates the restored token once. Only an explicit
    // token/authentication failure clears the local session; network, timeout
    // and server errors keep the token so the user can retry.
    try {
      await _repository.heartbeat(config: config, token: session.token);
      AppLogger.info(AppLogMessages.sessionHeartbeatSucceeded);
    } catch (error) {
      final isTokenFailure =
          error is AppException && error.isAuthenticationFailure;
      AppLogger.warning(
        '${AppLogMessages.sessionHeartbeatFailed}: ${error.runtimeType}',
      );
      if (isTokenFailure) {
        AppLogger.info(AppLogMessages.sessionHeartbeatAuthFailed);
        await _clearQuietly();
      }
      rethrow;
    }

    AppLogger.info(AppLogMessages.sessionRestored);
    return session;
  }

  /// Returns true when a locally usable token exists for the current server.
  /// Local expiry/server mismatches are treated as unusable without hitting the
  /// network; the login page can then offer a token-based sign-in.
  Future<bool> hasUsableStoredSession() async {
    try {
      final config = await _configService.load();
      if (config == null || !config.isConfigured) {
        return false;
      }
      final session = await _tokenStorage.read();
      return session != null &&
          session.matchesServer(config) &&
          !session.isExpired;
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.sessionStorageReadFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  /// Rebinds a session to [config] while keeping the token.
  ///
  /// Used after a user server change and when startup detects a changed server
  /// binding. The next API request against the new server decides whether the
  /// token is still valid.
  Future<AuthSession> rebindSessionToServer({
    required AuthSession session,
    required ServerConfig config,
  }) async {
    if (session.matchesServer(config)) {
      return session;
    }
    final updated = session.withServerIdentity(config.serverIdentity);
    await _persistReboundSession(updated);
    return updated;
  }

  /// Rebinds a stored, unexpired session after changing the server from the
  /// login page. Returns true when a usable session now belongs to [config].
  Future<bool> rebindStoredSessionToServer(ServerConfig config) async {
    try {
      final session = await _tokenStorage.read();
      if (session == null || session.isExpired) {
        return false;
      }
      if (session.matchesServer(config)) {
        return true;
      }
      await rebindSessionToServer(session: session, config: config);
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.sessionStorageReadFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<void> _persistReboundSession(AuthSession session) async {
    try {
      await _tokenStorage.write(session);
      AppLogger.info(AppLogMessages.sessionServerRebound);
    } catch (error, stackTrace) {
      // Keep the in-memory session usable; a later launch may require login if
      // the new server binding could not be persisted.
      AppLogger.error(
        AppLogMessages.sessionServerRebindFailed,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<AuthSession> login({
    required ServerConfig config,
    required String username,
    required String password,
  }) async {
    final result = await _repository.login(
      config: config,
      username: username.trim(),
      password: password,
    );

    if (!result.expiresAt.isAfter(DateTime.now().toUtc())) {
      throw const AppException(
        AppErrorType.invalidResponse,
        message: 'Login response token is already expired',
      );
    }

    final session = AuthSession.fromLoginResult(result, config);
    try {
      await _tokenStorage.write(session);
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.sessionStorageWriteFailed,
        error: error,
        stackTrace: stackTrace,
      );
      throw AppException(AppErrorType.storage, cause: error);
    }

    await _saveCredentials(
      config: config,
      username: username.trim(),
      password: password,
    );

    AppLogger.info(AppLogMessages.loginSessionSaved);
    return session;
  }

  /// Changes the current user's password.
  ///
  /// The backend only rejects empty/whitespace passwords; the app also enforces
  /// the minimum length used by the password form.
  Future<void> changePassword({
    required AuthSession session,
    required String newPassword,
  }) async {
    if (newPassword.trim().isEmpty || newPassword.length < 8) {
      throw const AppException(
        AppErrorType.api,
        apiCode: ApiErrorCode.invalidParameter,
        message: 'New password is empty or shorter than 8 characters',
      );
    }

    try {
      await _repository.changePassword(
        session: session,
        newPassword: newPassword,
      );
      AppLogger.info(AppLogMessages.passwordChangeSucceeded);
    } catch (error) {
      AppLogger.warning(
        '${AppLogMessages.passwordChangeFailed}: ${error.runtimeType}',
      );
      rethrow;
    }

    await _updateSavedPasswordAfterChange(
      session: session,
      newPassword: newPassword,
    );
  }

  Future<void> _updateSavedPasswordAfterChange({
    required AuthSession session,
    required String newPassword,
  }) async {
    try {
      final saved = await _credentialStorage.read();
      if (saved == null || saved.serverIdentity != session.serverIdentity) {
        return;
      }
      await _credentialStorage.write(
        SavedCredentials(
          username: saved.username,
          password: newPassword,
          serverIdentity: saved.serverIdentity,
        ),
      );
      AppLogger.info(AppLogMessages.savedPasswordUpdatedAfterChange);
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.savedPasswordUpdateAfterChangeFailed,
        error: error,
        stackTrace: stackTrace,
      );
      // A stale saved password would fail the next prefill, so remove it.
      try {
        await _credentialStorage.clear();
      } catch (clearError, clearStackTrace) {
        AppLogger.error(
          AppLogMessages.savedCredentialsClearFailed,
          error: clearError,
          stackTrace: clearStackTrace,
        );
      }
    }
  }

  /// Returns credentials saved for [config]'s server, or `null` when absent or
  /// bound to a different server.
  Future<SavedCredentials?> loadSavedCredentials(ServerConfig config) {
    return _loadSavedCredentialsForServer(config.serverIdentity);
  }

  Future<SavedCredentials?> loadSavedCredentialsForSession(
    AuthSession session,
  ) {
    return _loadSavedCredentialsForServer(session.serverIdentity);
  }

  Future<SavedCredentials?> _loadSavedCredentialsForServer(
    String serverIdentity,
  ) async {
    try {
      final credentials = await _credentialStorage.read();
      if (credentials == null || credentials.serverIdentity != serverIdentity) {
        return null;
      }
      return credentials;
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.savedCredentialsReadFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<void> clearSavedCredentials() async {
    try {
      await _credentialStorage.clear();
      AppLogger.info(AppLogMessages.savedCredentialsCleared);
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.savedCredentialsClearFailed,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<void> _saveCredentials({
    required ServerConfig config,
    required String username,
    required String password,
  }) async {
    try {
      await _credentialStorage.write(
        SavedCredentials(
          username: username,
          password: password,
          serverIdentity: config.serverIdentity,
        ),
      );
      AppLogger.info(AppLogMessages.savedCredentialsSaved);
    } catch (error, stackTrace) {
      // Prefill is a convenience; a failure must not invalidate the login.
      AppLogger.error(
        AppLogMessages.savedCredentialsSaveFailed,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> logout() async {
    try {
      await _tokenStorage.clear();
      AppLogger.info(AppLogMessages.logoutCompleted);
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.sessionStorageClearFailed,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Clears a token after the API reports an authentication failure.
  Future<void> clearSession() => _clearQuietly();

  Future<void> _clearQuietly() async {
    try {
      await _tokenStorage.clear();
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.sessionStorageClearFailed,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
