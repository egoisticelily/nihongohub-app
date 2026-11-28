import 'dart:io';

/// Result of one self-test check.
enum SelfTestStatus { passed, failed, skipped }

class SelfTestCheck {
  const SelfTestCheck({
    required this.id,
    required this.status,
    required this.duration,
    required this.detail,
    this.errorType,
    this.apiCode,
    this.httpStatus,
  });

  final String id;
  final SelfTestStatus status;
  final Duration duration;
  final String detail;
  final String? errorType;
  final int? apiCode;
  final int? httpStatus;

  String toReportLine() {
    final fields = <String>[
      'status=${status.name.toUpperCase()}',
      'id=$id',
      'duration=${duration.inMilliseconds}ms',
    ];
    if (errorType != null) {
      fields.add('type=$errorType');
    }
    if (apiCode != null) {
      fields.add('api=$apiCode');
    }
    if (httpStatus != null) {
      fields.add('http=$httpStatus');
    }
    fields.add('detail=${_oneLine(detail)}');
    return fields.join(' ');
  }

  static String _oneLine(String value) {
    final text = value.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    return text.isEmpty ? '-' : text;
  }
}

class SelfTestCredentials {
  const SelfTestCredentials({required this.username, required this.password});

  final String username;
  final String password;
}

class SelfTestRunResult {
  const SelfTestRunResult({
    required this.startedAt,
    required this.finishedAt,
    required this.checks,
    required this.appVersion,
    required this.serverIdentity,
    required this.userId,
    required this.authMethod,
    this.reportFile,
    this.reportError,
  });

  final DateTime startedAt;
  final DateTime finishedAt;
  final List<SelfTestCheck> checks;
  final String appVersion;
  final String? serverIdentity;
  final int? userId;
  final String? authMethod;
  final File? reportFile;
  final String? reportError;

  int get passed => _count(SelfTestStatus.passed);
  int get failed => _count(SelfTestStatus.failed);
  int get skipped => _count(SelfTestStatus.skipped);

  bool get hasFailures => failed > 0;

  int _count(SelfTestStatus status) =>
      checks.where((check) => check.status == status).length;
}

/// Internal control flow for a check that cannot run.
class SelfTestSkipped implements Exception {
  const SelfTestSkipped(this.reason);

  final String reason;

  @override
  String toString() => reason;
}
