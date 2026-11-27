import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/constants/api_constants.dart';
import 'package:nihongohub_app/core/errors/app_exception.dart';
import 'package:nihongohub_app/core/logging/error_log_context.dart';
import 'package:nihongohub_app/core/logging/error_report_entry.dart';
import 'package:nihongohub_app/core/logging/error_reporter.dart';
import 'package:nihongohub_app/core/network/api_client.dart';
import 'package:nihongohub_app/core/network/api_response.dart';
import 'package:nihongohub_app/data/models/auth/auth_session.dart';
import 'package:nihongohub_app/data/repositories/word_repository.dart';

class _InvalidDataApiClient extends ApiClient {
  @override
  Future<ApiResponse> post({
    required String baseUrl,
    required String path,
    required Map<String, Object?> body,
    ErrorLogContext? logContext,
    int? wordId,
    int? notebookId,
  }) async {
    return const ApiResponse(
      success: true,
      code: 0,
      httpStatus: 200,
      data: null,
    );
  }
}

class _RecordingReporter implements ErrorReporter {
  final List<ErrorReportEntry> entries = <ErrorReportEntry>[];

  @override
  Future<void> record({
    required ErrorReportEntry entry,
    ErrorLogContext? context,
  }) async {
    entries.add(entry);
  }
}

void main() {
  final session = AuthSession(
    token: 'token',
    userId: 7,
    userType: 'user',
    expiresAt: DateTime.utc(2099),
    serverIdentity: 'https://example.com:443',
  );

  test('logs a successful-envelope response with invalid data', () async {
    final reporter = _RecordingReporter();
    final repository = WordRepository(
      client: _InvalidDataApiClient(),
      errorReporter: reporter,
    );

    try {
      await repository.searchByNotebook(session, 12);
      fail('repository should throw');
    } on AppException catch (error) {
      expect(error.type, AppErrorType.invalidResponse);
      expect(error.isLogged, isTrue);
    }

    expect(reporter.entries, hasLength(1));
    final entry = reporter.entries.single;
    expect(entry.type, AppErrorType.invalidResponse.name);
    expect(entry.endpoint, ApiConstants.wordsSearchByNotebook);
    expect(entry.notebookId, 12);
  });
}
