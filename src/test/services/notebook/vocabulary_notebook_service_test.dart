import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/errors/app_exception.dart';
import 'package:nihongohub_app/core/network/api_client.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/repositories/vocabulary_notebook_repository.dart';
import 'package:nihongohub_app/services/notebook/vocabulary_notebook_service.dart';

class _RecordingNotebookRepository extends VocabularyNotebookRepository {
  _RecordingNotebookRepository() : super(client: ApiClient());

  int addCalls = 0;
  int removeCalls = 0;

  @override
  Future<void> addWord({
    required AuthSession session,
    required int wordId,
    required int notebookId,
  }) async {
    addCalls++;
  }

  @override
  Future<void> removeWord({
    required AuthSession session,
    required int wordId,
    required int notebookId,
  }) async {
    removeCalls++;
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
    'rejects the virtual default notebook as an association target',
    () async {
      final repository = _RecordingNotebookRepository();
      final service = VocabularyNotebookService(repository: repository);

      await expectLater(
        service.addWord(session: session, wordId: 1, notebookId: -1),
        throwsA(isA<AppException>()),
      );
      await expectLater(
        service.removeWord(session: session, wordId: 1, notebookId: -1),
        throwsA(isA<AppException>()),
      );

      expect(repository.addCalls, 0);
      expect(repository.removeCalls, 0);
    },
  );

  test('forwards single associations for real notebooks', () async {
    final repository = _RecordingNotebookRepository();
    final service = VocabularyNotebookService(repository: repository);

    await service.addWord(session: session, wordId: 1, notebookId: 12);
    await service.removeWord(session: session, wordId: 1, notebookId: 12);

    expect(repository.addCalls, 1);
    expect(repository.removeCalls, 1);
  });
}
