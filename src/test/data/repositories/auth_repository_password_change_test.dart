import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/logging/error_log_context.dart';
import 'package:nihongohub_app/core/network/api_client.dart';
import 'package:nihongohub_app/core/network/api_response.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/repositories/auth_repository.dart';

class _RecordingApiClient extends ApiClient {
  String? lastPath;
  Map<String, Object?>? lastBody;

  @override
  Future<ApiResponse> post({
    required String baseUrl,
    required String path,
    required Map<String, Object?> body,
    ErrorLogContext? logContext,
    int? wordId,
    int? notebookId,
  }) async {
    lastPath = path;
    lastBody = body;
    return const ApiResponse(success: true, code: 0, httpStatus: 200);
  }
}

void main() {
  final session = AuthSession(
    token: 'token',
    userId: 1,
    userType: 'user',
    expiresAt: DateTime.utc(2099),
    serverIdentity: 'https://example.com:443',
  );

  test('password change sends the token and new password only', () async {
    final client = _RecordingApiClient();
    final repository = AuthRepository(client: client);

    await repository.changePassword(
      session: session,
      newPassword: 'newpassword',
    );

    expect(client.lastPath, '/user/password-change');
    expect(client.lastBody?['token'], 'token');

    final data = client.lastBody?['data'] as Map<String, Object?>;
    expect(data, <String, Object?>{'password': 'newpassword'});
    expect(data.containsKey('oldpassword'), isFalse);
  });
}
