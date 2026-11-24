/// NihongoHub API codes.
///
/// These values are independent from HTTP status codes; both must be checked
/// separately. See `docs/api-reference.zh-CN.md` section 7.
abstract final class ApiErrorCode {
  static const int success = 0;

  static const int emptyRequest = 1001;
  static const int invalidJson = 1002;
  static const int missingParameter = 1003;
  static const int invalidParameter = 1004;
  static const int unsupportedContentType = 1005;

  static const int invalidCredentials = 1101;
  static const int tokenMissing = 1102;
  static const int tokenInvalid = 1103;
  static const int tokenExpired = 1104;
  static const int tokenNotYetValid = 1105;
  static const int tokenClaimsInvalid = 1106;
  static const int userIdentityInvalid = 1107;

  static const int internalError = 9000;
  static const int databaseError = 9001;
  static const int unknownError = 9002;
  static const int configurationError = 9003;
  static const int internalProcessingError = 9004;

  static bool isRequestError(int code) => code >= 1000 && code <= 1005;

  /// `1102`-`1107` mean the request token is missing, invalid, expired, or the
  /// bound user is no longer valid. `1101` is a login credential failure and is
  /// intentionally excluded.
  static bool isTokenFailure(int code) =>
      code >= tokenMissing && code <= userIdentityInvalid;

  static bool isServerError(int code) =>
      code >= internalError && code <= internalProcessingError;
}
