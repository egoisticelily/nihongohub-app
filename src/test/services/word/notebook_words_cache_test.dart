import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/network/api_client.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/models/common/api_message.dart';
import 'package:nihongohub_app/data/models/word/word.dart';
import 'package:nihongohub_app/data/models/word/word_notebook_summary.dart';
import 'package:nihongohub_app/data/models/word/word_search_result.dart';
import 'package:nihongohub_app/data/repositories/word_repository.dart';
import 'package:nihongohub_app/services/word/notebook_words_cache.dart';
import 'package:nihongohub_app/services/word/word_service.dart';

class _CountingWordService extends WordService {
  _CountingWordService({required this.allWords})
    : super(repository: WordRepository(client: ApiClient()));

  final List<Word> allWords;
  int calls = 0;
  final List<int> requestedNotebooks = <int>[];

  @override
  Future<WordSearchResult> wordsOf(AuthSession session, int notebookId) async {
    calls++;
    requestedNotebooks.add(notebookId);
    if (notebookId == -1) {
      return WordSearchResult(words: allWords, messages: const <ApiMessage>[]);
    }
    final matching = allWords
        .where(
          (word) => word.vocabularynotebooks.any(
            (notebook) => notebook.id == notebookId,
          ),
        )
        .toList();
    return WordSearchResult(words: matching, messages: const <ApiMessage>[]);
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
    'caches notebook words and derives other notebooks from all words',
    () async {
      final service = _CountingWordService(
        allWords: const <Word>[
          Word(
            id: 1,
            kana: 'べんきょう',
            meaning: '学习',
            vocabularynotebooks: <WordNotebookSummary>[
              WordNotebookSummary(id: 12, name: 'N2'),
            ],
          ),
          Word(id: 2, kana: 'たべる', meaning: '吃'),
        ],
      );
      final cache = NotebookWordsCache(service);

      final first = await cache.load(session: session, notebookId: 12);
      expect(first.words, hasLength(1));
      expect(service.calls, 1);

      await cache.load(session: session, notebookId: 12);
      expect(service.calls, 1);

      final all = await cache.load(session: session, notebookId: -1);
      expect(all.words, hasLength(2));
      expect(service.calls, 2);

      final derived = await cache.load(session: session, notebookId: 13);
      expect(derived.words, isEmpty);
      expect(service.calls, 2);

      await cache.load(session: session, notebookId: 12);
      expect(service.calls, 2);
    },
  );

  test('refresh forces a request for the current notebook', () async {
    final service = _CountingWordService(
      allWords: const <Word>[Word(id: 1, kana: 'べんきょう', meaning: '学习')],
    );
    final cache = NotebookWordsCache(service);

    await cache.load(session: session, notebookId: 12);
    await cache.load(session: session, notebookId: 12);
    expect(service.calls, 1);

    await cache.load(session: session, notebookId: 12, refresh: true);
    expect(service.calls, 2);
    expect(service.requestedNotebooks, <int>[12, 12]);
  });

  test(
    'server changes reset the cache even when the token is unchanged',
    () async {
      final service = _CountingWordService(
        allWords: const <Word>[Word(id: 1, kana: 'べんきょう', meaning: '学习')],
      );
      final cache = NotebookWordsCache(service);

      await cache.load(session: session, notebookId: 12);
      expect(service.calls, 1);

      final otherServer = AuthSession(
        token: session.token,
        userId: session.userId,
        userType: session.userType,
        expiresAt: session.expiresAt,
        serverIdentity: 'https://other.example.com:443',
      );
      await cache.load(session: otherServer, notebookId: 12);
      expect(service.calls, 2);
    },
  );

  test('clear and token changes reset the cache', () async {
    final service = _CountingWordService(
      allWords: const <Word>[Word(id: 1, kana: 'べんきょう', meaning: '学习')],
    );
    final cache = NotebookWordsCache(service);

    await cache.load(session: session, notebookId: 12);
    expect(service.calls, 1);

    cache.clear();
    await cache.load(session: session, notebookId: 12);
    expect(service.calls, 2);

    final otherSession = AuthSession(
      token: 'other-token',
      userId: 1,
      userType: 'user',
      expiresAt: DateTime.utc(2099),
      serverIdentity: 'https://example.com:443',
    );
    await cache.load(session: otherSession, notebookId: 12);
    expect(service.calls, 3);
  });
}
