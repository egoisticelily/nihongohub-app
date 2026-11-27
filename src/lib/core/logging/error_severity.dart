import '../errors/api_error_code.dart';
import '../errors/app_exception.dart';

/// Severity assigned to an error before deciding whether to persist it.
enum ErrorSeverity { info, warning, error, critical }

/// Shared severity policy for API and application failures.
ErrorSeverity severityForAppException(AppException error) {
  switch (error.type) {
    case AppErrorType.network:
    case AppErrorType.timeout:
    case AppErrorType.tls:
      return ErrorSeverity.warning;
    case AppErrorType.api:
      final code = error.apiCode;
      if (code == ApiErrorCode.invalidCredentials) {
        return ErrorSeverity.warning;
      }
      if (code != null && ApiErrorCode.isTokenFailure(code)) {
        return ErrorSeverity.warning;
      }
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
