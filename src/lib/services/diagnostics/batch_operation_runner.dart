import '../../core/errors/api_error_code.dart';
import '../../core/errors/app_exception.dart';
import '../../data/models/auth/auth_session.dart';
import '../../data/models/word/word.dart';
import 'error_report_service.dart';

/// Batch operation kinds exposed in the word action center.
enum BatchOperationKind { deleteWords, addToNotebook, removeFromNotebook }

class BatchOperationFailure {
  const BatchOperationFailure({
    required this.word,
    required this.error,
    required this.severity,
  });

  final Word word;
  final AppException error;
  final ErrorSeverity severity;
}

class BatchOperationReport {
  const BatchOperationReport({
    required this.total,
    required this.success,
    required this.failures,
  });

  final int total;
  final int success;
  final List<BatchOperationFailure> failures;

  int get failed => failures.length;
}

/// Runs a batch operation word-by-word, aggregates errors and writes
/// warning/error/critical entries to the error log.
class BatchOperationRunner {
  BatchOperationRunner(this._errorReportService);

  final ErrorReportService _errorReportService;

  Future<BatchOperationReport> run({
    required AuthSession session,
    required BatchOperationKind operation,
    required List<Word> words,
    required Future<void> Function(Word word) action,
    int? notebookId,
  }) async {
    var success = 0;
    final failures = <BatchOperationFailure>[];

    for (final word in words) {
      try {
        await action(word);
        success++;
      } on AppException catch (error) {
        if (error.isAuthenticationFailure) {
          rethrow;
        }
        final severity = _severityFor(error);
        failures.add(
          BatchOperationFailure(word: word, error: error, severity: severity),
        );
        await _errorReportService.record(
          session: session,
          entry: ErrorReportEntry(
            timestamp: DateTime.now().toUtc(),
            operation: operation.name,
            severity: severity,
            type: error.type.name,
            detail: _detailOf(error),
            wordId: word.id,
            notebookId: notebookId,
            apiCode: error.apiCode,
            httpStatus: error.httpStatus,
          ),
        );
      } catch (error) {
        final appError = AppException(AppErrorType.unknown, cause: error);
        failures.add(
          BatchOperationFailure(
            word: word,
            error: appError,
            severity: ErrorSeverity.error,
          ),
        );
        await _errorReportService.record(
          session: session,
          entry: ErrorReportEntry(
            timestamp: DateTime.now().toUtc(),
            operation: operation.name,
            severity: ErrorSeverity.error,
            type: AppErrorType.unknown.name,
            detail: error.runtimeType.toString(),
            wordId: word.id,
            notebookId: notebookId,
          ),
        );
      }
    }

    return BatchOperationReport(
      total: words.length,
      success: success,
      failures: failures,
    );
  }

  ErrorSeverity _severityFor(AppException error) {
    switch (error.type) {
      case AppErrorType.network:
      case AppErrorType.timeout:
      case AppErrorType.tls:
        return ErrorSeverity.warning;
      case AppErrorType.api:
        final code = error.apiCode;
        if (code != null && ApiErrorCode.isServerError(code)) {
          return ErrorSeverity.error;
        }
        if (code != null && ApiErrorCode.isRequestError(code)) {
          return ErrorSeverity.warning;
        }
        return ErrorSeverity.error;
      case AppErrorType.http:
        final status = error.httpStatus;
        if (status != null && status >= 500) {
          return ErrorSeverity.error;
        }
        return ErrorSeverity.warning;
      case AppErrorType.authentication:
        return ErrorSeverity.warning;
      case AppErrorType.invalidResponse:
      case AppErrorType.storage:
      case AppErrorType.unknown:
        return ErrorSeverity.error;
    }
  }

  String _detailOf(AppException error) {
    final parts = <String>[];
    if (error.message != null && error.message!.isNotEmpty) {
      parts.add(error.message!);
    }
    if (error.cause != null) {
      parts.add(error.cause.runtimeType.toString());
    }
    return parts.isEmpty ? error.type.name : parts.join(' | ');
  }
}
