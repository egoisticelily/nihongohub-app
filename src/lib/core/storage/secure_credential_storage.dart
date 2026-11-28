import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/models/auth/saved_credentials.dart';
import '../constants/storage_keys.dart';

/// Credential persistence boundary for login prefill.
abstract interface class CredentialStorage {
  Future<SavedCredentials?> read();

  Future<void> write(SavedCredentials credentials);

  Future<void> clear();
}

/// Stores the saved username/password in the platform secure store.
///
/// Values are encrypted at rest and are never written to shared preferences.
class SecureCredentialStorage implements CredentialStorage {
  SecureCredentialStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<SavedCredentials?> read() async {
    final username = await _storage.read(key: StorageKeys.savedUsername);
    final password = await _storage.read(key: StorageKeys.savedPassword);
    final serverIdentity = await _storage.read(
      key: StorageKeys.savedServerIdentity,
    );

    if (username == null ||
        username.isEmpty ||
        password == null ||
        password.isEmpty ||
        serverIdentity == null ||
        serverIdentity.isEmpty) {
      if (username != null || password != null || serverIdentity != null) {
        await clear();
      }
      return null;
    }

    return SavedCredentials(
      username: username,
      password: password,
      serverIdentity: serverIdentity,
    );
  }

  @override
  Future<void> write(SavedCredentials credentials) async {
    await _storage.write(
      key: StorageKeys.savedUsername,
      value: credentials.username,
    );
    await _storage.write(
      key: StorageKeys.savedPassword,
      value: credentials.password,
    );
    await _storage.write(
      key: StorageKeys.savedServerIdentity,
      value: credentials.serverIdentity,
    );
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: StorageKeys.savedUsername);
    await _storage.delete(key: StorageKeys.savedPassword);
    await _storage.delete(key: StorageKeys.savedServerIdentity);
  }
}
