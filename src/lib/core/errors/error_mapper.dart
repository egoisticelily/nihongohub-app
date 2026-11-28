import 'package:dio/dio.dart';
import 'package:nihongohub_app/l10n/generated/app_localizations.dart';

import 'api_error_code.dart';
import 'app_exception.dart';

/// Converts transport failures and API failures into user-facing messages.
abstract final class ErrorMapper {
  static AppException fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return AppException(AppErrorType.timeout, cause: error);
      case DioExceptionType.badCertificate:
        return AppException(AppErrorType.tls, cause: error);
      case DioExceptionType.connectionError:
        return AppException(AppErrorType.network, cause: error);
      case DioExceptionType.badResponse:
        return AppException(
          AppErrorType.http,
          httpStatus: error.response?.statusCode,
          cause: error,
        );
      case DioExceptionType.cancel:
        return AppException(
          AppErrorType.unknown,
          message: 'Request cancelled',
          cause: error,
        );
      case DioExceptionType.unknown:
        if (error.error is FormatException) {
          return AppException(
            AppErrorType.invalidResponse,
            httpStatus: error.response?.statusCode,
            cause: error,
          );
        }
        final detail = '${error.error ?? ''} ${error.message ?? ''}'
            .toLowerCase();
        if (detail.contains('handshake') ||
            detail.contains('certificate') ||
            detail.contains('certificate_verify_failed')) {
          return AppException(AppErrorType.tls, cause: error);
        }
        return AppException(AppErrorType.network, cause: error);
    }
  }

  static String userMessage(AppException error, AppLocalizations l10n) {
    switch (error.type) {
      case AppErrorType.network:
        return l10n.authErrorNetwork;
      case AppErrorType.timeout:
        return l10n.authErrorTimeout;
      case AppErrorType.tls:
        return l10n.authErrorTls;
      case AppErrorType.authentication:
        return l10n.authErrorUnauthorized;
      case AppErrorType.invalidResponse:
        return l10n.authErrorInvalidResponse;
      case AppErrorType.storage:
        return l10n.authErrorStorage;
      case AppErrorType.api:
        final code = error.apiCode;
        if (code == ApiErrorCode.invalidCredentials) {
          return l10n.authErrorInvalidCredentials;
        }
        if (code != null && ApiErrorCode.isTokenFailure(code)) {
          return l10n.authErrorUnauthorized;
        }
        if (code != null && ApiErrorCode.isRequestError(code)) {
          return l10n.authErrorBadRequest;
        }
        if (code != null && ApiErrorCode.isServerError(code)) {
          return l10n.authErrorServer;
        }
        return l10n.authErrorUnknown;
      case AppErrorType.http:
        final status = error.httpStatus;
        if (status == 404 || status == 405) {
          return l10n.authErrorEndpoint;
        }
        if (status != null && status >= 500) {
          return l10n.authErrorServer;
        }
        if (status != null && status >= 400) {
          return l10n.authErrorBadRequest;
        }
        return l10n.authErrorUnknown;
      case AppErrorType.unknown:
        return l10n.authErrorUnknown;
    }
  }
}
