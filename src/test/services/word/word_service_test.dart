import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/errors/app_exception.dart';
import 'package:nihongohub_app/core/network/api_client.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/models/common/api_message.dart';
import 'package:nihongohub_app/data/models/word/word.dart';
import 'package:nihongohub_app/data/models/word/word_search_result.dart';
import 'package:nihongohub_app/data/repositories/word_repository.dart';
import 'package:nihongohub_app/services/word/word_service.dart';

class _SearchWordRepository extends WordRepository {
  _SearchWordRepository(this.result) : super(client: ApiClient());

  final WordSearchResult result;

  @override
  Future<WordSearchResult> search(AuthSession session, String query) async {
    return result;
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

  test('findCreatedWordId picks the highest exact match', () async {
    final repository = _SearchWordRepository(
      const WordSearchResult(
        words: <Word>[
          Word(id: 1, kannji: '勉強', kana: 'べんきょう', akusennto: 0, meaning: '学习'),
          Word(id: 9, kannji: '勉強', kana: 'べんきょう', akusennto: 0, meaning: '学习'),
          Word(
            id: 12,
            kannji: '勉強',
            kana: 'べんきょう',
            akusennto: 1,
            meaning: '学习',
          ),
        ],
        messages: <ApiMessage>[],
      ),
    );
    final service = WordService(repository: repository);

    final id = await service.findCreatedWordId(
      session: session,
      kannji: '勉強',
      kana: 'べんきょう',
      akusennto: 0,
      meaning: '学习',
      note: null,
    );

    expect(id, 9);
  });

  test('findCreatedWordId rejects a word without an exact match', () async {
    final repository = _SearchWordRepository(
      const WordSearchResult(
        words: <Word>[Word(id: 1, kana: 'べんきょう', meaning: '学习')],
        messages: <ApiMessage>[],
      ),
    );
    final service = WordService(repository: repository);

    await expectLater(
      service.findCreatedWordId(
        session: session,
        kannji: '勉強',
        kana: 'べんきょう',
        akusennto: 0,
        meaning: '学习',
        note: null,
      ),
      throwsA(isA<AppException>()),
    );
  });
}
