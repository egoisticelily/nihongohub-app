/// Builds the request shapes used by the NihongoHub API.
abstract final class RequestBuilder {
  /// `/auth/login` uses `{ username, password }` without a token envelope.
  static Map<String, Object?> login({
    required String username,
    required String password,
  }) {
    return <String, Object?>{'username': username, 'password': password};
  }

  /// Heartbeat detection uses `{ token }` without a `data` object.
  static Map<String, Object?> tokenOnly(String token) {
    return <String, Object?>{'token': token};
  }

  /// Every authenticated endpoint uses `{ token, data }`, with the token at the
  /// JSON top level instead of an Authorization header.
  static Map<String, Object?> withToken(
    String token, {
    Map<String, Object?> data = const <String, Object?>{},
  }) {
    return <String, Object?>{'token': token, 'data': data};
  }
}
