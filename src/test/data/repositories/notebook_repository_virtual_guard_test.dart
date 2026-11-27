import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/errors/app_exception.dart';
import 'package:nihongohub_app/core/logging/error_log_context.dart';
import 'package:nihongohub_app/core/network/api_client.dart';
import 'package:nihongohub_app/core/network/api_response.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/models/notebook/notebook.dart';
import 'package:nihongohub_app/data/repositories/vocabulary_notebook_repository.dart';

class _RecordingApiClient extends ApiClient {
  _RecordingApiClient();

  final List<Map<String, Object?>> bodies = <Map<String, Object?>>[];

  @override
  Future<ApiResponse> post({
    required String baseUrl,
    required String path,
    required Map<String, Object?> body,
    ErrorLogContext? logContext,
    int? wordId,
    int? notebookId,
  }) async {
    bodies.add(body);
    return const ApiResponse(
      success: true,
      code: 0,
      httpStatus: 200,
      data: null,
    );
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

  test(
    'deleteBatch sends lower-case notebooks and filters the default',
    () async {
      final client = _RecordingApiClient();
      final repository = VocabularyNotebookRepository(client: client);

      await repository.deleteBatch(session: session, ids: <int>[12, -1, 13]);

      expect(client.bodies, hasLength(1));
      final data = client.bodies.single['data'] as Map<String, Object?>;
      expect(data.containsKey('notebooks'), isTrue);
      expect(data.containsKey('noteBooks'), isFalse);

      final items = data['notebooks'] as List<Object?>;
      expect(items, hasLength(2));
      expect((items[0] as Map<Object?, Object?>)['id'], 12);
      expect((items[1] as Map<Object?, Object?>)['id'], 13);
    },
  );

  test('the virtual default notebook cannot be updated or deleted', () async {
    final client = _RecordingApiClient();
    final repository = VocabularyNotebookRepository(client: client);
    const virtualNotebook = Notebook(id: -1, name: 'default');

    await expectLater(
      repository.update(
        session: session,
        notebook: virtualNotebook,
        name: 'renamed',
        note: null,
      ),
      throwsA(isA<AppException>()),
    );
    await expectLater(
      repository.delete(session: session, notebook: virtualNotebook),
      throwsA(isA<AppException>()),
    );

    expect(client.bodies, isEmpty);
  });
}
