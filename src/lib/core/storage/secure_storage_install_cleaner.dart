import '../logging/app_logger.dart';
import '../logging/log_messages.dart';
import 'local_config_storage.dart';
import 'secure_credential_storage.dart';
import 'secure_token_storage.dart';

/// Clears app-owned secure storage after a fresh install.
///
/// iOS keeps Keychain items after an app is uninstalled. A marker stored in
/// shared preferences (backed by `NSUserDefaults` on iOS) is removed together
/// with the app sandbox, so its absence on startup identifies a fresh install.
///
/// To avoid signing out users who upgrade from a version that did not write
/// the marker, an existing server configuration is treated as an upgrade and
/// the secure storage is kept.
class SecureStorageInstallCleaner {
  SecureStorageInstallCleaner({
    required LocalConfigStorage configStorage,
    required TokenStorage tokenStorage,
    required CredentialStorage credentialStorage,
  }) : _configStorage = configStorage,
       _tokenStorage = tokenStorage,
       _credentialStorage = credentialStorage;

  final LocalConfigStorage _configStorage;
  final TokenStorage _tokenStorage;
  final CredentialStorage _credentialStorage;

  Future<void> ensureClean() async {
    bool markerPresent;
    try {
      markerPresent = await _configStorage.readKeychainInstallMarker();
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.secureStorageInstallMarkerReadFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }
    if (markerPresent) {
      return;
    }

    try {
      final config = await _configStorage.readServerConfig();
      if (config != null) {
        AppLogger.info(AppLogMessages.secureStorageInstallUpgradeDetected);
        await _writeMarker();
        return;
      }
    } catch (error, stackTrace) {
      // Do not clear on an uncertain storage state; retry next launch.
      AppLogger.error(
        AppLogMessages.secureStorageInstallServerConfigReadFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }

    try {
      await _tokenStorage.clear();
      await _credentialStorage.clear();
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.secureStorageInstallCleanupFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }

    AppLogger.info(AppLogMessages.secureStorageInstallCleanupCompleted);
    await _writeMarker();
  }

  Future<void> _writeMarker() async {
    try {
      await _configStorage.writeKeychainInstallMarker(true);
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.secureStorageInstallMarkerWriteFailed,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
