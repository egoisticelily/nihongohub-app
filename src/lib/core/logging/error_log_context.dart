/// Optional server/user identity attached to persistent error logs.
///
/// Requests before login may only know the server; local app errors may know
/// neither. A log file is split when this context changes, so one file never
/// mixes entries from different servers or users.
class ErrorLogContext {
  const ErrorLogContext({this.serverIdentity, this.userId, this.userType});

  final String? serverIdentity;
  final int? userId;
  final String? userType;

  String get key =>
      '${serverIdentity ?? '-'}|${userId?.toString() ?? '-'}|${userType ?? '-'}';
}
