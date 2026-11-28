import 'dart:convert';

import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../errors/app_exception.dart';
import '../errors/error_mapper.dart';
import '../logging/app_logger.dart';
import '../logging/error_log_context.dart';
import '../logging/error_reporter.dart';
import '../logging/log_messages.dart';
import 'api_response.dart';

/// Unified HTTP client for all NihongoHub API calls.
///
/// Non-2xx responses are resolved instead of thrown so the API envelope can be
/// inspected. Only transport failures become [DioException]s and are mapped by
/// [ErrorMapper]. Every failed request is written to the persistent error log
/// with its endpoint, server/user context and severity.
class ApiClient {
  ApiClient({Dio? dio, ErrorReporter? errorReporter})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: ApiConstants.connectTimeout,
              sendTimeout: ApiConstants.sendTimeout,
              receiveTimeout: ApiConstants.receiveTimeout,
            ),
          ),
      _errorReporter = errorReporter;

  final Dio _dio;
  final ErrorReporter? _errorReporter;

  Future<ApiResponse> post({
    required String baseUrl,
    required String path,
    required Map<String, Object?> body,
    ErrorLogContext? logContext,
    int? wordId,
    int? notebookId,
  }) async {
    final url = '$baseUrl$path';
    AppLogger.debug('${AppLogMessages.apiRequestStarted}: POST $path');

    try {
      final response = await _dio.post<Object?>(
        url,
        data: body,
        options: Options(
          contentType: ApiConstants.jsonContentType,
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
          connectTimeout: ApiConstants.connectTimeout,
          sendTimeout: ApiConstants.sendTimeout,
          receiveTimeout: ApiConstants.receiveTimeout,
        ),
      );

      final httpStatus = response.statusCode ?? 0;
      final payload = response.data;

      Object? decoded;
      try {
        decoded = payload is String ? jsonDecode(payload) : payload;
      } on FormatException catch (error) {
        throw _invalidBody(httpStatus, error);
      }

      try {
        final parsed = ApiResponse.fromJson(decoded, httpStatus: httpStatus);
        if (!parsed.isSuccessful) {
          final failure = _failureFromResponse(parsed);
          final logged = await _recordFailure(
            failure,
            baseUrl: baseUrl,
            path: path,
            logContext: logContext,
            wordId: wordId,
            notebookId: notebookId,
          );
          return logged ? parsed.withErrorLogged() : parsed;
        }

        AppLogger.debug(
          '${AppLogMessages.apiRequestCompleted}: HTTP $httpStatus',
        );
        return parsed;
      } on AppException catch (error) {
        throw _invalidBody(httpStatus, error);
      }
    } on DioException catch (error) {
      final exception = ErrorMapper.fromDioException(error);
      AppLogger.warning(
        '${AppLogMessages.apiRequestFailed}: ${exception.type.name}',
      );
      final logged = await _recordFailure(
        exception,
        baseUrl: baseUrl,
        path: path,
        logContext: logContext,
        wordId: wordId,
        notebookId: notebookId,
      );
      throw logged ? exception.markLogged() : exception;
    } on AppException catch (error) {
      AppLogger.warning(
        '${AppLogMessages.apiRequestFailed}: ${error.type.name}',
      );
      if (error.isLogged) {
        rethrow;
      }
      final logged = await _recordFailure(
        error,
        baseUrl: baseUrl,
        path: path,
        logContext: logContext,
        wordId: wordId,
        notebookId: notebookId,
      );
      throw logged ? error.markLogged() : error;
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.apiRequestFailed,
        error: error,
        stackTrace: stackTrace,
      );
      final exception = AppException(AppErrorType.unknown, cause: error);
      final logged = await _recordFailure(
        exception,
        baseUrl: baseUrl,
        path: path,
        logContext: logContext,
        wordId: wordId,
        notebookId: notebookId,
      );
      throw logged ? exception.markLogged() : exception;
    }
  }

  AppException _failureFromResponse(ApiResponse response) {
    return AppException(
      response.isTokenFailure ? AppErrorType.authentication : AppErrorType.api,
      apiCode: response.code,
      httpStatus: response.httpStatus,
      message: response.message,
    );
  }

  Future<bool> _recordFailure(
    AppException error, {
    required String baseUrl,
    required String path,
    required ErrorLogContext? logContext,
    required int? wordId,
    required int? notebookId,
  }) async {
    final reporter = _errorReporter;
    if (reporter == null) {
      return false;
    }

    final context = ErrorLogContext(
      serverIdentity:
          logContext?.serverIdentity ?? _serverIdentityFromBaseUrl(baseUrl),
      userId: logContext?.userId,
      userType: logContext?.userType,
    );

    try {
      await reporter.recordApiError(
        error: error,
        operation: 'api.post',
        endpoint: path,
        context: context,
        wordId: wordId,
        notebookId: notebookId,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  String _serverIdentityFromBaseUrl(String baseUrl) {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null) {
      return baseUrl;
    }
    return uri.replace(path: '', query: null, fragment: null).toString();
  }

  AppException _invalidBody(int httpStatus, Object cause) {
    if (httpStatus == 401) {
      return AppException(
        AppErrorType.authentication,
        httpStatus: httpStatus,
        cause: cause,
      );
    }
    if (httpStatus >= 400) {
      return AppException(
        AppErrorType.http,
        httpStatus: httpStatus,
        cause: cause,
      );
    }
    return AppException(
      AppErrorType.invalidResponse,
      httpStatus: httpStatus,
      cause: cause,
    );
  }
}
