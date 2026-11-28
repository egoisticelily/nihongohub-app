import '../errors/api_error_code.dart';
import '../errors/app_exception.dart';

/// Parsed NihongoHub response envelope.
///
/// Transport errors are thrown by the API client. HTTP and API-level failures
/// remain inspectable here so batch operations can read `responseDataList`
/// without treating the whole request as a transport failure.
class ApiResponse {
  const ApiResponse({
    required this.success,
    required this.code,
    required this.httpStatus,
    this.message,
    this.data,
    this.errorLogged = false,
  });

  factory ApiResponse.fromJson(Object? json, {required int httpStatus}) {
    if (json is! Map) {
      throw AppException(
        AppErrorType.invalidResponse,
        httpStatus: httpStatus,
        message: 'Response body is not a JSON object',
      );
    }

    final values = <String, Object?>{};
    for (final entry in json.entries) {
      final key = entry.key;
      if (key is! String) {
        throw AppException(
          AppErrorType.invalidResponse,
          httpStatus: httpStatus,
          message: 'Response object contains a non-string key',
        );
      }
      values[key] = entry.value;
    }

    final success = values['success'];
    final code = values['code'];
    if (success is! bool || code is! int) {
      throw AppException(
        AppErrorType.invalidResponse,
        httpStatus: httpStatus,
        message: 'Response envelope is missing success/code',
      );
    }

    final message = values['message'];
    return ApiResponse(
      success: success,
      code: code,
      httpStatus: httpStatus,
      message: message is String ? message : null,
      data: values['data'],
    );
  }

  final bool success;
  final int code;
  final int httpStatus;
  final String? message;
  final Object? data;

  /// Whether a persistent log entry was already written for this failed
  /// response by `ApiClient`.
  final bool errorLogged;

  bool get isSuccessful => success && code == ApiErrorCode.success;

  bool get isTokenFailure =>
      ApiErrorCode.isTokenFailure(code) ||
      (httpStatus == 401 && code != ApiErrorCode.invalidCredentials);

  ApiResponse withErrorLogged() {
    if (errorLogged) {
      return this;
    }
    return ApiResponse(
      success: success,
      code: code,
      httpStatus: httpStatus,
      message: message,
      data: data,
      errorLogged: true,
    );
  }

  /// Throws unless the envelope reports overall success.
  ///
  /// Batch delete callers should inspect [data] themselves before calling this
  /// so partial failures in `responseDataList` are not lost.
  void ensureSuccess() {
    if (isSuccessful) {
      return;
    }
    if (isTokenFailure) {
      throw AppException(
        AppErrorType.authentication,
        apiCode: code,
        httpStatus: httpStatus,
        message: message,
        isLogged: errorLogged,
      );
    }
    throw AppException(
      AppErrorType.api,
      apiCode: code,
      httpStatus: httpStatus,
      message: message,
      isLogged: errorLogged,
    );
  }

  Map<String, dynamic> requireDataMap() {
    final value = data;
    final result = <String, dynamic>{};
    if (value is Map) {
      for (final entry in value.entries) {
        final key = entry.key;
        if (key is! String) {
          throw AppException(
            AppErrorType.invalidResponse,
            apiCode: code,
            httpStatus: httpStatus,
            message: 'Response data contains a non-string key',
          );
        }
        result[key] = entry.value;
      }
      return result;
    }
    throw AppException(
      AppErrorType.invalidResponse,
      apiCode: code,
      httpStatus: httpStatus,
      message: 'Response data is not an object',
    );
  }
}
