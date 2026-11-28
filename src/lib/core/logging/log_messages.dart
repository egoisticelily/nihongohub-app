/// English log messages. Logs must not be localized.
abstract final class AppLogMessages {
  static const String loginPageOpened = 'Login page opened';
  static const String serverSettingsOpened = 'Server settings opened';
  static const String serverSettingsSaved = 'Server settings saved';
  static const String loginBlockedNoServer =
      'Login blocked: server is not configured';
  static const String serverValidationFailed =
      'Server settings validation failed';
  static const String serverSettingsLoadFailed =
      'Failed to load server settings';
  static const String serverSettingsSaveFailed =
      'Failed to save server settings';

  static const String apiRequestStarted = 'API request started';
  static const String apiRequestCompleted = 'API request completed';
  static const String apiRequestFailed = 'API request failed';

  static const String loginSucceeded = 'Login succeeded';
  static const String loginFailed = 'Login failed';
  static const String loginSessionSaved =
      'Login session saved to secure storage';
  static const String passwordChangeSucceeded = 'Password changed';
  static const String passwordChangeFailed = 'Password change failed';
  static const String savedPasswordUpdatedAfterChange =
      'Saved password updated after password change';
  static const String savedPasswordUpdateAfterChangeFailed =
      'Failed to update saved password after password change';

  static const String sessionRestoreFailed =
      'Failed to restore authentication session';
  static const String sessionRestored = 'Authentication session restored';
  static const String sessionHeartbeatSucceeded =
      'Session heartbeat check succeeded';
  static const String sessionHeartbeatFailed = 'Session heartbeat check failed';
  static const String sessionHeartbeatAuthFailed =
      'Session heartbeat failed; clearing local session';
  static const String sessionNotStored = 'No stored authentication session';
  static const String sessionRestoreSkippedNoServer =
      'Session restore skipped: server is not configured';
  static const String sessionServerMismatchCleared =
      'Stored session cleared after server identity change';
  static const String sessionClearedExpired =
      'Stored session cleared: token expired';
  static const String sessionStorageReadFailed =
      'Failed to read authentication session';
  static const String sessionStorageWriteFailed =
      'Failed to save authentication session';
  static const String sessionStorageClearFailed =
      'Failed to clear authentication session';

  static const String logoutCompleted = 'Logout completed';
  static const String logoutFailed = 'Logout failed';

  static const String savedCredentialsReadFailed =
      'Failed to read saved credentials';
  static const String savedCredentialsSaved =
      'Saved credentials for login prefill';
  static const String savedCredentialsSaveFailed =
      'Failed to save credentials for login prefill';
  static const String savedCredentialsCleared = 'Saved credentials cleared';
  static const String savedCredentialsClearFailed =
      'Failed to clear saved credentials';
  static const String autoSavePasswordPreferenceSaveFailed =
      'Failed to save auto-save password preference';
  static const String autoSavePasswordPreferenceReadFailed =
      'Failed to read auto-save password preference';

  static const String secureStorageInstallMarkerReadFailed =
      'Failed to read secure storage install marker';
  static const String secureStorageInstallMarkerWriteFailed =
      'Failed to write secure storage install marker';
  static const String secureStorageInstallServerConfigReadFailed =
      'Failed to read server config during secure storage install cleanup';
  static const String secureStorageInstallCleanupFailed =
      'Failed to clear secure storage after a fresh install';
  static const String secureStorageInstallCleanupCompleted =
      'Cleared secure storage after a fresh install';
  static const String secureStorageInstallUpgradeDetected =
      'Existing server config found; keeping secure storage during upgrade';

  static const String errorReportWriteFailed =
      'Failed to write operation error log';
  static const String errorReportScanFailed =
      'Failed to scan operation error logs';
  static const String errorReportDeleteFailed =
      'Failed to delete operation error log';

  static const String handwritingModelCheckFailed =
      'Failed to check handwriting model status';
  static const String handwritingModelDownloadFailed =
      'Failed to download handwriting model';
  static const String handwritingRecognizeFailed =
      'Handwriting recognition failed';
  static const String handwritingModelDownloaded =
      'Handwriting model downloaded';

  static const String homeShellOpened = 'Home shell opened';
  static const String placeholderActionTriggered =
      'Placeholder action triggered';
}
