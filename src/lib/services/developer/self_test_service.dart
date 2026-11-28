import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/app_info/app_info.dart';
import '../../core/errors/app_exception.dart';
import '../../core/storage/secure_credential_storage.dart';
import '../../core/storage/secure_token_storage.dart';
import '../../core/utils/romaji_kana.dart';
import '../../data/models/auth/auth_session.dart';
import '../../data/models/auth/login_result.dart';
import '../../data/models/auth/saved_credentials.dart';
import '../../data/models/notebook/notebook.dart';
import '../../data/models/server/server_config.dart';
import '../../data/models/word/word.dart';
import '../../data/repositories/auth_repository.dart';
import '../handwriting/handwriting_engine.dart';
import '../notebook/vocabulary_notebook_service.dart';
import '../practice/models/practice_direction.dart';
import '../practice/models/practice_scope.dart';
import '../practice/practice_service.dart';
import '../server_config/server_config_service.dart';
import '../word/word_service.dart';
import 'self_test_models.dart';

/// Runs the developer self-test with an isolated, non-logging API client.
///
/// The test creates only temporary notebooks/words and removes them again. It
/// never calls the app's [ApiClient] with its error reporter, and the report is
/// written to a separate temporary file instead of the normal error logs.
class SelfTestService {
  SelfTestService({
    required ServerConfigService configService,
    required TokenStorage tokenStorage,
    required CredentialStorage credentialStorage,
    required AuthRepository authRepository,
    required VocabularyNotebookService notebookService,
    required WordService wordService,
    required HandwritingEngine handwritingEngine,
    PracticeService? practiceService,
    Directory? reportDirectory,
  }) : _configService = configService,
       _tokenStorage = tokenStorage,
       _credentialStorage = credentialStorage,
       _authRepository = authRepository,
       _notebookService = notebookService,
       _wordService = wordService,
       _handwritingEngine = handwritingEngine,
       _practiceService = practiceService ?? PracticeService(),
       _reportDirectory = reportDirectory;

  final ServerConfigService _configService;
  final TokenStorage _tokenStorage;
  final CredentialStorage _credentialStorage;
  final AuthRepository _authRepository;
  final VocabularyNotebookService _notebookService;
  final WordService _wordService;
  final HandwritingEngine _handwritingEngine;
  final PracticeService _practiceService;
  final Directory? _reportDirectory;

  AuthSession? _session;
  String? _authMethod;
  Notebook? _testNotebook;
  int? _testWordId;
  final Set<int> _createdWordIds = <int>{};
  final Set<int> _createdNotebookIds = <int>{};
  final Set<String> _createdNotebookNames = <String>{};
  List<int> _batchWordIds = <int>[];
  List<int> _batchNotebookIds = <int>[];
  List<String> _batchNotebookNames = <String>[];

