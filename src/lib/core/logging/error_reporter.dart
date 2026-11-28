import '../errors/app_exception.dart';
import 'error_log_context.dart';
import 'error_report_entry.dart';
import 'error_severity.dart';

/// Sink for persistent error entries.
///
/// Implementations must not throw: logging failures are reported through the
/// runtime logger and never interrupt the operation being logged.
abstract interface class ErrorReporter {
  Future<void> record({
    required ErrorReportEntry entry,
    ErrorLogContext? context,
  });
}

/// Logs [error] once unless it already reached [ErrorReporter], then returns
/// the exception marked as logged when a report was written.
Future<AppException> logApiFailure({
  required ErrorReporter? reporter,
  required AppException error,
  required String operation,
  String? endpoint,
  ErrorLogContext? context,
  int? wordId,
  int? notebookId,
}) async {
  if (error.isLogged || reporter == null) {
    return error;
  }
  try {
    await reporter.recordApiError(
      error: error,
      operation: operation,
      endpoint: endpoint ?? '',
      context: context,
      wordId: wordId,
      notebookId: notebookId,
    );
    return error.markLogged();
  } catch (_) {
    return error;
  }
}

/// Convenience builders shared by API and application layers.
extension ErrorReporterExtension on ErrorReporter {
  Future<void> recordApiError({
    required AppException error,
    required String operation,
    required String endpoint,
    ErrorLogContext? context,
    ErrorSeverity? severity,
    int? wordId,
    int? notebookId,
  }) {
    return record(
      entry: ErrorReportEntry(
        timestamp: DateTime.now().toUtc(),
        operation: operation,
        severity: severity ?? severityForAppException(error),
        type: error.type.name,
        detail: error.logDetail,
        endpoint: endpoint,
        wordId: wordId,
        notebookId: notebookId,
        apiCode: error.apiCode,
        httpStatus: error.httpStatus,
      ),
      context: context,
    );
  }

  Future<void> recordAppError({
    required String operation,
    required Object error,
    ErrorLogContext? context,
    ErrorSeverity severity = ErrorSeverity.error,
    String? detail,
    String? endpoint,
    int? wordId,
    int? notebookId,
  }) {
    final appError = error is AppException ? error : null;
    return record(
      entry: ErrorReportEntry(
        timestamp: DateTime.now().toUtc(),
        operation: operation,
        severity: severity,
        type: appError?.type.name ?? error.runtimeType.toString(),
        detail: detail ?? appError?.logDetail ?? error.runtimeType.toString(),
        endpoint: endpoint,
        wordId: wordId,
        notebookId: notebookId,
        apiCode: appError?.apiCode,
        httpStatus: appError?.httpStatus,
      ),
      context: context,
    );
  }
}
