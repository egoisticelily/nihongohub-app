import '../server/server_config.dart';

/// Login credentials saved for prefill.
///
/// The record is bound to one normalized server identity so credentials saved
/// for server A are never offered for server B.
class SavedCredentials {
  const SavedCredentials({
    required this.username,
    required this.password,
    required this.serverIdentity,
  });

  final String username;
  final String password;
  final String serverIdentity;

  bool matchesServer(ServerConfig config) =>
      serverIdentity == config.serverIdentity;
}
