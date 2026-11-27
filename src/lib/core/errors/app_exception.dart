/// Failure categories understood by the presentation layer.
enum AppErrorType {
  network,
  timeout,
  tls,
  http,
  api,
  authentication,
  invalidResponse,
  storage,
  unknown,
}

/// Unified application exception.
///
/// [message] is technical English text for logs only. User-facing text is
/// produced from [AppErrorType], [apiCode] and [httpStatus] by `ErrorMapper`.
class AppException implements Exception {
  const AppException(
    this.type, {
    this.apiCode,
    this.httpStatus,
    this.message,
    this.cause,
    this.isLogged = false,
  });

  final AppErrorType type;
  final int? apiCode;
  final int? httpStatus;
  final String? message;
  final Object? cause;

  /// True when a persistent error entry was already written for this failure.
  /// Batch runners use it to avoid writing the same request failure twice.
  final bool isLogged;

  bool get isAuthenticationFailure => type == AppErrorType.authentication;

  /// Technical detail safe for logs: message plus the cause type, never the
  /// request body, token, username, or password.
  String get logDetail {
    final parts = <String>[];
    if (message != null && message!.isNotEmpty) {
      parts.add(message!);
    }
    if (cause != null) {
      parts.add(cause.runtimeType.toString());
    }
    return parts.isEmpty ? type.name : parts.join(' | ');
  }

  AppException markLogged() {
    if (isLogged) {
      return this;
    }
    return AppException(
      type,
      apiCode: apiCode,
      httpStatus: httpStatus,
      message: message,
      cause: cause,
      isLogged: true,
    );
  }

  @override
  String toString() {
    final details = <String>[type.name];
    if (apiCode != null) {
      details.add('api=$apiCode');
    }
    if (httpStatus != null) {
      details.add('http=$httpStatus');
    }
    if (message != null) {
      details.add(message!);
    }
    return 'AppException(${details.join(', ')})';
  }
}
