import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/storage/local_config_storage.dart';
import 'package:nihongohub_app/core/storage/secure_storage_install_cleaner.dart';
import 'package:nihongohub_app/data/models/server/server_config.dart';

import '../../helpers/test_doubles.dart';

class _FakeLocalConfigStorage extends LocalConfigStorage {
  _FakeLocalConfigStorage({
    this.marker = false,
    this.serverConfig,
    this.failMarkerRead = false,
    this.failServerConfigRead = false,
    this.failMarkerWrite = false,
  });

  bool marker;
  ServerConfig? serverConfig;
  bool failMarkerRead;
  bool failServerConfigRead;
  bool failMarkerWrite;

  @override
  Future<bool> readKeychainInstallMarker() async {
    if (failMarkerRead) {
      throw StateError('marker read failed');
    }
    return marker;
  }

  @override
  Future<void> writeKeychainInstallMarker(bool value) async {
    if (failMarkerWrite) {
      throw StateError('marker write failed');
    }
    marker = value;
  }

  @override
  Future<ServerConfig?> readServerConfig() async {
    if (failServerConfigRead) {
      throw StateError('server config read failed');
    }
    return serverConfig;
  }
}

class _CountingTokenStorage extends InMemoryTokenStorage {
  int clearCalls = 0;
  bool failClear = false;

  @override
  Future<void> clear() async {
    clearCalls++;
    if (failClear) {
      throw StateError('token clear failed');
    }
    await super.clear();
  }
}

class _CountingCredentialStorage extends InMemoryCredentialStorage {
  int clearCalls = 0;
  bool failClear = false;

  @override
  Future<void> clear() async {
    clearCalls++;
    if (failClear) {
      throw StateError('credential clear failed');
    }
    await super.clear();
  }
}

SecureStorageInstallCleaner _cleaner({
  required _FakeLocalConfigStorage configStorage,
  _CountingTokenStorage? tokenStorage,
  _CountingCredentialStorage? credentialStorage,
}) {
  return SecureStorageInstallCleaner(
    configStorage: configStorage,
    tokenStorage: tokenStorage ?? _CountingTokenStorage(),
    credentialStorage: credentialStorage ?? _CountingCredentialStorage(),
  );
}

void main() {
  test('does nothing when the install marker is present', () async {
    final configStorage = _FakeLocalConfigStorage(marker: true);
    final tokenStorage = _CountingTokenStorage();
    final credentialStorage = _CountingCredentialStorage();

    await _cleaner(
      configStorage: configStorage,
      tokenStorage: tokenStorage,
      credentialStorage: credentialStorage,
    ).ensureClean();

    expect(tokenStorage.clearCalls, 0);
    expect(credentialStorage.clearCalls, 0);
    expect(configStorage.marker, isTrue);
  });

  test('keeps secure storage and writes the marker for an upgrade', () async {
    final configStorage = _FakeLocalConfigStorage(
      serverConfig: const ServerConfig(host: 'example.com'),
    );
    final tokenStorage = _CountingTokenStorage();
    final credentialStorage = _CountingCredentialStorage();

    await _cleaner(
      configStorage: configStorage,
      tokenStorage: tokenStorage,
      credentialStorage: credentialStorage,
    ).ensureClean();

    expect(tokenStorage.clearCalls, 0);
    expect(credentialStorage.clearCalls, 0);
    expect(configStorage.marker, isTrue);
  });

  test('clears secure storage on a fresh install', () async {
    final configStorage = _FakeLocalConfigStorage();
    final tokenStorage = _CountingTokenStorage();
    final credentialStorage = _CountingCredentialStorage();

    await _cleaner(
      configStorage: configStorage,
      tokenStorage: tokenStorage,
      credentialStorage: credentialStorage,
    ).ensureClean();

    expect(tokenStorage.clearCalls, 1);
    expect(credentialStorage.clearCalls, 1);
    expect(configStorage.marker, isTrue);
  });

  test('does not write the marker when token cleanup fails', () async {
    final configStorage = _FakeLocalConfigStorage();
    final tokenStorage = _CountingTokenStorage()..failClear = true;
    final credentialStorage = _CountingCredentialStorage();

    await _cleaner(
      configStorage: configStorage,
      tokenStorage: tokenStorage,
      credentialStorage: credentialStorage,
    ).ensureClean();

    expect(tokenStorage.clearCalls, 1);
    expect(credentialStorage.clearCalls, 0);
    expect(configStorage.marker, isFalse);
  });

  test('does not clear when the marker cannot be read', () async {
    final configStorage = _FakeLocalConfigStorage(failMarkerRead: true);
    final tokenStorage = _CountingTokenStorage();
    final credentialStorage = _CountingCredentialStorage();

    await _cleaner(
      configStorage: configStorage,
      tokenStorage: tokenStorage,
      credentialStorage: credentialStorage,
    ).ensureClean();

    expect(tokenStorage.clearCalls, 0);
    expect(credentialStorage.clearCalls, 0);
    expect(configStorage.marker, isFalse);
  });

  test('does not clear when server config cannot be read', () async {
    final configStorage = _FakeLocalConfigStorage(failServerConfigRead: true);
    final tokenStorage = _CountingTokenStorage();
    final credentialStorage = _CountingCredentialStorage();

    await _cleaner(
      configStorage: configStorage,
      tokenStorage: tokenStorage,
      credentialStorage: credentialStorage,
    ).ensureClean();

    expect(tokenStorage.clearCalls, 0);
    expect(credentialStorage.clearCalls, 0);
    expect(configStorage.marker, isFalse);
  });

  test('cleanup succeeds even if the marker write fails', () async {
    final configStorage = _FakeLocalConfigStorage(failMarkerWrite: true);
    final tokenStorage = _CountingTokenStorage();
    final credentialStorage = _CountingCredentialStorage();

    await _cleaner(
      configStorage: configStorage,
      tokenStorage: tokenStorage,
      credentialStorage: credentialStorage,
    ).ensureClean();

    expect(tokenStorage.clearCalls, 1);
    expect(credentialStorage.clearCalls, 1);
    expect(configStorage.marker, isFalse);
  });
}
