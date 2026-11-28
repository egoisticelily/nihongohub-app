import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/server/server_config.dart';
import '../constants/storage_keys.dart';
import '../localization/app_language.dart';

/// Persists non-sensitive configuration in shared preferences.
class LocalConfigStorage {
  LocalConfigStorage({SharedPreferencesAsync? preferences})
    : _preferences = preferences;

  SharedPreferencesAsync? _preferences;

  // Lazily created so constructing the service does not touch the plugin
  // platform in widget tests.
  SharedPreferencesAsync get _storage =>
      _preferences ??= SharedPreferencesAsync();

  Future<ServerConfig?> readServerConfig() async {
    final host =
        (await _storage.getString(StorageKeys.serverHost))?.trim() ?? '';
    if (host.isEmpty) {
      return null;
    }

    final storedPort = await _storage.getInt(StorageKeys.serverPort);
    final port = storedPort != null && storedPort >= 1 && storedPort <= 65535
        ? storedPort
        : null;
    final useHttps = await _storage.getBool(StorageKeys.serverUseHttps) ?? true;

    return ServerConfig(host: host, port: port, useHttps: useHttps);
  }

  Future<void> writeServerConfig(ServerConfig config) async {
    final host = config.host.trim();
    await _storage.setString(StorageKeys.serverHost, host);
    await _storage.setBool(StorageKeys.serverUseHttps, config.useHttps);

    final port = config.port;
    if (port == null) {
      await _storage.remove(StorageKeys.serverPort);
    } else {
      await _storage.setInt(StorageKeys.serverPort, port);
    }
  }

  Future<AppLanguage?> readAppLanguage() async {
    final code = await _storage.getString(StorageKeys.appLanguage);
    return AppLanguage.fromLanguageCode(code);
  }

  Future<void> writeAppLanguage(AppLanguage language) async {
    await _storage.setString(StorageKeys.appLanguage, language.languageCode);
  }

  Future<bool> readDeveloperMode() async {
    return await _storage.getBool(StorageKeys.developerMode) ?? false;
  }

  Future<void> writeDeveloperMode(bool enabled) async {
    await _storage.setBool(StorageKeys.developerMode, enabled);
  }

  Future<bool> readAutoSavePassword() async {
    return await _storage.getBool(StorageKeys.autoSavePassword) ?? false;
  }

  Future<void> writeAutoSavePassword(bool enabled) async {
    await _storage.setBool(StorageKeys.autoSavePassword, enabled);
  }

  Future<bool> readKeychainInstallMarker() async {
    return await _storage.getBool(StorageKeys.keychainInstallMarker) ?? false;
  }

  Future<void> writeKeychainInstallMarker(bool value) async {
    await _storage.setBool(StorageKeys.keychainInstallMarker, value);
  }
}
