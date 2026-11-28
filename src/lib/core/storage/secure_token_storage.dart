import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/models/auth/auth_session.dart';
import '../constants/storage_keys.dart';

/// Token persistence boundary. It is injectable so services and widgets can be
/// tested without touching the platform key store.
abstract interface class TokenStorage {
  Future<AuthSession?> read();

  Future<void> write(AuthSession session);

  Future<void> clear();
}

/// Stores the token, user identity, expiry and bound server in secure storage.
///
/// The token is never written to shared preferences.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<AuthSession?> read() async {
    final token = await _storage.read(key: StorageKeys.authToken);
    if (token == null || token.isEmpty) {
      return null;
    }

    final userIdText = await _storage.read(key: StorageKeys.authUserId);
    final userType = await _storage.read(key: StorageKeys.authUserType);
    final expiresAtText = await _storage.read(key: StorageKeys.authExpiresAt);
    final serverIdentity = await _storage.read(
      key: StorageKeys.authServerIdentity,
    );

    final userId = userIdText == null ? null : int.tryParse(userIdText);
    final expiresAt = expiresAtText == null
        ? null
        : DateTime.tryParse(expiresAtText);

    if (userId == null ||
        userType == null ||
        userType.isEmpty ||
        expiresAt == null ||
        serverIdentity == null ||
        serverIdentity.isEmpty) {
      await clear();
      return null;
    }

    return AuthSession(
      token: token,
      userId: userId,
      userType: userType,
      expiresAt: expiresAt.toUtc(),
      serverIdentity: serverIdentity,
    );
  }

  @override
  Future<void> write(AuthSession session) async {
    await _storage.write(key: StorageKeys.authToken, value: session.token);
    await _storage.write(
      key: StorageKeys.authUserId,
      value: session.userId.toString(),
    );
    await _storage.write(
      key: StorageKeys.authUserType,
      value: session.userType,
    );
    await _storage.write(
      key: StorageKeys.authExpiresAt,
      value: session.expiresAt.toUtc().toIso8601String(),
    );
    await _storage.write(
      key: StorageKeys.authServerIdentity,
      value: session.serverIdentity,
    );
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: StorageKeys.authToken);
    await _storage.delete(key: StorageKeys.authUserId);
    await _storage.delete(key: StorageKeys.authUserType);
    await _storage.delete(key: StorageKeys.authExpiresAt);
    await _storage.delete(key: StorageKeys.authServerIdentity);
  }
}