  Future<SelfTestRunResult> run({
    required AppInfo appInfo,
    required Future<SelfTestCredentials?> Function(String? suggestedUsername)
    requestCredentials,
    void Function(SelfTestCheck check)? onCheck,
  }) async {
    _session = null;
    _authMethod = null;
    _testNotebook = null;
    _testWordId = null;
    _createdWordIds.clear();
    _createdNotebookIds.clear();
    _createdNotebookNames.clear();
    _batchWordIds = <int>[];
    _batchNotebookIds = <int>[];
    _batchNotebookNames = <String>[];

    final startedAt = DateTime.now().toUtc();
    final checks = <SelfTestCheck>[];

    Future<void> check(String id, Future<String?> Function() body) async {
      final stopwatch = Stopwatch()..start();
      SelfTestCheck result;
      try {
        final detail = await body();
        result = SelfTestCheck(
          id: id,
          status: SelfTestStatus.passed,
          duration: stopwatch.elapsed,
          detail: detail ?? 'OK',
        );
      } on SelfTestSkipped catch (error) {
        result = SelfTestCheck(
          id: id,
          status: SelfTestStatus.skipped,
          duration: stopwatch.elapsed,
          detail: error.reason,
        );
      } on AppException catch (error) {
        result = SelfTestCheck(
          id: id,
          status: SelfTestStatus.failed,
          duration: stopwatch.elapsed,
          detail: error.logDetail,
          errorType: error.type.name,
          apiCode: error.apiCode,
          httpStatus: error.httpStatus,
        );
      } catch (error) {
        result = SelfTestCheck(
          id: id,
          status: SelfTestStatus.failed,
          duration: stopwatch.elapsed,
          detail: error is SelfTestFailure
              ? error.message
              : error.runtimeType.toString(),
          errorType: error is SelfTestFailure
              ? 'assertion'
              : error.runtimeType.toString(),
        );
      }
      checks.add(result);
      onCheck?.call(result);
    }

    ServerConfig? config;
    final suffix = DateTime.now().millisecondsSinceEpoch.toString();
    final tag = 'self-test-$suffix';
    final notebookName = 'NihongoHub SelfTest $suffix';
    final wordMeaning = 'NihongoHub self-test $suffix';

    await check('env.app_version', () async => appInfo.displayVersion);
    await check(
      'env.platform',
      () async =>
          '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
    );
    await check('env.locale', () async => Platform.localeName);

    await check('local.kana_conversion', () async {
      final kya = RomajiKanaConverter.convert('kya');
      final nn = RomajiKanaConverter.convert('nn');
      if (kya.committed != 'きゃ' ||
          kya.pending.isNotEmpty ||
          nn.committed != 'ん' ||
          nn.pending.isNotEmpty) {
        throw const SelfTestFailure(
          'Romaji conversion returned unexpected kana',
        );
      }
      return 'kya=きゃ, nn=ん';
    });

    await check('local.practice', () async {
      const words = <Word>[
        Word(
          id: 1,
          kannji: '食べる',
          kana: 'たべる',
          akusennto: 0,
          meaning: 'to eat',
        ),
        Word(
          id: 2,
          kannji: '飲む',
          kana: 'のむ',
          akusennto: 0,
          meaning: 'to drink',
        ),
        Word(id: 3, kannji: '行く', kana: 'いく', akusennto: 0, meaning: 'to go'),
      ];
      final input = _practiceService.createSession(
        scope: const PracticeScope(words: words),
        direction: PracticeDirection.kanaKanji,
        limit: 10,
      );
      final choice = _practiceService.createSession(
        scope: const PracticeScope(words: words),
        direction: PracticeDirection.meaningKana,
        limit: 10,
      );
      if (input.questions.isEmpty ||
          choice.questions.isEmpty ||
          choice.questions.first.choices.length < 2) {
        throw const SelfTestFailure('Practice question generation is empty');
      }
      return '${input.questions.length} input, ${choice.questions.length} choice';
    });

    await check('local.handwriting_model', () async {
      final status = await _handwritingEngine.modelStatus();
      return 'status=${status.name}';
    });

    await check('config.load', () async {
      final loaded = await _configService.load();
      config = loaded;
      if (loaded == null || !loaded.isConfigured) {
        throw const SelfTestSkipped('server is not configured');
      }
      return loaded.serverIdentity;
    });

    await check('auth.session', () async {
      final currentConfig = config;
      if (currentConfig == null || !currentConfig.isConfigured) {
        throw const SelfTestSkipped('server is not configured');
      }
      _session = await _authenticate(
        currentConfig,
        requestCredentials: requestCredentials,
      );
      return '${_authMethod ?? 'unknown'}, user=${_session!.userId}';
    });

    await check('api.auth.login', () async {
      if (_session == null) {
        throw const SelfTestSkipped('no valid sign-in available');
      }
      if (_authMethod == 'token') {
        throw const SelfTestSkipped(
          'valid token used; login endpoint was not exercised',
        );
      }
      return _authMethod ?? 'unknown';
    });

    await check('api.password_change', () async {
      throw const SelfTestSkipped(
        'not run to avoid changing the account password',
      );
    });

    if (_session == null) {
      await check('api.all', () async {
        throw const SelfTestSkipped(
          'API checks skipped because no valid sign-in was available',
        );
      });
    } else {
      final session = _session!;

      await check('api.notebooks.list', () async {
        final notebooks = await _notebookService.list(session);
        return '${notebooks.length} notebooks';
      });

      await check('api.notebooks.search_by_tag', () async {
        final notebooks = await _notebookService.searchByTag(session, tag);
        return '${notebooks.length} match(es)';
      });

      await check('api.words.search', () async {
        final result = await _wordService.search(session, tag);
        return '${result.words.length} match(es)';
      });

      await check('api.notebooks.create', () async {
        _createdNotebookNames.add(notebookName);
        await _notebookService.create(
          session: session,
          name: notebookName,
          note: 'Temporary NihongoHub self-test notebook',
          tags: <String>[tag],
        );
        _testNotebook = await _findNotebook(session, notebookName);
        _createdNotebookIds.add(_testNotebook!.id);
        return 'id=${_testNotebook!.id}';
      });

      await check('api.notebooks.update', () async {
        final notebook = _testNotebook;
        if (notebook == null) {
          throw const SelfTestSkipped('test notebook was not created');
        }
        final updatedName = '$notebookName updated';
        await _notebookService.update(
          session: session,
          notebook: notebook,
          name: updatedName,
          note: 'Updated by NihongoHub self-test',
        );
        _testNotebook = Notebook(
          id: notebook.id,
          name: updatedName,
          note: 'Updated by NihongoHub self-test',
          tags: notebook.tags,
        );
        return 'id=${notebook.id}';
      });

      await check('api.notebooks.search_by_tag.created', () async {
        final notebook = _testNotebook;
        if (notebook == null) {
          throw const SelfTestSkipped('test notebook was not created');
        }
        final notebooks = await _notebookService.searchByTag(session, tag);
        if (!notebooks.any((item) => item.id == notebook.id)) {
          throw const SelfTestFailure('Created notebook was not found by tag');
        }
        return 'id=${notebook.id}';
      });

      await check('api.words.create', () async {
        final id = await _wordService.createAndResolve(
          session: session,
          kannji: '自己試験',
          kana: 'じこしけん',
          akusennto: 0,
          meaning: wordMeaning,
          note: 'Temporary NihongoHub self-test word',
        );
        _testWordId = id;
        _createdWordIds.add(id);
        return 'id=$id';
      });

      await check('api.words.update', () async {
        final id = _testWordId;
        if (id == null) {
          throw const SelfTestSkipped('test word was not created');
        }
        await _wordService.update(
          session: session,
          id: id,
          kannji: '自己試験',
          kana: 'じこしけん',
          akusennto: 1,
          meaning: '$wordMeaning updated',
          note: 'Updated by NihongoHub self-test',
        );
        return 'id=$id';
      });

      await check('api.notebooks.add_word', () async {
        final notebook = _testNotebook;
        final wordId = _testWordId;
        if (notebook == null || wordId == null) {
          throw const SelfTestSkipped('test notebook or word is missing');
        }
        await _notebookService.addWord(
          session: session,
          wordId: wordId,
          notebookId: notebook.id,
        );
        return 'word=$wordId notebook=${notebook.id}';
      });

      await check('api.words.search_by_notebook', () async {
        final notebook = _testNotebook;
        final wordId = _testWordId;
        if (notebook == null || wordId == null) {
          throw const SelfTestSkipped('test notebook or word is missing');
        }
        final result = await _wordService.wordsOf(session, notebook.id);
        if (!result.words.any((word) => word.id == wordId)) {
          throw const SelfTestFailure(
            'Added word was not returned by notebook',
          );
        }
        return '${result.words.length} words';
      });

      await check('api.notebooks.remove_word', () async {
        final notebook = _testNotebook;
        final wordId = _testWordId;
        if (notebook == null || wordId == null) {
          throw const SelfTestSkipped('test notebook or word is missing');
        }
        await _notebookService.removeWord(
          session: session,
          wordId: wordId,
          notebookId: notebook.id,
        );
        return 'word=$wordId notebook=${notebook.id}';
      });

      await check('api.words.search_by_notebook.after_remove', () async {
        final notebook = _testNotebook;
        final wordId = _testWordId;
        if (notebook == null || wordId == null) {
          throw const SelfTestSkipped('test notebook or word is missing');
        }
        final result = await _wordService.wordsOf(session, notebook.id);
        if (result.words.any((word) => word.id == wordId)) {
          throw const SelfTestFailure(
            'Removed word is still returned by the notebook',
          );
        }
        return '${result.words.length} words';
      });

      await check('api.words.delete', () async {
        final id = _testWordId;
        if (id == null) {
          throw const SelfTestSkipped('test word was not created');
        }
        await _wordService.delete(session: session, id: id);
        _createdWordIds.remove(id);
        _testWordId = null;
        return 'id=$id';
      });

      await check('api.notebooks.delete', () async {
        final notebook = _testNotebook;
        if (notebook == null) {
          throw const SelfTestSkipped('test notebook was not created');
        }
        await _notebookService.delete(session: session, notebook: notebook);
        _createdNotebookIds.remove(notebook.id);
        _createdNotebookNames.removeWhere(
          (name) => name.startsWith(notebookName),
        );
        _testNotebook = null;
        return 'id=${notebook.id}';
      });

      await check('api.words.create_batch', () async {
        _batchWordIds = <int>[];
        for (var index = 0; index < 2; index++) {
          final id = await _wordService.createAndResolve(
            session: session,
            kannji: '自己試験',
            kana: 'じこしけん',
            akusennto: 0,
            meaning: '$wordMeaning batch $index',
            note: 'Temporary NihongoHub self-test word',
          );
          _batchWordIds.add(id);
          _createdWordIds.add(id);
        }
        return 'ids=${_batchWordIds.join(',')}';
      });

      await check('api.words.delete_batch', () async {
        if (_batchWordIds.isEmpty) {
          throw const SelfTestSkipped('batch words were not created');
        }
        final ids = List<int>.of(_batchWordIds);
        final failures = await _wordService.deleteBatch(
          session: session,
          ids: ids,
        );
        if (failures.isNotEmpty) {
          throw SelfTestFailure(
            'Batch word delete returned ${failures.length} failure(s)',
          );
        }
        _createdWordIds.removeAll(ids);
        _batchWordIds = <int>[];
        return 'ids=${ids.join(',')}';
      });

      await check('api.notebooks.create_batch', () async {
        _batchNotebookIds = <int>[];
        _batchNotebookNames = <String>[];
        for (var index = 0; index < 2; index++) {
          final name = '$notebookName batch $index';
          _createdNotebookNames.add(name);
          _batchNotebookNames.add(name);
          await _notebookService.create(
            session: session,
            name: name,
            note: 'Temporary NihongoHub self-test notebook',
            tags: <String>[tag],
          );
          final notebook = await _findNotebook(session, name);
          _batchNotebookIds.add(notebook.id);
          _createdNotebookIds.add(notebook.id);
        }
        return 'ids=${_batchNotebookIds.join(',')}';
      });

      await check('api.notebooks.delete_batch', () async {
        if (_batchNotebookIds.isEmpty) {
          throw const SelfTestSkipped('batch notebooks were not created');
        }
        final ids = List<int>.of(_batchNotebookIds);
        final failures = await _notebookService.deleteBatch(
          session: session,
          ids: ids,
        );
        if (failures.isNotEmpty) {
          throw SelfTestFailure(
            'Batch notebook delete returned ${failures.length} failure(s)',
          );
        }
        _createdNotebookIds.removeAll(ids);
        _createdNotebookNames.removeAll(_batchNotebookNames);
        _batchNotebookIds = <int>[];
        _batchNotebookNames = <String>[];
        return 'ids=${ids.join(',')}';
      });

      await check('api.cleanup', () async {
        if (_createdWordIds.isEmpty &&
            _createdNotebookIds.isEmpty &&
            _createdNotebookNames.isEmpty) {
          return 'no temporary data left';
        }
        final errors = <String>[];
        for (final id in _createdWordIds.toList()) {
          try {
            await _wordService.delete(session: session, id: id);
            _createdWordIds.remove(id);
          } catch (error) {
            errors.add('word $id: ${_errorLabel(error)}');
          }
        }
        for (final id in _createdNotebookIds.toList()) {
          try {
            await _notebookService.delete(
              session: session,
              notebook: Notebook(id: id, name: 'cleanup'),
            );
            _createdNotebookIds.remove(id);
          } catch (error) {
            errors.add('notebook $id: ${_errorLabel(error)}');
          }
        }
        if (_createdNotebookNames.isNotEmpty) {
          try {
            final notebooks = await _notebookService.list(session);
            for (final notebook in notebooks) {
              if (!_createdNotebookNames.contains(notebook.name)) {
                continue;
              }
              try {
                await _notebookService.delete(
                  session: session,
                  notebook: notebook,
                );
                _createdNotebookIds.remove(notebook.id);
                _createdNotebookNames.remove(notebook.name);
              } catch (error) {
                errors.add('notebook ${notebook.id}: ${_errorLabel(error)}');
              }
            }
          } catch (error) {
            errors.add('notebook lookup: ${_errorLabel(error)}');
          }
        }
        if (errors.isNotEmpty) {
          throw SelfTestFailure('cleanup failed: ${errors.join('; ')}');
        }
        return 'temporary data removed';
      });
    }

    if (_session == null) {
      await check('api.cleanup', () async {
        return 'no API session; no temporary data created';
      });
    }

    final finishedAt = DateTime.now().toUtc();
    final reportText = _buildReport(
      startedAt: startedAt,
      finishedAt: finishedAt,
      checks: checks,
      appInfo: appInfo,
      config: config,
      session: _session,
    );

    File? reportFile;
    String? reportError;
    try {
      reportFile = await _writeReport(reportText, startedAt);
    } catch (error) {
      reportError = error.runtimeType.toString();
    }

    return SelfTestRunResult(
      startedAt: startedAt,
      finishedAt: finishedAt,
      checks: List<SelfTestCheck>.unmodifiable(checks),
      appVersion: appInfo.displayVersion,
      serverIdentity: config?.serverIdentity,
      userId: _session?.userId,
      authMethod: _authMethod,
      reportFile: reportFile,
      reportError: reportError,
    );
  }

