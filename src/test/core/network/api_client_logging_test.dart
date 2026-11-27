import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/errors/app_exception.dart';
import 'package:nihongohub_app/core/logging/error_log_context.dart';
import 'package:nihongohub_app/core/logging/error_report_entry.dart';
import 'package:nihongohub_app/core/logging/error_reporter.dart';
import 'package:nihongohub_app/core/logging/error_severity.dart';
import 'package:nihongohub_app/core/network/api_client.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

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

ApiClient _clientWith({
  required Future<ResponseBody> Function(RequestOptions options) handler,
  ErrorReporter? reporter,
}) {
  final dio = Dio()..httpClientAdapter = _StubAdapter(handler);
  return ApiClient(dio: dio, errorReporter: reporter);
}

ResponseBody _json(String body, int statusCode) {
  return ResponseBody.fromString(
    body,
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

void main() {
  test('logs a non-success API envelope with request context', () async {
    final reporter = _RecordingReporter();
    final client = _clientWith(
      reporter: reporter,
      handler: (_) async => _json(
        '{"success":false,"code":9000,"message":"database failed"}',
        200,
      ),
    );

    final response = await client.post(
      baseUrl: 'https://example.com:443/api',
      path: '/words/search',
      body: <String, Object?>{'token': 'secret-token'},
      logContext: const ErrorLogContext(
        serverIdentity: 'https://example.com:443',
        userId: 7,
        userType: 'user',
      ),
      wordId: 3,
    );

    expect(response.isSuccessful, isFalse);
    expect(response.errorLogged, isTrue);
    expect(reporter.entries, hasLength(1));

    final entry = reporter.entries.single;
    final context = reporter.contexts.single;
    expect(entry.severity, ErrorSeverity.error);
    expect(entry.type, AppErrorType.api.name);
    expect(entry.operation, 'api.post');
    expect(entry.endpoint, '/words/search');
    expect(entry.apiCode, 9000);
    expect(entry.httpStatus, 200);
    expect(entry.wordId, 3);
    expect(entry.detail, contains('database failed'));
    expect(entry.toLogLine(), isNot(contains('secret-token')));
    expect(context?.userId, 7);
    expect(context?.serverIdentity, 'https://example.com:443');
  });

  test('logs a transport error and rethrows it as logged', () async {
    final reporter = _RecordingReporter();
    final client = _clientWith(
      reporter: reporter,
      handler: (options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
        );
      },
    );

    try {
      await client.post(
        baseUrl: 'https://example.com:443/api',
        path: '/auth/login',
        body: <String, Object?>{'username': 'alice', 'password': 'secret'},
      );
      fail('request should throw');
    } on AppException catch (error) {
      expect(error.type, AppErrorType.timeout);
      expect(error.isLogged, isTrue);
    }

    expect(reporter.entries, hasLength(1));
    final entry = reporter.entries.single;
    expect(entry.severity, ErrorSeverity.warning);
    expect(entry.type, AppErrorType.timeout.name);
    expect(entry.endpoint, '/auth/login');
    expect(entry.toLogLine(), isNot(contains('alice')));
    expect(entry.toLogLine(), isNot(contains('secret')));
  });

  test('does not write a log for a successful response', () async {
    final reporter = _RecordingReporter();
    final client = _clientWith(
      reporter: reporter,
      handler: (_) async =>
          _json('{"success":true,"code":0,"data":{"words":[]}}', 200),
    );

    final response = await client.post(
      baseUrl: 'https://example.com:443/api',
      path: '/words/search',
      body: <String, Object?>{'token': 'secret'},
    );

    expect(response.isSuccessful, isTrue);
    expect(response.errorLogged, isFalse);
    expect(reporter.entries, isEmpty);
  });

  test('logs malformed API bodies as invalid responses', () async {
    final reporter = _RecordingReporter();
    final client = _clientWith(
      reporter: reporter,
      handler: (_) async => _json('not-json', 200),
    );

    try {
      await client.post(
        baseUrl: 'https://example.com:443/api',
        path: '/words/search',
        body: const <String, Object?>{},
      );
      fail('request should throw');
    } on AppException catch (error) {
      expect(error.type, AppErrorType.invalidResponse);
      expect(error.isLogged, isTrue);
    }

    expect(reporter.entries, hasLength(1));
    expect(reporter.entries.single.type, AppErrorType.invalidResponse.name);
    expect(reporter.entries.single.severity, ErrorSeverity.error);
  });
}
