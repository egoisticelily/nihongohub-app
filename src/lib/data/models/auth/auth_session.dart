import '../../../core/constants/api_constants.dart';
import '../server/server_config.dart';
import 'login_result.dart';

/// Locally persisted authentication session.
///
/// [serverIdentity] binds the token to one normalized server so a token from
/// server A is never sent to server B.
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

  bool isExpiredAt(DateTime now) => !expiresAt.isAfter(now.toUtc());

  bool get isExpired => isExpiredAt(DateTime.now());

  bool matchesServer(ServerConfig config) =>
      serverIdentity == config.serverIdentity;
}
