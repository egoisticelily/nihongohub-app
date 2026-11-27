import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/errors/app_exception.dart';
import 'package:nihongohub_app/core/logging/error_log_context.dart';
import 'package:nihongohub_app/core/logging/error_report_entry.dart';
import 'package:nihongohub_app/core/logging/error_reporter.dart';
import 'package:nihongohub_app/core/logging/error_severity.dart';
import 'package:nihongohub_app/core/network/api_response.dart';

class _RecordingReporter implements ErrorReporter {
  final List<ErrorReportEntry> entries = <ErrorReportEntry>[];
  final List<ErrorLogContext?> contexts = <ErrorLogContext?>[];

  @override
  Future<void> record({
    required ErrorReportEntry entry,
    ErrorLogContext? context,
  }) async {
    entries.add(entry);
    contexts.add(context);
  }
}

void main() {
  test('formats one error entry with time, level, type and context', () {
    const context = ErrorLogContext(
      serverIdentity: 'https://example.com:443',
      userId: 7,
      userType: 'user',
    );
    final entry = ErrorReportEntry(
      timestamp: DateTime.utc(2026, 11, 27, 12, 34, 56),
      operation: 'api.post',
      severity: ErrorSeverity.warning,
      type: AppErrorType.timeout.name,
      detail: 'first line\nsecond line',
      endpoint: '/words/search',
      wordId: 3,
      notebookId: 5,
      apiCode: 9000,
      httpStatus: 500,
    );

    final line = entry.toLogLine();

    expect(line, contains('time=2026-11-27T12:34:56.000Z'));
    expect(line, contains('severity=WARNING'));
    expect(line, contains('type=timeout'));
    expect(line, contains('operation=api.post'));
    expect(line, contains('endpoint=/words/search'));
    expect(line, contains('word=3'));
    expect(line, contains('notebook=5'));
    expect(line, contains('api=9000'));
    expect(line, contains('http=500'));
    expect(line, contains('detail=first line second line'));
    expect(line.contains('\n'), isFalse);
    expect(context.key, 'https://example.com:443|7|user');
  });

  test('truncates very long details', () {
    final entry = ErrorReportEntry(
      timestamp: DateTime.utc(2026),
      operation: 'app.test',
      severity: ErrorSeverity.error,
      type: 'unknown',
      detail: 'x' * 1200,
    );

    final line = entry.toLogLine();
    expect(line.length, lessThan(1100));
    expect(line, endsWith('…'));
  });

  test('maps AppException categories to severity', () {
    expect(
      severityForAppException(const AppException(AppErrorType.network)),
      ErrorSeverity.warning,
    );
    expect(
      severityForAppException(const AppException(AppErrorType.timeout)),
      ErrorSeverity.warning,
    );
    expect(
      severityForAppException(const AppException(AppErrorType.tls)),
      ErrorSeverity.warning,
    );
    expect(
      severityForAppException(
        const AppException(AppErrorType.api, apiCode: 1004),
      ),
      ErrorSeverity.warning,
    );
    expect(
      severityForAppException(
        const AppException(AppErrorType.api, apiCode: 1101),
      ),
      ErrorSeverity.warning,
    );
    expect(
      severityForAppException(
        const AppException(AppErrorType.api, apiCode: 9000),
      ),
      ErrorSeverity.error,
    );
    expect(
      severityForAppException(
        const AppException(AppErrorType.http, httpStatus: 500),
      ),
      ErrorSeverity.error,
    );
    expect(
      severityForAppException(
        const AppException(AppErrorType.http, httpStatus: 404),
      ),
      ErrorSeverity.warning,
    );
    expect(
      severityForAppException(const AppException(AppErrorType.authentication)),
      ErrorSeverity.warning,
    );
    expect(
      severityForAppException(const AppException(AppErrorType.invalidResponse)),
      ErrorSeverity.error,
    );
  });

  test('markLogged preserves identifiers and does not touch the message', () {
    final error = const AppException(
      AppErrorType.api,
      apiCode: 9000,
      httpStatus: 500,
      message: 'server failed',
    ).markLogged();

    expect(error.isLogged, isTrue);
    expect(error.type, AppErrorType.api);
    expect(error.apiCode, 9000);
    expect(error.httpStatus, 500);
    expect(error.message, 'server failed');
    expect(error.logDetail, 'server failed');
  });

  test('ApiResponse.ensureSuccess carries the logged flag', () {
    const response = ApiResponse(
      success: false,
      code: 9000,
      httpStatus: 500,
      message: 'server failed',
      errorLogged: true,
    );

    try {
      response.ensureSuccess();
      fail('ensureSuccess should throw');
    } on AppException catch (error) {
      expect(error.type, AppErrorType.api);
      expect(error.apiCode, 9000);
      expect(error.httpStatus, 500);
      expect(error.isLogged, isTrue);
    }
  });

  test('extension builds an API entry without request secrets', () async {
    final reporter = _RecordingReporter();
    final error = const AppException(
      AppErrorType.authentication,
      apiCode: 1103,
      httpStatus: 401,
      message: 'invalid token',
      cause: FormatException('bad body'),
    );

    await reporter.recordApiError(
      error: error,
      operation: 'api.post',
      endpoint: '/words/search',
      context: const ErrorLogContext(
        serverIdentity: 'https://example.com:443',
        userId: 7,
        userType: 'user',
      ),
      wordId: 3,
    );

    expect(reporter.entries, hasLength(1));
    final entry = reporter.entries.single;
    expect(entry.severity, ErrorSeverity.warning);
    expect(entry.type, AppErrorType.authentication.name);
    expect(entry.endpoint, '/words/search');
    expect(entry.wordId, 3);
    expect(entry.apiCode, 1103);
    expect(entry.httpStatus, 401);
    expect(entry.detail, contains('invalid token'));
    expect(entry.toLogLine(), isNot(contains('token=secret')));
  });
}
