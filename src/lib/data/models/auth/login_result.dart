import '../../../core/errors/app_exception.dart';

/// Parsed `data` object returned by `/api/v1/auth/login`.
///
/// Server field names are preserved: `userid`, `usertype`, `expiresat`.
class LoginResult {
  const LoginResult({
    required this.token,
    required this.userId,
    required this.userType,
    required this.expiresAt,
  });

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    final token = json['token'];
    final userId = json['userid'];
    final userType = json['usertype'];
    final expiresAtRaw = json['expiresat'];

    if (token is! String ||
        token.isEmpty ||
        userId is! int ||
        userType is! String ||
        userType.isEmpty ||
        expiresAtRaw is! String) {
      throw const AppException(
        AppErrorType.invalidResponse,
        message: 'Login response is missing required fields',
      );
    }

    final expiresAt = DateTime.tryParse(expiresAtRaw);
    if (expiresAt == null) {
      throw const AppException(
        AppErrorType.invalidResponse,
        message: 'Login response has an invalid expiresat value',
      );
    }

    return LoginResult(
      token: token,
      userId: userId,
      userType: userType,
      expiresAt: expiresAt.toUtc(),
    );
  }

  final String token;
  final int userId;
  final String userType;
  final DateTime expiresAt;
}
