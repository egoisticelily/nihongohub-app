import 'error_severity.dart';

/// One persisted error/event entry.
///
/// Entries are written one line each. The line starts with UTC time, severity,
/// error type and operation, followed by request and entity identifiers.
class ErrorReportEntry {
  const ErrorReportEntry({
    required this.timestamp,
    required this.operation,
    required this.severity,
    required this.type,
    required this.detail,
    this.endpoint,
    this.wordId,
    this.notebookId,
    this.apiCode,
    this.httpStatus,
  });

  final DateTime timestamp;
  final String operation;
  final ErrorSeverity severity;
  final String type;
  final String detail;
  final String? endpoint;
  final int? wordId;
  final int? notebookId;
  final int? apiCode;
  final int? httpStatus;

  String toLogLine() {
    final fields = <String>[
      'time=${timestamp.toUtc().toIso8601String()}',
      'severity=${severity.name.toUpperCase()}',
      'type=$type',
      'operation=$operation',
    ];

    final path = endpoint?.trim();
    if (path != null && path.isNotEmpty) {
      fields.add('endpoint=$path');
    }
    if (wordId != null) {
      fields.add('word=$wordId');
    }
    if (notebookId != null) {
      fields.add('notebook=$notebookId');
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
    const maxDetailLength = 1000;
    final text = value.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    if (text.isEmpty) {
      return '-';
    }
    if (text.length <= maxDetailLength) {
      return text;
    }
    return '${text.substring(0, maxDetailLength)}…';
  }
}