  Future<AuthSession> _authenticate(
    ServerConfig config, {
    required Future<SelfTestCredentials?> Function(String? suggestedUsername)
    requestCredentials,
  }) async {
    AuthSession? stored;
    try {
      stored = await _tokenStorage.read();
    } catch (_) {
      stored = null;
    }

    if (stored != null && stored.matchesServer(config) && !stored.isExpired) {
      try {
        await _authRepository.heartbeat(config: config, token: stored.token);
        _authMethod = 'token';
        return stored;
      } on AppException catch (error) {
        if (!error.isAuthenticationFailure) {
          rethrow;
        }
      }
    }

    SavedCredentials? saved;
    try {
      saved = await _credentialStorage.read();
    } catch (_) {
      saved = null;
    }

    if (saved != null && saved.serverIdentity == config.serverIdentity) {
      try {
        final result = await _authRepository.login(
          config: config,
          username: saved.username,
          password: saved.password,
        );
        final session = _sessionFromLoginResult(result, config);
        _authMethod = 'saved credentials';
        return session;
      } on AppException catch (error) {
        if (!error.isAuthenticationFailure) {
          rethrow;
        }
      }
    }

    for (var attempt = 0; attempt < 2; attempt++) {
      final credentials = await requestCredentials(saved?.username);
      if (credentials == null) {
        throw const SelfTestSkipped('credentials were not provided');
      }
      try {
        final result = await _authRepository.login(
          config: config,
          username: credentials.username.trim(),
          password: credentials.password,
        );
        final session = _sessionFromLoginResult(result, config);
        _authMethod = 'entered credentials';
        return session;
      } on AppException catch (error) {
        if (!error.isAuthenticationFailure) {
          rethrow;
        }
      }
    }

    throw const AppException(
      AppErrorType.authentication,
      message: 'Entered credentials were rejected',
    );
  }

