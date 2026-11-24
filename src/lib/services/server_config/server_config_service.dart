import '../../core/storage/local_config_storage.dart';
import '../../data/models/server/server_config.dart';

/// Loads and persists server configuration.
class ServerConfigService {
  ServerConfigService({LocalConfigStorage? storage})
    : _storage = storage ?? LocalConfigStorage();

  final LocalConfigStorage _storage;

  Future<ServerConfig?> load() => _storage.readServerConfig();

  Future<void> save(ServerConfig config) => _storage.writeServerConfig(config);
}
