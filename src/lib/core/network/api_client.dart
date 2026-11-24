import 'dart:convert';

import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../errors/app_exception.dart';
import '../errors/error_mapper.dart';
import '../logging/app_logger.dart';
import '../logging/log_messages.dart';
import 'api_response.dart';

/// Unified HTTP client for all NihongoHub API calls.
///
/// Non-2xx responses are resolved instead of thrown so the API envelope can be
/// inspected. Only transport failures become [DioException]s and are mapped by
/// [ErrorMapper].
class ApiClient {
  ApiClient({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: ApiConstants.connectTimeout,
              sendTimeout: ApiConstants.sendTimeout,
              receiveTimeout: ApiConstants.receiveTimeout,
            ),
          );

  final Dio _dio;

  Future<ApiResponse> post({
    required String baseUrl,
    required String path,
    required Map<String, Object?> body,
  }) async {
    final url = '$baseUrl$path';
    AppLogger.debug('${AppLogMessages.apiRequestStarted}: POST $path');

    try {
      final response = await _dio.post<Object?>(
        url,
        data: body,
        options: Options(
          contentType: ApiConstants.jsonContentType,
          responseType: ResponseType.json,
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
      throw exception;
    } on AppException catch (error) {
      AppLogger.warning(
        '${AppLogMessages.apiRequestFailed}: ${error.type.name}',
      );
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.apiRequestFailed,
        error: error,
        stackTrace: stackTrace,
      );
      throw AppException(AppErrorType.unknown, cause: error);
    }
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
