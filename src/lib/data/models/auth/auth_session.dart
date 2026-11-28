import '../../../core/constants/api_constants.dart';
import '../../../core/logging/error_log_context.dart';
import '../server/server_config.dart';
import 'login_result.dart';

/// Locally persisted authentication session.
///
/// [serverIdentity] is the normalized server the token belongs to. A token is
/// never rebound to another server: when the configured server changes, the
/// stored session is cleared and the user must sign in again.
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
}
