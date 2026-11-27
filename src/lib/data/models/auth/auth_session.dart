import '../../../core/constants/api_constants.dart';
import '../../../core/logging/error_log_context.dart';
import '../server/server_config.dart';
import 'login_result.dart';

/// Locally persisted authentication session.
///
/// [serverIdentity] is the normalized server the token currently belongs to.
/// Normal requests never fall back to another server; an explicit user server
/// change rebinds and persists the session so the token can be revalidated at
/// the new address.
class AuthSession {
  const AuthSession({
    required this.token,
    required this.userId,
    required this.userType,
    required this.expiresAt,
    required this.serverIdentity,
  });

  factory AuthSession.fromLoginResult(LoginResult result, ServerConfig config) {
    return AuthSession(
      token: result.token,
      userId: result.userId,
      userType: result.userType,
      expiresAt: result.expiresAt,
      serverIdentity: config.serverIdentity,
    );
  }

  final String token;
  final int userId;
  final String userType;

  /// UTC expiry time reported by the login response.
  final DateTime expiresAt;

  final String serverIdentity;

  String get apiBaseUrl => '$serverIdentity${ApiConstants.apiPrefix}';

  ErrorLogContext get errorLogContext => ErrorLogContext(
    serverIdentity: serverIdentity,
    userId: userId,
    userType: userType,
  );

  bool isExpiredAt(DateTime now) => !expiresAt.isAfter(now.toUtc());

  bool get isExpired => isExpiredAt(DateTime.now());

  bool matchesServer(ServerConfig config) =>
      serverIdentity == config.serverIdentity;

  /// Rebinds this session to a user-selected server while keeping the token.
  AuthSession withServerIdentity(String identity) {
    return AuthSession(
      token: token,
      userId: userId,
      userType: userType,
      expiresAt: expiresAt,
      serverIdentity: identity,
    );
  }
}
