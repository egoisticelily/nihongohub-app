import '../../core/errors/app_exception.dart';
import '../../core/logging/error_reporter.dart';
import '../../core/logging/error_severity.dart';
import '../../data/models/auth/auth_session.dart';
import '../../data/models/word/word.dart';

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

/// Runs a batch operation word-by-word and aggregates failures.
///
/// API failures have already been written by `ApiClient`; this runner writes
/// only failures that did not reach a request (business rules, unknown errors)
/// so one failure does not produce duplicate persistent entries.
class BatchOperationRunner {
  BatchOperationRunner(this._errorReporter);

  final ErrorReporter _errorReporter;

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
          if (!error.isLogged) {
            await _errorReporter.recordAppError(
              operation: operation.name,
              error: error,
              severity: severityForAppException(error),
              context: session.errorLogContext,
              wordId: word.id,
              notebookId: notebookId,
            );
          }
          rethrow;
        }

        final severity = severityForAppException(error);
        failures.add(
          BatchOperationFailure(word: word, error: error, severity: severity),
        );
        if (!error.isLogged) {
          await _errorReporter.recordAppError(
            operation: operation.name,
            error: error,
            severity: severity,
            context: session.errorLogContext,
            wordId: word.id,
            notebookId: notebookId,
          );
        }
      } catch (error) {
        final appError = AppException(AppErrorType.unknown, cause: error);
        failures.add(
          BatchOperationFailure(
            word: word,
            error: appError,
            severity: ErrorSeverity.error,
          ),
        );
        await _errorReporter.recordAppError(
          operation: operation.name,
          error: appError,
          severity: ErrorSeverity.error,
          context: session.errorLogContext,
          detail: error.runtimeType.toString(),
          wordId: word.id,
          notebookId: notebookId,
        );
      }
    }

    return BatchOperationReport(
      total: words.length,
      success: success,
      failures: failures,
    );
  }
}
