import '../../core/constants/api_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/logging/error_log_context.dart';
import '../../core/logging/error_reporter.dart';
import '../../core/network/api_client.dart';
import '../../core/network/request_builder.dart';
import '../models/auth/auth_session.dart';
import '../models/auth/login_result.dart';
import '../models/server/server_config.dart';

/// Calls NihongoHub authentication and session-validation endpoints.
class AuthRepository {
  AuthRepository({required ApiClient client, ErrorReporter? errorReporter})
    : _client = client,
      _errorReporter = errorReporter;

  final ApiClient _client;
  final ErrorReporter? _errorReporter;

  Future<LoginResult> login({
    required ServerConfig config,
    required String username,
    required String password,
  }) async {
    final response = await _client.post(
      baseUrl: config.apiBaseUrl,
      path: ApiConstants.authLogin,
      body: RequestBuilder.login(username: username, password: password),
      logContext: ErrorLogContext(serverIdentity: config.serverIdentity),
    );

    try {
      response.ensureSuccess();
      return LoginResult.fromJson(response.requireDataMap());
    } on AppException catch (error) {
      throw await logApiFailure(
        reporter: _errorReporter,
        error: error,
        operation: 'auth.login',
        endpoint: ApiConstants.authLogin,
        context: ErrorLogContext(serverIdentity: config.serverIdentity),
      );
    }
  }

  /// Changes the password of the user bound to [session]'s token.
  ///
  /// The endpoint does not accept an old password and only needs the new one.
  Future<void> changePassword({
    required AuthSession session,
    required String newPassword,
  }) async {
    final response = await _client.post(
      baseUrl: session.apiBaseUrl,
      path: ApiConstants.userPasswordChange,
      body: RequestBuilder.withToken(
        session.token,
        data: <String, Object?>{'password': newPassword},
      ),
      logContext: session.errorLogContext,
    );

    response.ensureSuccess();
  }

  /// Validates the current session with the heartbeat endpoint.
  ///
  /// The endpoint checks both the token and whether the bound user is still
  /// valid. Its request body is `{ token }` without `data`.
  Future<void> heartbeat({
    required ServerConfig config,
    required String token,
    ErrorLogContext? logContext,
  }) async {
    final response = await _client.post(
      baseUrl: config.apiBaseUrl,
      path: ApiConstants.statusHeartbeat,
      body: RequestBuilder.tokenOnly(token),
      logContext:
          logContext ?? ErrorLogContext(serverIdentity: config.serverIdentity),
    );

    response.ensureSuccess();
  }
}
