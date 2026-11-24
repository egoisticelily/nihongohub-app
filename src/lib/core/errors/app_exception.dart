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
  });

  final AppErrorType type;
  final int? apiCode;
  final int? httpStatus;
  final String? message;
  final Object? cause;

  bool get isAuthenticationFailure => type == AppErrorType.authentication;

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