  AuthSession _sessionFromLoginResult(LoginResult result, ServerConfig config) {
    final session = AuthSession.fromLoginResult(result, config);
    if (session.isExpired) {
      throw const AppException(
        AppErrorType.invalidResponse,
        message: 'Login response token is already expired',
      );
    }
    return session;
  }

  Future<Notebook> _findNotebook(AuthSession session, String name) async {
    final notebooks = await _notebookService.list(session);
    for (final notebook in notebooks) {
      if (notebook.name == name) {
        return notebook;
      }
    }
    throw const AppException(
      AppErrorType.invalidResponse,
      message: 'Created notebook could not be located',
    );
  }

  String _errorLabel(Object error) {
    if (error is AppException) {
      return '${error.type.name}'
          '${error.apiCode == null ? '' : ' api=${error.apiCode}'}';
    }
    return error.runtimeType.toString();
  }

  String _buildReport({
    required DateTime startedAt,
    required DateTime finishedAt,
    required List<SelfTestCheck> checks,
    required AppInfo appInfo,
    required ServerConfig? config,
    required AuthSession? session,
  }) {
    final passed = checks
        .where((c) => c.status == SelfTestStatus.passed)
        .length;
    final failed = checks
        .where((c) => c.status == SelfTestStatus.failed)
        .length;
    final skipped = checks
        .where((c) => c.status == SelfTestStatus.skipped)
        .length;

    return <String>[
      'NihongoHub Self-Test Report',
      'format=1',
      'started_at=${startedAt.toIso8601String()}',
      'finished_at=${finishedAt.toIso8601String()}',
      'duration_ms=${finishedAt.difference(startedAt).inMilliseconds}',
      'result=${failed == 0 ? 'PASS' : 'FAIL'}',
      'app_version=${appInfo.displayVersion}',
      'platform=${Platform.operatingSystem}',
      'platform_version=${Platform.operatingSystemVersion}',
      'locale=${Platform.localeName}',
      'server=${config?.serverIdentity ?? '-'}',
      'user_id=${session?.userId ?? '-'}',
      'auth_method=${_authMethod ?? '-'}',
      'checks_total=${checks.length}',
      'checks_passed=$passed',
      'checks_failed=$failed',
      'checks_skipped=$skipped',
      '---',
      ...checks.map((check) => check.toReportLine()),
      '',
    ].join('\n');
  }

  Future<File> _writeReport(String report, DateTime startedAt) async {
    final baseDirectory = _reportDirectory ?? await getTemporaryDirectory();
    final directory = Directory(
      '${baseDirectory.path}${Platform.pathSeparator}nihongohub_self_test',
    );
    await directory.create(recursive: true);

    final stamp = startedAt.toIso8601String().replaceAll(RegExp(r'[:.]'), '-');
    final file = File(
      '${directory.path}${Platform.pathSeparator}self_test_${stamp}.log',
    );
    await file.writeAsString(report, flush: true);
    return file;
  }
}

class SelfTestFailure implements Exception {
  const SelfTestFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
