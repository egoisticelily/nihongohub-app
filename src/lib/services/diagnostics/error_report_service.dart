import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/logging/app_logger.dart';
import '../../core/logging/log_messages.dart';
import '../../data/models/auth/auth_session.dart';

/// Severity assigned to an operation error before deciding whether to persist it.
enum ErrorSeverity { info, warning, error, critical }

/// One error/event captured by the operation error center.
class ErrorReportEntry {
  const ErrorReportEntry({
    required this.timestamp,
    required this.operation,
    required this.severity,
    required this.type,
    required this.detail,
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
  final int? wordId;
  final int? notebookId;
  final int? apiCode;
  final int? httpStatus;

  String toLogLine() {
    final buffer = StringBuffer()
      ..write('[${timestamp.toUtc().toIso8601String()}] ')
      ..write('[${severity.name.toUpperCase()}] ')
      ..write('[$operation] ')
      ..write('type=$type ');
    if (wordId != null) {
      buffer.write('word=$wordId ');
    }
    if (notebookId != null) {
      buffer.write('notebook=$notebookId ');
    }
    if (apiCode != null) {
      buffer.write('api=$apiCode ');
    }
    if (httpStatus != null) {
      buffer.write('http=$httpStatus ');
    }
    buffer.write('detail=${_oneLine(detail)}');
    return buffer.toString();
  }

  static String _oneLine(String value) {
    return value.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
  }
}

/// A log file shown in the storage settings page.
class AppLogFileInfo {
  const AppLogFileInfo({
    required this.file,
    required this.name,
    required this.sizeBytes,
    required this.modifiedAt,
  });

  final File file;
  final String name;
  final int sizeBytes;
  final DateTime modifiedAt;

  String get sizeLabel {
    if (sizeBytes < 1024) {
      return '$sizeBytes B';
    }
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Writes operation errors to app-support log files and scans/deletes them.
///
/// Logs are persisted only for warning/error/critical entries. Each log file
/// starts with creation time, server identity, host, port and user id.
class ErrorReportService {
  Directory? _logDirectory;
  File? _currentFile;
  String? _currentServerIdentity;
  int? _currentUserId;

  Future<void> record({
    required AuthSession session,
    required ErrorReportEntry entry,
  }) async {
    if (entry.severity == ErrorSeverity.info) {
      return;
    }
    try {
      final file = await _ensureCurrentFile(session);
      await file.writeAsString(
        '${entry.toLogLine()}\n',
        mode: FileMode.append,
        flush: true,
      );
    } catch (error, stackTrace) {
      AppLogger.warning(
        '${AppLogMessages.errorReportWriteFailed}: '
        '${error.runtimeType}',
      );
      AppLogger.error(
        AppLogMessages.errorReportWriteFailed,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<List<AppLogFileInfo>> scanLogFiles() async {
    try {
      final directory = await _ensureDirectory();
      final files = <File>[];
      await for (final entity in directory.list()) {
        if (entity is File && entity.path.endsWith('.log')) {
          files.add(entity);
        }
      }
      final result = <AppLogFileInfo>[];
      for (final file in files) {
        final stat = await file.stat();
        result.add(
          AppLogFileInfo(
            file: file,
            name: file.uri.pathSegments.isEmpty
                ? file.path
                : file.uri.pathSegments.last,
            sizeBytes: stat.size,
            modifiedAt: stat.modified,
          ),
        );
      }
      result.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
      return result;
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.errorReportScanFailed,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<void> deleteLogFile(AppLogFileInfo info) async {
    try {
      if (await info.file.exists()) {
        await info.file.delete();
      }
      if (_currentFile?.path == info.file.path) {
        _currentFile = null;
      }
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.errorReportDeleteFailed,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<void> deleteAllLogFiles() async {
    try {
      final files = await scanLogFiles();
      for (final info in files) {
        if (await info.file.exists()) {
          await info.file.delete();
        }
      }
      _currentFile = null;
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.errorReportDeleteFailed,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<File> _ensureCurrentFile(AuthSession session) async {
    final directory = await _ensureDirectory();
    final needsNewFile =
        _currentFile == null ||
        !await _currentFile!.exists() ||
        _currentServerIdentity != session.serverIdentity ||
        _currentUserId != session.userId;
    if (!needsNewFile) {
      return _currentFile!;
    }

    final now = DateTime.now().toUtc();
    final stamp = now.toIso8601String().replaceAll(RegExp(r'[:.]'), '-');
    final file = File(
      '${directory.path}${Platform.pathSeparator}session_$stamp.log',
    );
    final identity = Uri.parse(session.serverIdentity);
    final port = identity.hasPort
        ? identity.port
        : (identity.scheme == 'https' ? 443 : 80);
    final header = <String>[
      '# NihongoHub App Log',
      '# created_at: ${now.toIso8601String()}',
      '# server_identity: ${session.serverIdentity}',
      '# server_host: ${identity.host}',
      '# server_port: $port',
      '# user_id: ${session.userId}',
      '# usertype: ${session.userType}',
      '',
      '',
    ].join('\n');
    await file.writeAsString(header, flush: true);

    _currentFile = file;
    _currentServerIdentity = session.serverIdentity;
    _currentUserId = session.userId;
    return file;
  }

  Future<Directory> _ensureDirectory() async {
    final cached = _logDirectory;
    if (cached != null) {
      if (!await cached.exists()) {
        await cached.create(recursive: true);
      }
      return cached;
    }
    final support = await getApplicationSupportDirectory();
    final directory = Directory('${support.path}${Platform.pathSeparator}logs');
    await directory.create(recursive: true);
    _logDirectory = directory;
    return directory;
  }
}
