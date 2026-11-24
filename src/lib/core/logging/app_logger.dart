import 'dart:developer' as developer;

/// Centralized logger. Log messages are always English and never localized.
abstract final class AppLogger {
  static const String _name = 'NihongoHub';

  static void debug(String message) {
    developer.log(message, name: _name, level: 500);
  }

  static void info(String message) {
    developer.log(message, name: _name, level: 800);
  }

  static void warning(String message) {
    developer.log(message, name: _name, level: 900);
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      message,
      name: _name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
