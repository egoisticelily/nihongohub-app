import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/request_builder.dart';
import '../models/auth/login_result.dart';
import '../models/server/server_config.dart';

/// Calls NihongoHub authentication and session-validation endpoints.
class AuthRepository {
  AuthRepository({required ApiClient client}) : _client = client;

  final ApiClient _client;

  Future<LoginResult> login({
    required ServerConfig config,
    required String username,
    required String password,
  }) async {
    final response = await _client.post(
      baseUrl: config.apiBaseUrl,
      path: ApiConstants.authLogin,
      body: RequestBuilder.login(username: username, password: password),
    );

    response.ensureSuccess();
    return LoginResult.fromJson(response.requireDataMap());
  }

  /// Validates the current session with the heartbeat endpoint.
  ///
  /// The endpoint checks both the token and whether the bound user is still
  /// valid. Its request body is `{ token }` without `data`.
  Future<void> heartbeat({
    required ServerConfig config,
    required String token,
  }) async {
    final response = await _client.post(
      baseUrl: config.apiBaseUrl,
      path: ApiConstants.statusHeartbeat,
      body: RequestBuilder.tokenOnly(token),
    );

    response.ensureSuccess();
  }
}
