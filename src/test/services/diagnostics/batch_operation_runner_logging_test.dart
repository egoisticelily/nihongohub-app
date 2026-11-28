import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/errors/app_exception.dart';
import 'package:nihongohub_app/core/logging/error_log_context.dart';
import 'package:nihongohub_app/core/logging/error_report_entry.dart';
import 'package:nihongohub_app/core/logging/error_reporter.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/models/word/word.dart';
import 'package:nihongohub_app/services/diagnostics/batch_operation_runner.dart';

class _RecordingReporter implements ErrorReporter {
  final List<ErrorReportEntry> entries = <ErrorReportEntry>[];

  @override
  Future<void> record({
    required ErrorReportEntry entry,
    ErrorLogContext? context,
  }) async {
    entries.add(entry);
  }
}

void main() {
  final session = AuthSession(
    token: 'token',
    userId: 7,
    userType: 'user',
    expiresAt: DateTime.utc(2099),
    serverIdentity: 'https://example.com:443',
  );
  const word = Word(id: 3, kana: 'あ', meaning: 'a');

  test(
    'does not duplicate an API failure already logged by ApiClient',
    () async {
      final reporter = _RecordingReporter();
      final runner = BatchOperationRunner(reporter);

      final report = await runner.run(
        session: session,
        operation: BatchOperationKind.deleteWords,
        words: const <Word>[word],
        action: (_) async {
          throw const AppException(
            AppErrorType.api,
            apiCode: 9000,
            httpStatus: 500,
            message: 'server failed',
            isLogged: true,
          );
        },
      );

      expect(report.failed, 1);
      expect(report.failures.single.word.id, 3);
      expect(reporter.entries, isEmpty);
    },
  );

  test('logs a business failure that never reached an API request', () async {
    final reporter = _RecordingReporter();
    final runner = BatchOperationRunner(reporter);

    final report = await runner.run(
      session: session,
      operation: BatchOperationKind.addToNotebook,
      words: const <Word>[word],
      notebookId: 9,
      action: (_) async {
        throw const AppException(
          AppErrorType.api,
          apiCode: 1004,
          message: 'word already exists',
        );
      },
    );

    expect(report.failed, 1);
    expect(reporter.entries, hasLength(1));
    final entry = reporter.entries.single;
    expect(entry.type, AppErrorType.api.name);
    expect(entry.apiCode, 1004);
    expect(entry.wordId, 3);
    expect(entry.notebookId, 9);
    expect(entry.operation, BatchOperationKind.addToNotebook.name);
  });
}
