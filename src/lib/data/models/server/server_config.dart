import '../../../core/constants/api_constants.dart';

/// UI-level server configuration.
///
/// Persistence lives in `LocalConfigStorage`; API calls use [apiBaseUrl].
class ServerConfig {
  const ServerConfig({required this.host, this.port, this.useHttps = true});

  final String host;
  final int? port;
  final bool useHttps;

  bool get isConfigured => host.trim().isNotEmpty;

  String get scheme => useHttps ? 'https' : 'http';

  int get defaultPort => useHttps ? 443 : 80;

  int get effectivePort => port ?? defaultPort;

  String get _trimmedHost => host.trim();

  String get _hostForUrl {
    final value = _trimmedHost;
    if (value.startsWith('[') && value.endsWith(']')) {
      return value;
    }
    if (value.contains(':')) {
      return '[$value]';
    }
    return value;
  }

  bool get _includePort => port != null && port != defaultPort;

  /// Root URL shown in the UI. The port is omitted when it is empty or equal to
  /// the protocol default.
  String get displayUrl {
    final portSuffix = _includePort ? ':$port' : '';
    return '$scheme://$_hostForUrl$portSuffix';
  }

  String get apiBaseUrl => '$displayUrl${ApiConstants.apiPrefix}';

  /// Stable identifier used to bind a token to its server.
  ///
  /// Host is lowercased and the effective port is always included, so changing
  /// the protocol, host or port produces a different identity.
  String get serverIdentity =>
      '$scheme://${_hostForUrl.toLowerCase()}:$effectivePort';
}
