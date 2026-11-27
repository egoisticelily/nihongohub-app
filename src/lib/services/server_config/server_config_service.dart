import '../../core/logging/error_log_context.dart';
import '../../core/logging/error_reporter.dart';
import '../../core/logging/error_severity.dart';
import '../../core/storage/local_config_storage.dart';
import '../../data/models/server/server_config.dart';

/// Loads and persists server configuration.
class ServerConfigService {
  ServerConfigService({
    LocalConfigStorage? storage,
    ErrorReporter? errorReporter,
  }) : _storage = storage ?? LocalConfigStorage(),
       _errorReporter = errorReporter;

  final LocalConfigStorage _storage;
  final ErrorReporter? _errorReporter;

  Future<ServerConfig?> load() async {
    try {
      return await _storage.readServerConfig();
    } catch (error) {
      await _report(
        operation: 'server_config.load',
        error: error,
        detail: 'Failed to read server configuration',
      );
      rethrow;
    }
  }

  Future<void> save(ServerConfig config) async {
    try {
      await _storage.writeServerConfig(config);
    } catch (error) {
      await _report(
        operation: 'server_config.save',
        error: error,
        detail: 'Failed to write server configuration',
        context: ErrorLogContext(serverIdentity: config.serverIdentity),
      );
      rethrow;
    }
  }

  Future<void> _report({
    required String operation,
    required Object error,
    required String detail,
    ErrorLogContext? context,
  }) {
    final reporter = _errorReporter;
    if (reporter == null) {
      return Future<void>.value();
    }
    return reporter.recordAppError(
      operation: operation,
      error: error,
      severity: ErrorSeverity.error,
      context: context,
      detail: detail,
    );
  }
}
