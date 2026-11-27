import 'package:flutter_test/flutter_test.dart';
import 'package:nihongohub_app/core/app_info/app_info.dart';
import 'package:nihongohub_app/services/developer/self_test_models.dart';

void main() {
  test('formats one self-test check line with status, type and codes', () {
    const check = SelfTestCheck(
      id: 'api.words.search',
      status: SelfTestStatus.failed,
      duration: Duration(milliseconds: 125),
      detail: 'first line\nsecond line',
      errorType: 'api',
      apiCode: 9000,
      httpStatus: 500,
    );

    final line = check.toReportLine();
    expect(line, contains('status=FAILED'));
    expect(line, contains('id=api.words.search'));
    expect(line, contains('duration=125ms'));
    expect(line, contains('type=api'));
    expect(line, contains('api=9000'));
    expect(line, contains('http=500'));
    expect(line, contains('detail=first line second line'));
    expect(line.contains('\n'), isFalse);
  });

  test('counts check statuses and overall failure state', () {
    final result = SelfTestRunResult(
      startedAt: DateTime.utc(2026, 11, 28),
      finishedAt: DateTime.utc(2026, 11, 28, 0, 0, 2),
      checks: const <SelfTestCheck>[
        SelfTestCheck(
          id: 'a',
          status: SelfTestStatus.passed,
          duration: Duration(milliseconds: 1),
          detail: 'ok',
        ),
        SelfTestCheck(
          id: 'b',
          status: SelfTestStatus.passed,
          duration: Duration(milliseconds: 2),
          detail: 'ok',
        ),
        SelfTestCheck(
          id: 'c',
          status: SelfTestStatus.skipped,
          duration: Duration(milliseconds: 3),
          detail: 'skip',
        ),
        SelfTestCheck(
          id: 'd',
          status: SelfTestStatus.failed,
          duration: Duration(milliseconds: 4),
          detail: 'fail',
        ),
      ],
      appVersion: '9.9.9 (42)',
      serverIdentity: 'https://example.com:443',
      userId: 7,
      authMethod: 'token',
    );

    expect(result.passed, 2);
    expect(result.failed, 1);
    expect(result.skipped, 1);
    expect(result.hasFailures, isTrue);
    expect(AppInfo.fallback.displayVersion, '1.0.0 (1)');
  });
}
