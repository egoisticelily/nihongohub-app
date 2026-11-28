import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/services/diagnostics/error_report_service.dart';

void main() {
  late Directory tempDirectory;
  late ErrorReportService service;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'nihongohub_log_test_',
    );
    service = ErrorReportService(logDirectory: tempDirectory);
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  ErrorReportEntry entry({
    required ErrorSeverity severity,
    required String operation,
    required String type,
    required String detail,
  }) {
    return ErrorReportEntry(
      timestamp: DateTime.utc(2026, 11, 27, 12, 34, 56),
      operation: operation,
      severity: severity,
      type: type,
      detail: detail,
      endpoint: '/words/search',
      wordId: 3,
    );
  }

  test('writes a header and one line per entry', () async {
    const context = ErrorLogContext(
      serverIdentity: 'https://example.com:443',
      userId: 7,
      userType: 'user',
    );

    await service.record(
      entry: entry(
        severity: ErrorSeverity.warning,
        operation: 'api.post',
        type: 'timeout',
        detail: 'first failure',
      ),
      context: context,
    );
    await service.record(
      entry: entry(
        severity: ErrorSeverity.error,
        operation: 'handwriting.recognize',
        type: 'unknown',
        detail: 'second failure',
      ),
    );

    final files = await service.scanLogFiles();
    expect(files, hasLength(1));
    expect(files.single.name, startsWith('session_'));

    final content = await files.single.file.readAsString();
    expect(content, contains('# log_format: 2'));
    expect(content, contains('# server_identity: https://example.com:443'));
    expect(content, contains('# server_host: example.com'));
    expect(content, contains('# server_port: 443'));
    expect(content, contains('# user_id: 7'));
    expect(content, contains('# usertype: user'));
    expect(content, contains('severity=WARNING'));
    expect(content, contains('severity=ERROR'));
    expect(content, contains('operation=api.post'));
    expect(content, contains('operation=handwriting.recognize'));
    expect(content, contains('detail=first failure'));
    expect(content, contains('detail=second failure'));
    expect('detail=first failure'.allMatches(content), hasLength(1));
  });

  test('starts a new file when the server or user changes', () async {
    const first = ErrorLogContext(
      serverIdentity: 'https://example.com:443',
      userId: 7,
      userType: 'user',
    );
    const second = ErrorLogContext(
      serverIdentity: 'https://other.example:443',
      userId: 8,
      userType: 'admin',
    );

    await service.record(
      entry: entry(
        severity: ErrorSeverity.error,
        operation: 'api.post',
        type: 'network',
        detail: 'first server',
      ),
      context: first,
    );
    await service.record(
      entry: entry(
        severity: ErrorSeverity.error,
        operation: 'api.post',
        type: 'network',
        detail: 'second server',
      ),
      context: second,
    );

    final files = await service.scanLogFiles();
    expect(files, hasLength(2));
    final contents = await Future.wait(
      files.map((info) => info.file.readAsString()),
    );
    expect(contents.join(), contains('first server'));
    expect(contents.join(), contains('second server'));
  });

  test(
    'does not persist info entries and uses app_ prefix without a user',
    () async {
      await service.record(
        entry: entry(
          severity: ErrorSeverity.info,
          operation: 'api.post',
          type: 'timeout',
          detail: 'not saved',
        ),
        context: const ErrorLogContext(
          serverIdentity: 'https://example.com:443',
        ),
      );

      expect(await service.scanLogFiles(), isEmpty);

      await service.record(
        entry: entry(
          severity: ErrorSeverity.error,
          operation: 'server_config.load',
          type: 'storage',
          detail: 'saved',
        ),
        context: const ErrorLogContext(
          serverIdentity: 'https://example.com:443',
        ),
      );

      final files = await service.scanLogFiles();
      expect(files, hasLength(1));
      expect(files.single.name, startsWith('app_'));
      final content = await files.single.file.readAsString();
      expect(content, contains('# user_id: -'));
      expect(content, contains('detail=saved'));
    },
  );
}
