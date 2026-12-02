import 'dart:developer' as developer;

/// The single place where the app records events and errors.
abstract interface class AppLogger {
  /// Records an informational [message].
  void info(String message);

  /// Records an error with its [error] and [stackTrace], if known.
  void error(String message, {Object? error, StackTrace? stackTrace});
}

/// [AppLogger] that writes through `dart:developer`.
class DeveloperLogger implements AppLogger {
  static const _name = 'querencia';
  static const _errorLevel = 1000;

  @override
  void info(String message) => developer.log(message, name: _name);

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      developer.log(
        message,
        name: _name,
        level: _errorLevel,
        error: error,
        stackTrace: stackTrace,
      );
}
