/// Local storage keys for non-sensitive application configuration.
abstract final class StorageKeys {
  static const String appLanguage = 'app_language';
  static const String developerMode = 'developer_mode';
  static const String autoSavePassword = 'auto_save_password';
  static const String keychainInstallMarker = 'keychain_install_marker';

  static const String serverHost = 'server_host';
  static const String serverPort = 'server_port';
  static const String serverUseHttps = 'server_use_https';

  static const String authToken = 'auth_token';
  static const String authUserId = 'auth_user_id';
  static const String authUserType = 'auth_user_type';
  static const String authExpiresAt = 'auth_expires_at';
  static const String authServerIdentity = 'auth_server_identity';

  static const String savedUsername = 'saved_username';
  static const String savedPassword = 'saved_password';
  static const String savedServerIdentity = 'saved_server_identity';
}
