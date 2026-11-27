import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/logging/app_logger.dart';
import '../../core/logging/error_log_context.dart';
import '../../core/logging/error_report_entry.dart';
import '../../core/logging/error_reporter.dart';
import '../../core/logging/error_severity.dart';
import '../../core/logging/log_messages.dart';

export '../../core/logging/error_log_context.dart';
export '../../core/logging/error_report_entry.dart';
export '../../core/logging/error_severity.dart';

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

/// Writes API/application errors to app-support log files and scans/deletes
/// them.
///
/// Logs are persisted only for warning/error/critical entries. Files are split
/// by server/user context and named `session_*.log` or `app_*.log`. Each file
/// starts with creation time, log format, server identity/host/port and user
/// id/type. Every entry is one line with its own time, severity, type and
/// operation.
class ErrorReportService implements ErrorReporter {
  ErrorReportService({Directory? logDirectory}) : _logDirectory = logDirectory;

  /// A new log file is started once the current one reaches this size.
  static const int maxLogFileBytes = 256 * 1024;

  /// How many log files are kept; the oldest are removed automatically.
  static const int maxLogFiles = 5;

  Directory? _logDirectory;
  File? _currentFile;
  String? _currentContextKey;
  ErrorLogContext? _currentContext;
  int _fileSequence = 0;
  Future<void> _writeTail = Future<void>.value();

  @override
  Future<void> record({
    required ErrorReportEntry entry,
    ErrorLogContext? context,
  }) {
    if (entry.severity == ErrorSeverity.info) {
      return Future<void>.value();
    }

    // Serialize writes so concurrent API failures cannot interleave entries or
    // race while creating/rotating a file.
    final write = _writeTail.then((_) => _writeEntry(entry, context));
    _writeTail = write.catchError((Object _) {});
    return write;
  }

  Future<void> _writeEntry(
    ErrorReportEntry entry,
    ErrorLogContext? context,
  ) async {
    try {
      final file = await _ensureCurrentFile(context);
      await file.writeAsString(
        '${entry.toLogLine()}\n',
        mode: FileMode.append,
        flush: true,
      );
      await _pruneOldLogFiles();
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
        _currentContextKey = null;
        _currentContext = null;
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
      _currentContextKey = null;
      _currentContext = null;
    } catch (error, stackTrace) {
      AppLogger.error(
        AppLogMessages.errorReportDeleteFailed,
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<File> _ensureCurrentFile(ErrorLogContext? context) async {
    final directory = await _ensureDirectory();
    final requestedKey = context?.key;

    var needsNewFile = _currentFile == null;
    if (!needsNewFile &&
        context != null &&
        _currentContextKey != requestedKey) {
      needsNewFile = true;
    }
    if (!needsNewFile) {
      final current = _currentFile!;
      if (!await current.exists() ||
          await current.length() >= maxLogFileBytes) {
        needsNewFile = true;
      }
    }
    if (!needsNewFile) {
      return _currentFile!;
    }

    // A null context means "no identity for this app error"; keep the active
    // file's identity when rotating so the new file does not lose the user or
    // server that the current session belongs to.
    final fileContext = context ?? _currentContext;
    final now = DateTime.now().toUtc();
    final stamp = now.toIso8601String().replaceAll(RegExp(r'[:.]'), '-');
    _fileSequence++;
    final prefix = fileContext?.userId == null ? 'app' : 'session';
    final file = File(
      '${directory.path}${Platform.pathSeparator}${prefix}_${stamp}_$_fileSequence.log',
    );
    await file.writeAsString(_header(fileContext, now), flush: true);

    _currentFile = file;
    _currentContext = fileContext;
    if (context != null) {
      _currentContextKey = requestedKey;
    }
    return file;
  }

  String _header(ErrorLogContext? context, DateTime createdAt) {
    final identityText = context?.serverIdentity?.trim();
    final identity = identityText == null || identityText.isEmpty
        ? null
        : Uri.tryParse(identityText);
    final host = identity == null || identity.host.isEmpty
        ? 'unknown'
        : identity.host;

    String port;
    if (identity == null) {
      port = 'unknown';
    } else if (identity.hasPort) {
      port = identity.port.toString();
    } else if (identity.scheme == 'https') {
      port = '443';
    } else if (identity.scheme == 'http') {
      port = '80';
    } else {
      port = 'unknown';
    }

    final userId = context?.userId?.toString() ?? '-';
    final userType = context?.userType?.trim();
    final serverIdentity = identityText == null || identityText.isEmpty
        ? 'unknown'
        : identityText;

    return <String>[
      '# NihongoHub App Log',
      '# log_format: 2',
      '# created_at: ${createdAt.toIso8601String()}',
      '# server_identity: $serverIdentity',
      '# server_host: $host',
      '# server_port: $port',
      '# user_id: $userId',
      '# usertype: ${userType == null || userType.isEmpty ? '-' : userType}',
      '',
      '',
    ].join('\n');
  }

  /// Keeps the newest [maxLogFiles] files and deletes the rest.
  ///
  /// Failures are logged and swallowed: cleanup must never break the operation
  /// that produced the log entry.
  Future<void> _pruneOldLogFiles() async {
    try {
      final files = await scanLogFiles();
      for (final info in files.skip(maxLogFiles)) {
        if (_currentFile?.path == info.file.path) {
          continue;
        }
        try {
          if (await info.file.exists()) {
            await info.file.delete();
          }
        } catch (error, stackTrace) {
          AppLogger.error(
            AppLogMessages.errorReportDeleteFailed,
            error: error,
            stackTrace: stackTrace,
          );
        }
      }
    } catch (error, stackTrace) {
      AppLogger.warning(
        '${AppLogMessages.errorReportDeleteFailed}: ${error.runtimeType}',
      );
      AppLogger.error(
        AppLogMessages.errorReportDeleteFailed,
        error: error,
        stackTrace: stackTrace,
      );
    }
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
